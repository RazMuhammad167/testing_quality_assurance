import 'package:flutter/material.dart';
import '../utils/validation_utils.dart';
import '../utils/formatting_utils.dart';

class UnitTestingScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  const UnitTestingScreen({super.key, required this.onOpenDrawer});

  @override
  State<UnitTestingScreen> createState() => _UnitTestingScreenState();
}

class _UnitTestingScreenState extends State<UnitTestingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isRunning = false;
  double _coverage = 0.0;
  int _activeStep = -1;
  int _passed = 0, _failed = 0, _skipped = 0;
  String _statusText = 'Press "Run Tests" to simulate all 12 steps';

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Add test & mockito packages',
      'pkg': 'test, mockito',
      'desc': 'Add test, mockito, build_runner and coverage to pubspec.yaml dev_dependencies.',
      'code': 'dev_dependencies:\n  flutter_test:\n    sdk: flutter\n  test: ^1.24.9\n  mockito: ^5.4.4\n  build_runner: ^2.4.9\n  coverage: ^1.7.2',
    },
    {
      'title': 'Create test/unit/ folder',
      'pkg': 'flutter_test',
      'desc': 'Organize unit tests separately from widget and integration tests.',
      'code': 'test/\n  unit/\n    models/\n      test_result_test.dart\n    providers/\n      navigation_provider_test.dart\n    utils/\n      validation_utils_test.dart',
    },
    {
      'title': 'Write tests for model classes',
      'pkg': 'test',
      'desc': 'Test all model constructors, properties, equality and toString.',
      'code': "group('TestResult', () {\n  test('creates with required params', () {\n    final r = TestResult(\n      testName: 'demo',\n      status: TestStatus.passed,\n      executionTime: const Duration(ms: 10),\n      assertions: [],\n      timestamp: DateTime.now(),\n    );\n    expect(r.testName, equals('demo'));\n    expect(r.status, equals(TestStatus.passed));\n  });\n});",
    },
    {
      'title': 'Test toJson() & fromJson()',
      'pkg': 'test',
      'desc': 'Validate JSON serialization round-trip integrity for all models.',
      'code': "test('round-trip serialization', () {\n  final original = TestResult(\n    testName: 'test',\n    status: TestStatus.passed,\n    executionTime: const Duration(ms: 50),\n    assertions: [],\n    timestamp: DateTime(2024),\n  );\n  final json = original.toJson();\n  final restored = TestResult.fromJson(json);\n  expect(restored, equals(original));\n});",
    },
    {
      'title': 'Create provider tests',
      'pkg': 'provider, test',
      'desc': 'Verify state flows, notifyListeners triggers and provider disposal.',
      'code': "test('NavigationProvider navigates to index', () async {\n  final provider = NavigationProvider();\n  bool notified = false;\n  provider.addListener(() => notified = true);\n  await provider.navigateToIndex(1);\n  expect(provider.currentIndex, equals(1));\n  expect(notified, isTrue);\n  provider.dispose();\n});",
    },
    {
      'title': 'Mock dependencies with Mockito',
      'pkg': 'mockito',
      'desc': 'Generate mock classes using @GenerateMocks and build_runner.',
      'code': "import 'package:mockito/annotations.dart';\nimport 'package:mockito/mockito.dart';\n\n@GenerateMocks([TestExecutionService])\nvoid main() {\n  final mock = MockTestExecutionService();\n  when(mock.runUnitTests())\n    .thenAnswer((_) async => mockResult);\n}",
    },
    {
      'title': 'Test all provider methods',
      'pkg': 'mockito, test',
      'desc': 'Exercise complete provider interface with mocked service interactions.',
      'code': "test('executeUnitTests calls service', () async {\n  when(mockService.getTestProgress())\n    .thenAnswer((_) => const Stream.empty());\n  when(mockService.runUnitTests())\n    .thenAnswer((_) async => testResult);\n\n  await provider.executeUnitTests();\n\n  verify(mockService.runUnitTests()).called(1);\n  expect(provider.hasResults, isTrue);\n});",
    },
    {
      'title': 'Write utility function tests',
      'pkg': 'test',
      'desc': 'Test ValidationUtils and FormattingUtils with valid, invalid and edge cases.',
      'code': "test('ValidationUtils email validation', () {\n  expect(ValidationUtils.isValidEmail('a@b.com'), isTrue);\n  expect(ValidationUtils.isValidEmail('bad'), isFalse);\n  expect(ValidationUtils.isValidEmail(''), isFalse);\n});\n\ntest('FormattingUtils coverage format', () {\n  expect(FormattingUtils.formatCoverage(85.6), '85.6%');\n  expect(FormattingUtils.formatDuration(\n    const Duration(seconds: 90)), '1m 30s');\n});",
    },
    {
      'title': 'Test validation functions',
      'pkg': 'test',
      'desc': 'Assert bounds, empty checks, null handling and invalid input rejection.',
      'code': "test('password validation', () {\n  expect(ValidationUtils.validatePassword('123'),\n    isNotNull); // too short\n  expect(ValidationUtils.validatePassword('secure123'),\n    isNull);   // valid\n});\n\ntest('range validation', () {\n  expect(ValidationUtils.isInRange(5, 1, 10), isTrue);\n  expect(ValidationUtils.isInRange(15, 1, 10), isFalse);\n  expect(ValidationUtils.isPositive(0), isFalse);\n  expect(ValidationUtils.isPositive(1), isTrue);\n});",
    },
    {
      'title': 'Run tests: flutter test',
      'pkg': 'flutter CLI',
      'desc': 'Execute all unit test suites through the terminal command.',
      'code': '\$ flutter test\n\n00:01 +0: loading test/unit/models/test_result_test.dart\n00:03 +12: All tests passed!\n00:04 +28: All tests passed!\n00:05 +42: All tests passed!\n\nAll 42 tests passed.',
    },
    {
      'title': 'Generate coverage report',
      'pkg': 'coverage',
      'desc': 'Dump LCOV coverage data file using flutter test --coverage.',
      'code': '\$ flutter test --coverage\n\nGenerating coverage report...\ncoverage/lcov.info generated.\n\n\$ genhtml coverage/lcov.info \\\n  -o coverage/html\n\nWriting data to coverage/html/index.html',
    },
    {
      'title': 'Review coverage report',
      'pkg': 'lcov, html',
      'desc': 'Open HTML report and verify 80%+ overall coverage threshold is met.',
      'code': '\$ open coverage/html/index.html\n\n┌─────────────────────────────────┐\n│  Overall Coverage: 85.6%  ✓    │\n│  Lines:     856 / 1000  85.6%  │\n│  Functions: 104 / 114   91.2%  │\n│  Branches:  157 / 200   78.4%  │\n└─────────────────────────────────┘',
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
    super.dispose();
  }

  Future<void> _runTests() async {
    if (_isRunning) return;
    setState(() {
      _isRunning = true;
      _coverage = 0;
      _passed = 0;
      _failed = 0;
      _skipped = 0;
      _activeStep = 0;
    });

    for (int i = 0; i < _steps.length; i++) {
      if (!mounted) return;
      setState(() {
        _activeStep = i;
        _statusText = 'Step ${i + 1}/12 → ${_steps[i]['title']}';
      });
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      setState(() {
        _coverage = ((i + 1) / _steps.length) * 85.6;
        if (i < 9) {
          _passed += 4 + (i % 2);
          if (i == 3) _skipped += 1;
          if (i == 6) _failed += 1;
        }
      });
    }

    if (!mounted) return;
    setState(() {
      _isRunning = false;
      _activeStep = -1;
      _statusText =
          '✓ Done! Coverage: ${_coverage.toStringAsFixed(1)}% | $_passed passed · $_failed failed · $_skipped skipped';
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.greenAccent),
        const SizedBox(width: 8),
        Text(
            'Coverage ${_coverage.toStringAsFixed(1)}% — ${_coverage >= 80 ? "✓ PASSED" : "✗ FAILED"} (target 80%)'),
      ]),
      backgroundColor: _coverage >= 80 ? Colors.green[800] : Colors.red[800],
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.menu), onPressed: widget.onOpenDrawer),
        title: const Text('Task 14.1 — Unit Testing'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(),
          const SizedBox(height: 14),
          _buildPackages(['test', 'mockito', 'build_runner', 'coverage'],
              [Colors.blue, Colors.teal, Colors.indigo, Colors.purple]),
          const SizedBox(height: 14),
          _buildStatsRow(),
          const SizedBox(height: 14),
          _buildConsole(isDark),
          const SizedBox(height: 18),
          _buildLiveUtilsDemo(isDark),
          const SizedBox(height: 18),
          const Text('Implementation Checklist (12 Steps)',
              style:
                  TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
                    isDone: _coverage >= ((i + 1) / _steps.length) * 85.6,
                    isDark: isDark,
                    accentColor: Colors.blue,
                  )),
        ]),
      ),
    );
  }

  // ── Shared helpers ──────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return _GradientHeader(
      tag: 'WEEK 14 • TASK 14.1',
      title: 'Unit Testing Framework',
      subtitle:
          'Business logic, model serialization, provider methods & utility functions with Mockito. Target: 80% coverage.',
      icon: Icons.shield_outlined,
      colors: [Colors.blue.shade700, Colors.teal.shade500],
    );
  }

  Widget _buildPackages(List<String> names, List<Color> colors) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: List.generate(
          names.length,
          (i) => _PkgBadge(name: names[i], color: colors[i])),
    );
  }

  Widget _buildStatsRow() {
    return Row(children: [
      _StatCard(label: 'Passed', value: _passed, color: Colors.green),
      const SizedBox(width: 8),
      _StatCard(label: 'Failed', value: _failed, color: Colors.red),
      const SizedBox(width: 8),
      _StatCard(label: 'Skipped', value: _skipped, color: Colors.orange),
      const SizedBox(width: 8),
      _StatCard(
          label: 'Total',
          value: _passed + _failed + _skipped,
          color: Colors.blue),
    ]);
  }

  Widget _buildConsole(bool isDark) {
    final pct = _coverage;
    final barColor =
        pct >= 80 ? Colors.green : (pct > 0 ? Colors.orange : Colors.grey);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _boxDecoration(isDark),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            _dot(Colors.red), const SizedBox(width: 5),
            _dot(Colors.yellow), const SizedBox(width: 5),
            _dot(Colors.green),
          ]),
          Text('flutter_test_runner.sh',
              style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: isDark ? Colors.grey[400] : Colors.grey[600])),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Simulated Test Suite Runner',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(_statusText,
                      style: TextStyle(
                          color: _isRunning ? Colors.blue : Colors.grey,
                          fontSize: 11,
                          fontFamily: 'monospace'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ]),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: _isRunning ? null : _runTests,
            icon: _isRunning
                ? const SizedBox(
                    width: 14, height: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.play_arrow, size: 18),
            label: Text(_isRunning ? 'Running…' : 'Run Tests'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
          ),
        ]),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Code Coverage (LCOV)',
              style:
                  TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          Text('${pct.toStringAsFixed(1)}%',
              style: TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  color: barColor)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct / 100,
            minHeight: 12,
            backgroundColor:
                isDark ? Colors.grey[850] : Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Target: 80.0%',
              style:
                  TextStyle(fontSize: 11, color: Colors.grey[600])),
          if (pct >= 80)
            const Row(children: [
              Icon(Icons.check_circle, color: Colors.green, size: 13),
              SizedBox(width: 4),
              Text('Coverage Gate Passed',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.green,
                      fontWeight: FontWeight.bold)),
            ]),
        ]),
      ]),
    );
  }

  Widget _buildLiveUtilsDemo(bool isDark) {
    final results = {
      "isValidEmail('a@b.com')":
          ValidationUtils.isValidEmail('a@b.com').toString(),
      "isValidEmail('bad-email')":
          ValidationUtils.isValidEmail('bad-email').toString(),
      "validatePassword('123')":
          ValidationUtils.validatePassword('123') ?? '✓ null',
      "validatePassword('secure123')":
          ValidationUtils.validatePassword('secure123') ?? '✓ null',
      "isInRange(5, 1, 10)":
          ValidationUtils.isInRange(5, 1, 10).toString(),
      "formatCoverage(85.6)": FormattingUtils.formatCoverage(85.6),
      "formatDuration(90s)":
          FormattingUtils.formatDuration(const Duration(seconds: 90)),
      "formatFileSize(2048)": FormattingUtils.formatFileSize(2048),
    };

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Live Utility Function Output',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text('Real-time results from ValidationUtils & FormattingUtils',
          style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: _boxDecoration(isDark),
        child: Column(
          children: results.entries.map((e) {
            final isTrue = e.value == 'true';
            final isFalse = e.value == 'false';
            final color = isTrue
                ? Colors.green
                : isFalse
                    ? Colors.red
                    : Colors.blue;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(
                    flex: 6,
                    child: Text(e.key,
                        style: const TextStyle(
                            fontFamily: 'monospace', fontSize: 11))),
                const Text(' → ',
                    style:
                        TextStyle(color: Colors.grey, fontSize: 11)),
                Expanded(
                    flex: 4,
                    child: Text(e.value,
                        style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.bold))),
              ]),
            );
          }).toList(),
        ),
      ),
    ]);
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
    required Color accentColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: isActive ? 4 : 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isActive
                ? accentColor
                : isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.05)),
      ),
      child: ExpansionTile(
        leading: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
              color: isActive
                  ? accentColor.withOpacity(0.2)
                  : isDone
                      ? Colors.green.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle),
          child: Center(
            child: isActive
                ? RotationTransition(
                    turns: _pulseController,
                    child: Icon(Icons.sync, color: accentColor, size: 16))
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

  BoxDecoration _boxDecoration(bool isDark) => BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[100],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : Colors.black.withOpacity(0.06)),
      );

  Widget _dot(Color c) => Container(
      width: 11, height: 11,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

// ── Shared reusable widgets ──────────────────────────────────────────────────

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
        gradient:
            LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3))),
        child: Column(children: [
          Text('$value',
              style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: color, fontSize: 11)),
        ]),
      ),
    );
  }
}
