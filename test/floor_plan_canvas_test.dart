import 'package:flutter/widgets.dart';
import 'package:flutter_floor_planner/flutter_floor_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tap selects a visible item', (tester) async {
    final controller = FloorPlanController(
      plan: FloorPlan(width: 300, height: 200, items: [
        PlanItem(
          id: 'chair',
          label: 'Chair',
          kind: PlanItemKind.furniture,
          x: 20,
          y: 20,
          width: 80,
          height: 40,
        ),
      ]),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            height: 200,
            child: FloorPlanCanvas(controller: controller),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Chair'));
    await tester.pump();
    expect(controller.selectedId, 'chair');
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
