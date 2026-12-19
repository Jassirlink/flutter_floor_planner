import 'package:flutter_floor_planner/flutter_floor_planner.dart';
import 'package:flutter_test/flutter_test.dart';

PlanItem item({String id = 'table', double x = 20, double y = 20}) => PlanItem(
      id: id,
      label: 'Table',
      kind: PlanItemKind.furniture,
      x: x,
      y: y,
      width: 80,
      height: 40,
    );

void main() {
  late FloorPlanController controller;

  setUp(() {
    controller = FloorPlanController(
      plan: FloorPlan(width: 300, height: 200, items: [item()]),
    );
  });

  tearDown(() => controller.dispose());

  test('movement snaps to grid and clamps to canvas', () {
    controller.select('table');
    controller.moveSelected(73, 91);
    expect(controller.selectedItem!.x, 80);
    expect(controller.selectedItem!.y, 100);
    controller.moveSelected(1000, -30);
    expect(controller.selectedItem!.x, 220);
    expect(controller.selectedItem!.y, 0);
  });

  test('rotation swaps visible dimensions and preserves valid bounds', () {
    controller.select('table');
    controller.moveSelected(220, 160);
    expect(controller.rotateSelected(), isTrue);
    expect(controller.selectedItem!.visibleWidth, 40);
    expect(controller.selectedItem!.visibleHeight, 80);
    expect(controller.selectedItem!.y, 120);
  });

  test('duplicate IDs and invalid sizes are rejected', () {
    expect(() => controller.addItem(item()), throwsArgumentError);
    expect(
      () => FloorPlan(width: 0, height: 200),
      throwsArgumentError,
    );
    expect(
      () => FloorPlan(width: 100, height: 100, items: [item(x: 40)]),
      throwsArgumentError,
    );
  });

  test('JSON round trip and malformed imports', () {
    final source = controller.exportJson();
    final restored = FloorPlan.decode(source);
    expect(restored.toJson(), controller.plan.toJson());
    expect(() => controller.importJson('not JSON'), throwsFormatException);
    expect(controller.exportJson(), source);
    controller.importJson(source);
    expect(controller.selectedId, isNull);
  });

  test('delete clears selection and notifies', () {
    controller.select('table');
    var calls = 0;
    controller.addListener(() => calls++);
    controller.deleteSelected();
    expect(controller.plan.items, isEmpty);
    expect(controller.selectedItem, isNull);
    expect(calls, 1);
  });

  test('rotation that cannot fit leaves the original unchanged', () {
    final small = FloorPlanController(
      plan: FloorPlan(
        width: 130,
        height: 60,
        items: [
          PlanItem(
            id: 'long',
            label: 'Long',
            kind: PlanItemKind.furniture,
            x: 0,
            y: 0,
            width: 120,
            height: 40,
          ),
        ],
      ),
    );
    small.select('long');
    expect(small.rotateSelected(), isFalse);
    expect(small.selectedItem!.quarterTurns, 0);
    small.dispose();
  });
}
