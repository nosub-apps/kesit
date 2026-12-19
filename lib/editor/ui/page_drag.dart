import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Sürüklenen şey: sürüklemenin başladığı sayfanın sırası.
class PageDragData {
  const PageDragData(this.index);
  final int index;
}

/// Masaüstünde fareyle hemen, dokunmatikte basılı tutunca sürüklenir;
/// dokunmatikte hemen sürükleme kaydırmayla çakışırdı.
class DraggablePage extends StatelessWidget {
  const DraggablePage({
    super.key,
    required this.index,
    required this.feedbackLabel,
    required this.onDragStarted,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.child,
  });

  final int index;
  final String feedbackLabel;
  final VoidCallback onDragStarted;
  final void Function(Offset globalPosition) onDragUpdate;
  final VoidCallback onDragEnd;
  final Widget child;

  /// Yönlendirme metinleri de buna göre seçilir: dokunmatikte Shift ya da çift tıklama yok.
  static bool get isTouch =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    final feedback = Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(8),
      color: Theme.of(context).colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.drag_indicator,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              feedbackLabel,
              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            ),
          ],
        ),
      ),
    );
    final dimmed = Opacity(opacity: 0.35, child: child);
    if (isTouch) {
      return LongPressDraggable<PageDragData>(
        data: PageDragData(index),
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: feedback,
        childWhenDragging: dimmed,
        onDragStarted: onDragStarted,
        onDragUpdate: (d) => onDragUpdate(d.globalPosition),
        onDragEnd: (_) => onDragEnd(),
        child: child,
      );
    }
    return Draggable<PageDragData>(
      data: PageDragData(index),
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: feedback,
      childWhenDragging: dimmed,
      onDragStarted: onDragStarted,
      onDragUpdate: (d) => onDragUpdate(d.globalPosition),
      onDragEnd: (_) => onDragEnd(),
      child: child,
    );
  }
}

/// Bir kartın üstüne bırakma alanı. İmleç kartın sol yarısındaysa önüne, sağ yarısındaysa arkasına bırakılır.
class PageDropTarget extends StatefulWidget {
  const PageDropTarget({
    super.key,
    required this.index,
    required this.onDrop,
    required this.child,
  });

  final int index;

  /// [before] true ise [index] numaralı öğenin önüne, değilse arkasına.
  final void Function(PageDragData data, bool before) onDrop;
  final Widget child;

  @override
  State<PageDropTarget> createState() => _PageDropTargetState();
}

class _PageDropTargetState extends State<PageDropTarget> {
  bool? _before;

  bool _isBefore(Offset global) {
    final box = context.findRenderObject() as RenderBox;
    return box.globalToLocal(global).dx < box.size.width / 2;
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return DragTarget<PageDragData>(
      onMove: (d) => setState(() => _before = _isBefore(d.offset)),
      onLeave: (_) => setState(() => _before = null),
      onAcceptWithDetails: (d) {
        final before = _isBefore(d.offset);
        setState(() => _before = null);
        widget.onDrop(d.data, before);
      },
      builder: (context, candidates, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (candidates.isNotEmpty && _before != null)
            Positioned(
              top: 0,
              bottom: 0,
              left: _before! ? -8 : null,
              right: _before! ? null : -8,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
