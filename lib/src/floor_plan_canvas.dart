import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'floor_plan.dart';
import 'floor_plan_controller.dart';

/// A bounded, scaled canvas supporting tap selection and grid-snapped dragging.
///
/// This first release uses rectangular items and does not implement collision
/// detection, CAD measurements, or multi-floor structures.
class FloorPlanCanvas extends StatefulWidget {
  const FloorPlanCanvas({
    super.key,
    required this.controller,
    this.snapToGrid = true,
    this.backgroundColor = const Color(0xfff7f8fa),
    this.gridColor = const Color(0xffdce1e9),
  });

  final FloorPlanController controller;
  final bool snapToGrid;
  final Color backgroundColor;
  final Color gridColor;

  @override
  State<FloorPlanCanvas> createState() => _FloorPlanCanvasState();
}

class _FloorPlanCanvasState extends State<FloorPlanCanvas> {
  final _boardKey = GlobalKey();
  Offset? _dragOffset;

  Offset? _boardPoint(Offset globalPosition) {
    final board = _boardKey.currentContext?.findRenderObject();
    return board is RenderBox ? board.globalToLocal(globalPosition) : null;
  }

  PlanItem? _hit(Offset point) {
    for (final item in widget.controller.plan.items.reversed) {
      final rect = Rect.fromLTWH(
        item.x,
        item.y,
        item.visibleWidth,
        item.visibleHeight,
      );
      if (rect.contains(point)) return item;
    }
    return null;
  }

  void _startDrag(DragStartDetails details) {
    final point = _boardPoint(details.globalPosition);
    if (point == null) return;
    final item = _hit(point);
    widget.controller.select(item?.id);
    _dragOffset = item == null ? null : point - Offset(item.x, item.y);
  }

  void _updateDrag(DragUpdateDetails details) {
    final point = _boardPoint(details.globalPosition);
    final offset = _dragOffset;
    if (point == null || offset == null) return;
    final target = point - offset;
    widget.controller.moveSelected(
      target.dx,
      target.dy,
      snap: widget.snapToGrid,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final plan = widget.controller.plan;
        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            key: _boardKey,
            width: plan.width,
            height: plan.height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              dragStartBehavior: DragStartBehavior.down,
              onTapUp: (details) {
                final point = _boardPoint(details.globalPosition);
                if (point != null) {
                  widget.controller.select(_hit(point)?.id);
                }
              },
              onPanStart: _startDrag,
              onPanUpdate: _updateDrag,
              onPanEnd: (_) => _dragOffset = null,
              onPanCancel: () => _dragOffset = null,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.hardEdge,
                children: [
                  CustomPaint(
                    painter: _GridPainter(
                      widget.controller.gridSize,
                      widget.backgroundColor,
                      widget.gridColor,
                    ),
                  ),
                  for (final item in plan.items)
                    Positioned(
                      left: item.x,
                      top: item.y,
                      width: item.visibleWidth,
                      height: item.visibleHeight,
                      child: _PlanTile(
                        item: item,
                        selected: item.id == widget.controller.selectedId,
                        onSelect: () => widget.controller.select(item.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.step, this.background, this.lineColor);
  final double step;
  final Color background;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    // Limit the line count even for unusually small grid settings.
    final safeStep = step < 4 ? 4.0 : step;
    for (double x = 0; x <= size.width; x += safeStep) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += safeStep) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) =>
      step != oldDelegate.step ||
      background != oldDelegate.background ||
      lineColor != oldDelegate.lineColor;
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.item,
    required this.selected,
    required this.onSelect,
  });

  final PlanItem item;
  final bool selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final room = item.kind == PlanItemKind.room;
    final border = selected
        ? const Color(0xff1465d8)
        : room
            ? const Color(0xff53657b)
            : const Color(0xff927c55);
    return Semantics(
      label: item.label,
      selected: selected,
      button: true,
      onTap: onSelect,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: room ? const Color(0xffe8eef5) : const Color(0xffead9b8),
          border: Border.all(color: border, width: selected ? 4 : 2),
          borderRadius: BorderRadius.circular(room ? 0 : 5),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: RotatedBox(
              quarterTurns: item.quarterTurns,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  style: const TextStyle(
                    color: Color(0xff243148),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
