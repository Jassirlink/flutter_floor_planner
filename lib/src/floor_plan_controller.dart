import 'package:flutter/foundation.dart';

import 'floor_plan.dart';

/// Owns the current immutable plan and selection; notifies on changes.
///
/// The caller owns and should dispose the controller.
class FloorPlanController extends ChangeNotifier {
  FloorPlanController({required FloorPlan plan, this.gridSize = 20})
      : _plan = plan {
    if (!gridSize.isFinite || gridSize < 4) {
      throw ArgumentError.value(
          gridSize, 'gridSize', 'Must be at least 4 logical units.');
    }
  }

  FloorPlan _plan;
  String? _selectedId;

  final double gridSize;
  FloorPlan get plan => _plan;
  String? get selectedId => _selectedId;

  PlanItem? get selectedItem {
    for (final item in _plan.items) {
      if (item.id == _selectedId) return item;
    }
    return null;
  }

  void select(String? id) {
    if (id != null && !_plan.items.any((item) => item.id == id)) {
      throw ArgumentError.value(id, 'id', 'Unknown item.');
    }
    if (id == _selectedId) return;
    _selectedId = id;
    notifyListeners();
  }

  /// Adds an item and selects it. The item must initially fit the board.
  void addItem(PlanItem item) {
    _plan = _plan.withItems([..._plan.items, item]);
    _selectedId = item.id;
    notifyListeners();
  }

  /// Moves the selected item. Coordinates are clamped to the plan.
  void moveSelected(double x, double y, {bool snap = true}) {
    final item = selectedItem;
    if (item == null) return;
    if (!x.isFinite || !y.isFinite) {
      throw ArgumentError('Coordinates must be finite.');
    }
    final nextX = snap ? (x / gridSize).round() * gridSize : x;
    final nextY = snap ? (y / gridSize).round() * gridSize : y;
    final moved = item.copyWith(
      x: nextX.clamp(0.0, _plan.width - item.visibleWidth).toDouble(),
      y: nextY.clamp(0.0, _plan.height - item.visibleHeight).toDouble(),
    );
    if (moved.x != item.x || moved.y != item.y) _replace(moved);
  }

  /// Rotates clockwise by 90 degrees; returns false if it cannot fit.
  bool rotateSelected() {
    final item = selectedItem;
    if (item == null) return false;
    final rotated = item.copyWith(quarterTurns: (item.quarterTurns + 1) % 4);
    if (rotated.visibleWidth > _plan.width ||
        rotated.visibleHeight > _plan.height) {
      return false;
    }
    _replace(rotated.copyWith(
      x: item.x.clamp(0.0, _plan.width - rotated.visibleWidth).toDouble(),
      y: item.y.clamp(0.0, _plan.height - rotated.visibleHeight).toDouble(),
    ));
    return true;
  }

  void deleteSelected() {
    final id = _selectedId;
    if (id == null) return;
    _plan = _plan.withItems(_plan.items.where((item) => item.id != id));
    _selectedId = null;
    notifyListeners();
  }

  String exportJson() => _plan.encode();

  /// Imports a valid document. Invalid data leaves the current plan intact.
  void importJson(String source) {
    final decoded = FloorPlan.decode(source);
    _plan = decoded;
    _selectedId = null;
    notifyListeners();
  }

  void _replace(PlanItem replacement) {
    _plan = _plan.withItems(_plan.items.map(
      (item) => item.id == replacement.id ? replacement : item,
    ));
    notifyListeners();
  }
}
