import '../../l10n/gen/app_localizations.dart';
import '../domain/editor_controller.dart';

String fileErrorMessage(AppLocalizations t, EditorError error, String file) =>
    switch (error) {
      EditorError.encrypted => t.errorEncrypted(file),
      EditorError.corrupt => t.errorCorrupt(file),
      EditorError.tooLarge => t.errorTooLarge(file),
      EditorError.unreadable => t.errorUnreadable(file),
      EditorError.nothingToSave => t.errorNothingToSave,
      EditorError.buildFailed => t.errorBuildFailed,
    };
