import 'package:flutter/material.dart';
import 'package:button_group_m3e/button_group_m3e.dart';
import 'package:button_m3e/button_m3e.dart';

void main() {
  runApp(const SelectionDemoApp());
}

class SelectionDemoApp extends StatelessWidget {
  const SelectionDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ButtonGroupM3E Selection Demo',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const SelectionDemoScreen(),
    );
  }
}

class SelectionDemoScreen extends StatefulWidget {
  const SelectionDemoScreen({super.key});

  @override
  State<SelectionDemoScreen> createState() => _SelectionDemoScreenState();
}

class _SelectionDemoScreenState extends State<SelectionDemoScreen> {
  // For external selection control (using selectedIndex)
  int _selectedConnectedIndex = 0;
  int _selectedNonConnectedIndex = 1;

  // For toggle selection control (using action.selected and action.onSelectedChange)
  List<bool> _toggleStates = [false, true, false, true];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ButtonGroupM3E Selection Demo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Demo 1: Connected + Selection with external control
              const Text(
                'Connected + Selection (External Control):',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ButtonGroupM3E(
                  type: ButtonGroupM3EType.connected,
                  selection: true,
                  selectedIndex: _selectedConnectedIndex,
                  style: ButtonM3EStyle.filled,
                  actions: [
                    ButtonGroupM3EAction(
                      label: const Text('Option 1'),
                      onPressed: () {
                        setState(() {
                          _selectedConnectedIndex = 0;
                          print('Selected: Option 1 (Index 0)');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Option 2'),
                      onPressed: () {
                        setState(() {
                          _selectedConnectedIndex = 1;
                          print('Selected: Option 2 (Index 1)');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Option 3'),
                      onPressed: () {
                        setState(() {
                          _selectedConnectedIndex = 2;
                          print('Selected: Option 3 (Index 2)');
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Demo 2: Non-Connected + Selection with external control
              const Text(
                'Non-Connected + Selection (External Control):',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ButtonGroupM3E(
                  type: ButtonGroupM3EType.standard, // Non-connected
                  selection: true,
                  selectedIndex: _selectedNonConnectedIndex,
                  style: ButtonM3EStyle.tonal,
                  actions: [
                    ButtonGroupM3EAction(
                      label: const Text('Left'),
                      onPressed: () {
                        setState(() {
                          _selectedNonConnectedIndex = 0;
                          print('Selected: Left (Index 0)');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Center'),
                      onPressed: () {
                        setState(() {
                          _selectedNonConnectedIndex = 1;
                          print('Selected: Center (Index 1)');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Right'),
                      onPressed: () {
                        setState(() {
                          _selectedNonConnectedIndex = 2;
                          print('Selected: Right (Index 2)');
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Demo 3: Connected + Toggle Selection (internal control)
              const Text(
                'Connected + Toggle Selection (Internal Control):',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ButtonGroupM3E(
                  type: ButtonGroupM3EType.connected,
                  selection: true, // This enables the selection styling
                  style: ButtonM3EStyle.outlined,
                  actions: [
                    ButtonGroupM3EAction(
                      label: const Text('Toggle 1'),
                      selected: _toggleStates[0],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[0] = selected;
                          print('Toggle 1: $selected');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Toggle 2'),
                      selected: _toggleStates[1],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[1] = selected;
                          print('Toggle 2: $selected');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Toggle 3'),
                      selected: _toggleStates[2],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[2] = selected;
                          print('Toggle 3: $selected');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('Toggle 4'),
                      selected: _toggleStates[3],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[3] = selected;
                          print('Toggle 4: $selected');
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Demo 4: Non-Connected + Toggle Selection (internal control)
              const Text(
                'Non-Connected + Toggle Selection (Internal Control):',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ButtonGroupM3E(
                  type: ButtonGroupM3EType.standard, // Non-connected
                  selection: true, // This enables the selection styling
                  style: ButtonM3EStyle.text,
                  actions: [
                    ButtonGroupM3EAction(
                      label: const Text('A'),
                      selected: _toggleStates[0],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[0] = selected;
                          print('A selected: $selected');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('B'),
                      selected: _toggleStates[1],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[1] = selected;
                          print('B selected: $selected');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('C'),
                      selected: _toggleStates[2],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[2] = selected;
                          print('C selected: $selected');
                        });
                      },
                    ),
                    ButtonGroupM3EAction(
                      label: const Text('D'),
                      selected: _toggleStates[3],
                      onSelectedChange: (bool selected) {
                        setState(() {
                          _toggleStates[3] = selected;
                          print('D selected: $selected');
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // State Display
              const Text(
                'Current Selection State:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          'Connected Selected Index: $_selectedConnectedIndex'),
                      Text(
                          'Non-Connected Selected Index: $_selectedNonConnectedIndex'),
                      Text('Toggle States: ${_toggleStates.join(", ")}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
