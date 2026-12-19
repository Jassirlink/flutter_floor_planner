import 'package:flutter/material.dart';
import 'package:flutter_floor_planner/flutter_floor_planner.dart';

void main() => runApp(const PlannerExample());

class PlannerExample extends StatelessWidget {
  const PlannerExample({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Floor Planner',
        theme: ThemeData(
          colorSchemeSeed: const Color(0xff1465d8),
          useMaterial3: true,
        ),
        home: const PlannerScreen(),
      );
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  late final FloorPlanController _controller;
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    _controller = FloorPlanController(
      plan: FloorPlan(width: 640, height: 480, items: [
        PlanItem(
          id: 'room', label: 'Living room', kind: PlanItemKind.room,
          x: 20, y: 20, width: 600, height: 440,
        ),
        PlanItem(
          id: 'sofa', label: 'Sofa', kind: PlanItemKind.furniture,
          x: 60, y: 60, width: 180, height: 80,
        ),
        PlanItem(
          id: 'table', label: 'Table', kind: PlanItemKind.furniture,
          x: 280, y: 200, width: 120, height: 80,
        ),
      ]),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addFurniture() {
    if (_controller.plan.width < 120 || _controller.plan.height < 60) {
      _showMessage('The imported board is too small for this item.');
      return;
    }
    String id;
    do {
      id = 'furniture-${_nextId++}';
    } while (_controller.plan.items.any((item) => item.id == id));
    _controller.addItem(
      PlanItem(
        id: id, label: 'Cabinet', kind: PlanItemKind.furniture,
        x: 0, y: 0, width: 120, height: 60,
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showJson() async {
    final input = TextEditingController(text: _controller.exportJson());
    try {
      final result = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Plan JSON'),
          content: TextField(
            controller: input,
            maxLines: 12,
            decoration: const InputDecoration(
              helperText: 'Copy to save, or paste a plan to import.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, input.text),
              child: const Text('Import'),
            ),
          ],
        ),
      );
      if (result != null && mounted) {
        try {
          _controller.importJson(result);
          _showMessage('Plan imported.');
        } on FormatException {
          _showMessage('Invalid JSON plan. No changes made.');
        }
      }
    } finally {
      input.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Floor Planner')),
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _controller.selectedItem == null
                        ? 'Tap or drag an item to edit your plan.'
                        : 'Selected: ${_controller.selectedItem!.label}',
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: FloorPlanCanvas(controller: _controller)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _addFurniture,
                        icon: const Icon(Icons.add),
                        label: const Text('Add furniture'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _controller.selectedItem == null
                            ? null
                            : () {
                                if (!_controller.rotateSelected()) {
                                  _showMessage('Not enough space to rotate.');
                                }
                              },
                        icon: const Icon(Icons.rotate_right),
                        label: const Text('Rotate'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _controller.selectedItem == null
                            ? null
                            : _controller.deleteSelected,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _showJson,
                        icon: const Icon(Icons.code),
                        label: const Text('JSON'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
