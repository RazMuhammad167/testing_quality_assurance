import 'dart:async';
import 'package:flutter/material.dart';

class WidgetTestingScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  const WidgetTestingScreen({super.key, required this.onOpenDrawer});

  @override
  State<WidgetTestingScreen> createState() => _WidgetTestingScreenState();
}

class _WidgetTestingScreenState extends State<WidgetTestingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  // Form sandbox
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _buttonPressed = false;
  bool _switchValue = false;

  // Tester logs
  final List<_LogEntry> _logs = [
    _LogEntry('// WidgetTester console ready.', LogType.info)
  ];

  // Auto-test runner
  bool _isRunning = false;
  int _activeStep = -1;
  double _progress = 0;

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Create test/widget/ folder',
      'pkg': 'flutter_test',
      'desc': 'Organize widget tests in test/widget/ with components/ and screens/ sub-folders.',
      'code': 'test/\n  widget/\n    components/\n      button_widget_test.dart\n      form_widget_test.dart\n    screens/\n      main_navigation_test.dart',
    },
    {
      'title': 'Write test for button widget',
      'pkg': 'flutter_test',
      'desc': 'Use testWidgets to verify button renders and is tappable.',
      'code': "testWidgets('ElevatedButton renders', (tester) async {\n  await tester.pumpWidget(MaterialApp(\n    home: Scaffold(\n      body: ElevatedButton(\n        onPressed: () {},\n        child: const Text('Tap Me'),\n      ),\n    ),\n  ));\n  expect(find.byType(ElevatedButton), findsOneWidget);\n  expect(find.text('Tap Me'), findsOneWidget);\n});",
    },
    {
      'title': 'Test button tap: tester.tap()',
      'pkg': 'flutter_test',
      'desc': 'Simulate a tap on the button and pump the frame.',
      'code': "await tester.tap(find.byType(ElevatedButton));\nawait tester.pump();\n\n// Or by key:\nawait tester.tap(find.byKey(const Key('validate_btn')));\nawait tester.pumpAndSettle();",
    },
    {
      'title': 'Verify callback called',
      'pkg': 'flutter_test',
      'desc': 'Assert that the onPressed callback was triggered after tap.',
      'code': "testWidgets('button callback fires', (tester) async {\n  bool tapped = false;\n  await tester.pumpWidget(MaterialApp(\n    home: Scaffold(\n      body: ElevatedButton(\n        onPressed: () => tapped = true,\n        child: const Text('Go'),\n      ),\n    ),\n  ));\n  await tester.tap(find.byType(ElevatedButton));\n  await tester.pump();\n  expect(tapped, isTrue);\n});",
    },
    {
      'title': 'Test form validation',
      'pkg': 'flutter_test',
      'desc': 'Trigger form validation and assert error state is shown.',
      'code': "testWidgets('form shows errors on empty submit', (tester) async {\n  final formKey = GlobalKey<FormState>();\n  await tester.pumpWidget(/* form widget */);\n\n  // Submit without filling fields\n  await tester.tap(find.byType(ElevatedButton));\n  await tester.pump();\n\n  expect(find.text('Email is required'), findsOneWidget);\n});",
    },
    {
      'title': 'Enter text: tester.enterText()',
      'pkg': 'flutter_test',
      'desc': 'Simulate keyboard input into a TextFormField.',
      'code': "// Enter valid email\nawait tester.enterText(\n  find.byType(TextFormField),\n  'test@example.com',\n);\nawait tester.pump();\n\n// Enter invalid email\nawait tester.enterText(\n  find.byType(TextFormField),\n  'not-an-email',\n);\nawait tester.pump();",
    },
    {
      'title': 'Test error message display',
      'pkg': 'flutter_test',
      'desc': 'Assert validation error text appears for invalid input.',
      'code': "await tester.enterText(\n  find.byType(TextFormField), 'bad');\nawait tester.tap(find.byType(ElevatedButton));\nawait tester.pump();\n\nexpect(\n  find.text('Enter a valid email'),\n  findsOneWidget,\n);\nexpect(\n  find.text('Email is required'),\n  findsNothing,\n);",
    },
    {
      'title': 'Test navigation: find.byType()',
      'pkg': 'flutter_test',
      'desc': 'Verify navigation pushes the correct screen type.',
      'code': "testWidgets('navigates to detail screen', (tester) async {\n  await tester.pumpWidget(const MaterialApp(\n    home: MainNavigationScreen(),\n  ));\n\n  // Tap bottom nav item\n  await tester.tap(find.byIcon(Icons.widgets_outlined));\n  await tester.pumpAndSettle();\n\n  expect(find.byType(WidgetTestingScreen), findsOneWidget);\n});",
    },
    {
      'title': 'Verify new screen appears',
      'pkg': 'flutter_test',
      'desc': 'Check that the new screen title or key widget is visible.',
      'code': "// After navigation tap:\nawait tester.pumpAndSettle();\n\nexpect(\n  find.text('Task 14.2 — Widget Testing'),\n  findsOneWidget,\n);\nexpect(\n  find.byType(WidgetTestingScreen),\n  findsOneWidget,\n);",
    },
    {
      'title': 'Test state changes',
      'pkg': 'flutter_test',
      'desc': 'Verify widget state updates correctly after user interaction.',
      'code': "testWidgets('Switch toggles state', (tester) async {\n  await tester.pumpWidget(/* switch widget */);\n\n  final switchFinder = find.byType(Switch);\n  expect(tester.widget<Switch>(switchFinder).value, isFalse);\n\n  await tester.tap(switchFinder);\n  await tester.pump();\n\n  expect(tester.widget<Switch>(switchFinder).value, isTrue);\n});",
    },
    {
      'title': 'Use pumpAndSettle()',
      'pkg': 'flutter_test',
      'desc': 'Wait for all animations, timers and async operations to complete.',
      'code': "// Wait for animations to finish:\nawait tester.pumpAndSettle();\n\n// With custom timeout:\nawait tester.pumpAndSettle(\n  const Duration(seconds: 3),\n);\n\n// Pump specific duration:\nawait tester.pump(const Duration(milliseconds: 500));",
    },
    {
      'title': 'Test all custom widgets',
      'pkg': 'flutter_test',
      'desc': 'Exercise all custom widgets: cards, badges, progress bars, dialogs.',
      'code': "testWidgets('StatCard renders value', (tester) async {\n  await tester.pumpWidget(MaterialApp(\n    home: Scaffold(\n      body: _StatCard(\n        label: 'Passed', value: 42, color: Colors.green),\n    ),\n  ));\n  expect(find.text('42'), findsOneWidget);\n  expect(find.text('Passed'), findsOneWidget);\n});",
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _addLog(String msg, LogType type) {
    if (!mounted) return;
    setState(() {
      _logs.add(_LogEntry(msg, type));
      if (_logs.length > 40) _logs.removeAt(0);
    });
  }

  void _simulateTap() {
    _addLog("tester.tap(find.byKey(Key('validate_btn')))", LogType.action);
    setState(() => _buttonPressed = true);
    final valid = _formKey.currentState?.validate() ?? false;
    _addLog(
        valid ? '✓ Validation passed. Callback fired.' : '✗ Validation failed. Error shown.',
        valid ? LogType.pass : LogType.fail);
    _addLog('tester.pumpAndSettle()', LogType.action);
  }

  void _simulateType(String text) {
    _emailCtrl.text = text;
    _addLog("tester.enterText(find.byType(TextFormField), '$text')",
        LogType.action);
    _addLog('tester.pump()', LogType.action);
  }

  void _toggleSwitch() {
    setState(() => _switchValue = !_switchValue);
    _addLog(
        'tester.tap(find.byType(Switch)) → value: $_switchValue', LogType.action);
    _addLog(
        "expect(tester.widget<Switch>(...).value, ${_switchValue ? 'isTrue' : 'isFalse'}) ✓",
        LogType.pass);
  }

  Future<void> _runAutoTests() async {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
      _progress = 0;
      _activeStep = 0;
      _logs.clear();
    });
    _addLog('// Starting Automated Widget Test Suite...', LogType.info);

    for (int i = 0; i < _steps.length; i++) {
      if (!mounted) return;
      setState(() => _activeStep = i);
      _addLog('▶ Step ${i + 1}/12: ${_steps[i]['title']}', LogType.action);

      if (i == 1) _addLog('  pumpWidget(MaterialApp(home: ElevatedButton(...)))', LogType.action);
      if (i == 2) {
        _addLog('  tester.tap(find.byType(ElevatedButton))', LogType.action);
        setState(() => _buttonPressed = true);
      }
      if (i == 5) {
        _addLog("  tester.enterText(..., 'student@neuro.app')", LogType.action);
        setState(() => _emailCtrl.text = 'student@neuro.app');
      }
      if (i == 9) {
        _addLog('  tester.tap(find.byType(Switch))', LogType.action);
        setState(() => _switchValue = true);
      }
      if (i == 10) _addLog('  await tester.pumpAndSettle()', LogType.action);

      await Future.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      setState(() => _progress = ((i + 1) / _steps.length) * 100);
      _addLog('  ✓ Step ${i + 1} passed', LogType.pass);
    }

    if (!mounted) return;
    setState(() {
      _isRunning = false;
      _activeStep = -1;
    });
    _addLog('✓ All 12 widget tests passed!', LogType.pass);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.menu), onPressed: widget.onOpenDrawer),
        title: const Text('Task 14.2 — Widget Testing'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _GradientHeader(
            tag: 'WEEK 14 • TASK 14.2',
            title: 'UI Component Sandbox',
            subtitle:
                'Test widget rendering, button taps, form validation, navigation, state changes using WidgetTester.',
            icon: Icons.layers_outlined,
            colors: [Colors.teal.shade700, const Color(0xFF10B981)],
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 6, children: const [
            _PkgBadge(name: 'flutter_test (SDK)', color: Colors.teal),
            _PkgBadge(name: 'integration_test', color: Colors.orange),
          ]),
          const SizedBox(height: 14),
          _buildSandboxAndLogs(isDark),
          const SizedBox(height: 14),
          _buildStateDemo(isDark),
          if (_progress > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: _progress / 100,
                minHeight: 8,
                backgroundColor:
                    isDark ? Colors.grey[850] : Colors.grey[300],
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Colors.teal),
              ),
            ),
          ],
          const SizedBox(height: 18),
          const Text('Implementation Checklist (12 Steps)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Tap any step to expand code snippet.',
              style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 10),
          ...List.generate(
              _steps.length,
              (i) => _buildTile(
                    index: i,
                    title: _steps[i]['title'] as String,
                    pkg: _steps[i]['pkg'] as String,
                    desc: _steps[i]['desc'] as String,
                    code: _steps[i]['code'] as String,
                    isActive: _activeStep == i,
                    isDone: _progress >= ((i + 1) / _steps.length) * 100,
                    isDark: isDark,
                  )),
        ]),
      ),
    );
  }

  Widget _buildSandboxAndLogs(bool isDark) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Left: form sandbox
      Expanded(
        flex: 5,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _box(isDark),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(
                child: Text('Widget Sandbox',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    overflow: TextOverflow.ellipsis),
              ),
              Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(
                      color: Colors.green, shape: BoxShape.circle)),
            ]),
            const Divider(height: 18),
            Form(
              key: _formKey,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Email',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: InputDecoration(
                        hintText: 'Enter email',
                        filled: true,
                        fillColor: isDark ? Colors.black38 : Colors.white,
                        isDense: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Email is required';
                        if (!v.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        key: const Key('validate_btn'),
                        onPressed: _simulateTap,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal[600],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8))),
                        child: const Text('Validate Form'),
                      ),
                    ),
                  ]),
            ),
            const SizedBox(height: 12),
            const Text('Quick Presets:',
                style: TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _simulateType('bad-email'),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      textStyle: const TextStyle(fontSize: 10)),
                  child: const Text('Bad Email'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _simulateType('admin@domain.com'),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      textStyle: const TextStyle(fontSize: 10)),
                  child: const Text('Good Email'),
                ),
              ),
            ]),
          ]),
        ),
      ),
      const SizedBox(width: 10),
      // Right: tester logs
      Expanded(
        flex: 5,
        child: Container(
          height: 260,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(14)),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('WidgetTester Logs',
                          style: TextStyle(
                              color: Colors.tealAccent,
                              fontFamily: 'monospace',
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                      if (_isRunning)
                        const SizedBox(
                            width: 10, height: 10,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.tealAccent)),
                    ]),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: _logs.length,
                    itemBuilder: (_, i) {
                      final log = _logs[i];
                      return Text(log.message,
                          style: TextStyle(
                              color: log.type == LogType.pass
                                  ? Colors.greenAccent
                                  : log.type == LogType.fail
                                      ? Colors.redAccent
                                      : log.type == LogType.action
                                          ? Colors.cyanAccent
                                          : Colors.grey[400],
                              fontFamily: 'monospace',
                              fontSize: 10));
                    },
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isRunning ? null : _runAutoTests,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 32),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8))),
                  child: Text(_isRunning ? 'Running…' : 'Run Auto Test Suite',
                      style: const TextStyle(fontSize: 11)),
                ),
              ]),
        ),
      ),
    ]);
  }

  Widget _buildStateDemo(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _box(isDark),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('State Change Demo',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 4),
        Text('Tap the switch to simulate tester.tap() + state verification',
            style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        const SizedBox(height: 10),
        Row(children: [
          const Text('Dark Mode Switch:', style: TextStyle(fontSize: 13)),
          const Spacer(),
          Switch(
            value: _switchValue,
            activeColor: Colors.teal,
            onChanged: (_) => _toggleSwitch(),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: (_switchValue ? Colors.green : Colors.red)
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: _switchValue ? Colors.green : Colors.red)),
            child: Text(_switchValue ? 'true ✓' : 'false ✗',
                style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: _switchValue ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
        const SizedBox(height: 6),
        Text(
            "expect(tester.widget<Switch>(find.byType(Switch)).value, ${_switchValue ? 'isTrue' : 'isFalse'});",
            style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: Colors.blue)),
      ]),
    );
  }

  Widget _buildTile({
    required int index,
    required String title,
    required String pkg,
    required String desc,
    required String code,
    required bool isActive,
    required bool isDone,
    required bool isDark,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: isActive ? 4 : 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isActive
                ? Colors.teal
                : isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.05)),
      ),
      child: ExpansionTile(
        leading: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
              color: isActive
                  ? Colors.teal.withOpacity(0.2)
                  : isDone
                      ? Colors.green.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle),
          child: Center(
            child: isActive
                ? RotationTransition(
                    turns: _pulseController,
                    child: const Icon(Icons.sync, color: Colors.teal, size: 16))
                : isDone
                    ? const Icon(Icons.check, color: Colors.green, size: 16)
                    : Text('${index + 1}',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 12)),
          ),
        ),
        title: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                decoration: isDone ? TextDecoration.lineThrough : null,
                color: isDone
                    ? Colors.grey
                    : isDark
                        ? Colors.white
                        : Colors.black87)),
        subtitle: Text('Step ${index + 1} • $pkg',
            style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(desc,
                      style: const TextStyle(fontSize: 13, height: 1.5)),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: isDark ? Colors.black26 : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.black.withOpacity(0.05))),
                    child: SelectableText(code,
                        style: const TextStyle(
                            fontFamily: 'monospace', fontSize: 11)),
                  ),
                ]),
          ),
        ],
      ),
    );
  }

  BoxDecoration _box(bool isDark) => BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[100],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : Colors.black.withOpacity(0.06)),
      );
}

enum LogType { info, action, pass, fail }

class _LogEntry {
  final String message;
  final LogType type;
  _LogEntry(this.message, this.type);
}

// Shared widgets (imported from unit_testing_screen via same file scope)
class _GradientHeader extends StatelessWidget {
  final String tag, title, subtitle;
  final IconData icon;
  final List<Color> colors;
  const _GradientHeader(
      {required this.tag,
      required this.title,
      required this.subtitle,
      required this.icon,
      required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: colors[0].withOpacity(0.35),
              blurRadius: 14,
              offset: const Offset(0, 7))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20)),
            child: Text(tag,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11)),
          ),
          Icon(icon, color: Colors.white, size: 28),
        ]),
        const SizedBox(height: 12),
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(subtitle,
            style: TextStyle(
                color: Colors.white.withOpacity(0.9), fontSize: 13)),
      ]),
    );
  }
}

class _PkgBadge extends StatelessWidget {
  final String name;
  final Color color;
  const _PkgBadge({required this.name, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Text(name,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
