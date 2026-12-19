import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../domain/update_controller.dart';
import 'update_messages.dart';

/// Yeni sürüm ve indirme durumunu düzenleyicinin üstünde gösterir.
class UpdateBanner extends StatelessWidget {
  const UpdateBanner({super.key, required this.controller});

  final UpdateController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final t = AppLocalizations.of(context);
      final later = TextButton(
        onPressed: controller.dismiss,
        child: Text(t.updateLater),
      );
      final update = FilledButton(
        onPressed: controller.update,
        child: Text(
          controller.opensDownloadPage ? t.updateDownload : t.updateNow,
        ),
      );
      return switch (controller.state) {
        UpdateAvailable(:final release) => _Bar(
          text: t.updateAvailable(release.version.toString()),
          actions: [later, update],
        ),
        UpdateDownloading(:final release, :final progress) => _Bar(
          text: t.updateDownloading(release.version.toString()),
          progress: progress ?? -1,
        ),
        UpdateNeedsPermission() => _Bar(
          text: t.updateNeedsPermission,
          actions: [later, update],
        ),
        UpdateInstalling() => _Bar(
          text: t.updateInstalling,
          actions: [
            TextButton(
              onPressed: controller.dismiss,
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        ),
        UpdateFailed(:final error, release: _?) => _Bar(
          text: updateErrorMessage(t, error),
          actions: [
            later,
            FilledButton(onPressed: controller.update, child: Text(t.retry)),
          ],
        ),
        _ => const SizedBox.shrink(),
      };
    },
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.text, this.actions = const [], this.progress});

  final String text;
  final List<Widget> actions;

  /// Negatifse ilerleme belirsiz gösterilir.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = progress;
    return Material(
      color: scheme.secondaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    text,
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                ),
                Row(mainAxisSize: MainAxisSize.min, children: actions),
              ],
            ),
          ),
          if (p != null) LinearProgressIndicator(value: p < 0 ? null : p),
        ],
      ),
    );
  }
}
