import 'dart:convert';

/// The visual category of a rectangular layout item.
enum PlanItemKind { room, furniture }

/// A rectangular object on the plan, measured in logical canvas units.
///
/// [x] and [y] refer to the top-left corner of the visible bounding box.
/// A quarter turn swaps the visible width and height.
class PlanItem {
  PlanItem({
    required this.id,
    required this.label,
    required this.kind,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.quarterTurns = 0,
  }) {
    if (id.trim().isEmpty || label.trim().isEmpty) {
      throw ArgumentError('Item ID and label must not be empty.');
    }
    if (!x.isFinite ||
        !y.isFinite ||
        x < 0 ||
        y < 0 ||
        !width.isFinite ||
        !height.isFinite ||
        width <= 0 ||
        height <= 0) {
      throw ArgumentError('Item coordinates and dimensions must be valid.');
    }
    if (quarterTurns < 0 || quarterTurns > 3) {
      throw ArgumentError.value(quarterTurns, 'quarterTurns', 'Use 0–3.');
    }
  }

  final String id;
  final String label;
  final PlanItemKind kind;
  final double x;
  final double y;
  final double width;
  final double height;
  final int quarterTurns;

  double get visibleWidth => quarterTurns.isOdd ? height : width;
  double get visibleHeight => quarterTurns.isOdd ? width : height;

  PlanItem copyWith({double? x, double? y, int? quarterTurns}) => PlanItem(
        id: id,
        label: label,
        kind: kind,
        x: x ?? this.x,
        y: y ?? this.y,
        width: width,
        height: height,
        quarterTurns: quarterTurns ?? this.quarterTurns,
      );

  Map<String, Object> toJson() => {
        'id': id,
        'label': label,
        'kind': kind.name,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'quarterTurns': quarterTurns,
      };

  factory PlanItem.fromJson(Map<String, dynamic> json) {
    try {
      return PlanItem(
        id: json['id'] as String,
        label: json['label'] as String,
        kind: PlanItemKind.values.byName(json['kind'] as String),
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        quarterTurns: json['quarterTurns'] as int,
      );
    } on Object catch (error) {
      throw FormatException('Invalid layout item: $error');
    }
  }
}

/// Immutable layout data. This format is local and versioned.
class FloorPlan {
  FloorPlan({
    required this.width,
    required this.height,
    Iterable<PlanItem> items = const [],
  }) : items = List.unmodifiable(items) {
    if (!width.isFinite ||
        !height.isFinite ||
        width <= 0 ||
        height <= 0 ||
        width > 10000 ||
        height > 10000) {
      throw ArgumentError(
          'Canvas dimensions must be between 0 and 10000 units.');
    }
    final ids = <String>{};
    for (final item in this.items) {
      if (!ids.add(item.id)) {
        throw ArgumentError('Duplicate item ID: ${item.id}');
      }
      if (item.x + item.visibleWidth > width ||
          item.y + item.visibleHeight > height) {
        throw ArgumentError('Item ${item.id} exceeds canvas bounds.');
      }
    }
  }

  final double width;
  final double height;
  final List<PlanItem> items;

  FloorPlan withItems(Iterable<PlanItem> items) =>
      FloorPlan(width: width, height: height, items: items);

  Map<String, Object> toJson() => {
        'version': 1,
        'width': width,
        'height': height,
        'items': items.map((item) => item.toJson()).toList(),
      };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  factory FloorPlan.decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }
    try {
      if (decoded['version'] != 1) {
        throw const FormatException('Unsupported floor plan format.');
      }
      return FloorPlan(
        width: (decoded['width'] as num).toDouble(),
        height: (decoded['height'] as num).toDouble(),
        items: (decoded['items'] as List).map(
          (item) => PlanItem.fromJson(item as Map<String, dynamic>),
        ),
      );
    } on Object catch (error) {
      throw FormatException('Invalid floor plan: $error');
    }
  }
}
