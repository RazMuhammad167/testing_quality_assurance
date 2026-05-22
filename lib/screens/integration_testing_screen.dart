import 'dart:async';
import 'package:flutter/material.dart';

class IntegrationTestingScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  const IntegrationTestingScreen({super.key, required this.onOpenDrawer});

  @override
  State<IntegrationTestingScreen> createState() => _IntegrationTestingScreenState();
}

class _IntegrationTestingScreenState extends State<IntegrationTestingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _phoneFlowController;

  bool _isTesting = false;
  String _phoneScreenState = "signup"; // signup -> login -> products -> cart -> success
  int _activeStepIndex = -1;
  double _testProgress = 0.0;
  final List<String> _consoleLogs = ["\$ integration_test_runner --device=emulator-5554"];

  final List<Map<String, dynamic>> _steps = [
    {
      "title": "Add integration_test package",
      "desc": "Include integration_test in pubspec.yaml dev_dependencies",
      "code": "dev_dependencies:\n  integration_test:\n    sdk: flutter"
    },
    {
      "title": "Create integration_test/ folder",
      "desc": "Create dedicated workspace for end-to-end integration tests",
      "code": "my_app/\n  lib/\n  integration_test/\n    app_test.dart"
    },
    {
      "title": "Write login flow test",
      "desc": "Create test to verify users can sign in with valid credentials",
      "code": "testWidgets('login validation test', (WidgetTester tester) async {\n  app.main();\n  await tester.pumpAndSettle();\n  // enter email & password, tap login\n});"
    },
    {
      "title": "Test signup process",
      "desc": "Ensure new account registration flow works seamlessly",
      "code": "await tester.tap(find.byKey(const Key('signup_link')));\nawait tester.enterText(find.byKey(const Key('name_field')), 'John Doe');\nawait tester.tap(find.byKey(const Key('register_btn')));"
    },
    {
      "title": "Implement cart flow test",
      "desc": "Write end-to-end test verification for cart persistence",
      "code": "expect(find.byType(CartScreen), findsOneWidget);"
    },
    {
      "title": "Test add product to cart",
      "desc": "Find product cards, trigger tap, assert cart badges increment",
      "code": "await tester.tap(find.byKey(const Key('add_to_cart_item_1')));\nawait tester.pumpAndSettle();\nexpect(find.text('1'), findsOneWidget); // badge count"
    },
    {
      "title": "Complete checkout flow",
      "desc": "Tap checkout, input billing info, submit order and verify success",
      "code": "await tester.tap(find.byKey(const Key('checkout_btn')));\nawait tester.pumpAndSettle();\nexpect(find.text('Order Confirmed!'), findsOneWidget);"
    },
    {
      "title": "Test screen navigation",
      "desc": "Verify transitions between signup, login, catalog and cart screens",
      "code": "await tester.tap(find.byTooltip('Back'));\nawait tester.pumpAndSettle();"
    },
    {
      "title": "Verify data persistence",
      "desc": "Ensure authentication and cart state persists across hot restarts",
      "code": "final prefs = await SharedPreferences.getInstance();\nexpect(prefs.getBool('is_authenticated'), true);"
    },
    {
      "title": "Run on emulator: flutter drive",
      "desc": "Launch tests on android emulator/simulator using driver target",
      "code": "\$ flutter drive \\\n  --driver=test_driver/integration_test.dart \\\n  --target=integration_test/app_test.dart"
    },
    {
      "title": "Test on physical device",
      "desc": "Execute test suite on real connected iOS/Android hardware",
      "code": "\$ flutter devices\n\$ flutter drive -d <device_id> --target=integration_test/app_test.dart"
    },
    {
      "title": "Create test report",
      "desc": "Export integration results to JUnit XML or JSON report format",
      "code": "integration_test_report.json:\n{\n  \"passed\": true,\n  \"duration_ms\": 24500,\n  \"tests\": [ ... ]\n}"
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _phoneFlowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _phoneFlowController.dispose();
    super.dispose();
  }

  void _addLog(String log) {
    if (!mounted) return;
    setState(() {
      _consoleLogs.add(log);
    });
  }

  void _runIntegrationTest() async {
    if (_isTesting) return;
    setState(() {
      _isTesting = true;
      _testProgress = 0.0;
      _consoleLogs.clear();
      _phoneScreenState = "signup";
    });

    _addLog("[E2E RUNNER] Launching driver target: integration_test/app_test.dart");
    await Future.delayed(const Duration(milliseconds: 800));

    // Step 1-4: Signup & Login
    _addLog("✓ [E2E] Bootstrapping Application Screen...");
    _addLog("→ [E2E] Navigating to Signup Page");
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() {
      _phoneScreenState = "login";
      _testProgress = 25.0;
      _activeStepIndex = 3;
    });
    _addLog("→ [E2E] Entering credentials and tapping 'Register'");
    await Future.delayed(const Duration(seconds: 1));

    // Step 5-8: Products Catalog & Adding to cart
    _addLog("✓ [E2E] User Authenticated successfully.");
    _addLog("→ [E2E] Navigating to Catalog Dashboard");
    if (!mounted) return;
    setState(() {
      _phoneScreenState = "products";
      _testProgress = 50.0;
      _activeStepIndex = 5;
    });
    await Future.delayed(const Duration(seconds: 1));
    _addLog("→ [E2E] Searching for product: 'Flutter Masterclass Course'");
    _addLog("→ [E2E] Clicking 'Add to Cart'");
    await Future.delayed(const Duration(seconds: 1));

    // Step 9: Cart Checkout
    _addLog("✓ [E2E] Shopping Cart count verified = 1");
    _addLog("→ [E2E] Proceeding to Checkout page");
    if (!mounted) return;
    setState(() {
      _phoneScreenState = "cart";
      _testProgress = 75.0;
      _activeStepIndex = 7;
    });
    await Future.delayed(const Duration(seconds: 1));
    _addLog("→ [E2E] Tapping 'Confirm Order'");
    await Future.delayed(const Duration(seconds: 1));

    // Step 10-12: Success & Report
    _addLog("✓ [E2E] Order verified! Navigating to Success Screen");
    if (!mounted) return;
    setState(() {
      _phoneScreenState = "success";
      _testProgress = 100.0;
      _activeStepIndex = 11;
    });
    _addLog("✓ [E2E] Integration Test Report generated successfully.");
    _addLog("✓ All tests passed (12/12 steps). Output stored in reports/all_passed.xml");

    setState(() {
      _isTesting = false;
      _activeStepIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Task 14.3: Integration Testing'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card with Gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade700, Colors.pink.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "WEEK 14 • 12 POINTS",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Icon(Icons.phone_android_outlined, color: Colors.white, size: 28),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "End-to-End Test Automation",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Simulate authentic user flows (signup, login, add to cart, and checkout) on emulators & real hardware.",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Packages list
            const Text(
              "Required Flutter Packages",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildPkgBadge("integration_test (SDK)", Colors.orange),
                const SizedBox(width: 8),
                _buildPkgBadge("flutter_driver", Colors.pink),
              ],
            ),
            const SizedBox(height: 24),

            // Emulator Mockup & Terminal Logs
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Phone Emulator Mockup
                Expanded(
                  flex: 4,
                  child: Container(
                    height: 320,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[850],
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: const Color(0xFF616161), width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[900] : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _buildPhoneFlowScreen(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Terminal Console logs
                Expanded(
                  flex: 6,
                  child: Container(
                    height: 320,
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white12),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Integration Drive Terminal",
                              style: TextStyle(
                                color: Colors.orangeAccent,
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_isTesting)
                              const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orangeAccent),
                              )
                          ],
                        ),
                        const Divider(color: Colors.white24),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _consoleLogs.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  _consoleLogs[index],
                                  style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _isTesting ? null : _runIntegrationTest,
                          icon: const Icon(Icons.play_circle_filled, size: 16),
                          label: Text(_isTesting ? "Executing..." : "Run Integration Test"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange[700],
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
            if (_testProgress > 0) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _testProgress / 100,
                color: Colors.orange,
                backgroundColor: isDark ? Colors.grey[850] : Colors.grey[300],
              ),
            ],
            const SizedBox(height: 24),

            // 12 points Checklist title
            const Text(
              "Implementation Checklist (12 Points)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              "Explore code snippets and configurations by tapping each task step.",
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),

            // Checklist
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _steps.length,
              itemBuilder: (context, index) {
                final isCompleted = _testProgress >= ((index + 1) / _steps.length) * 100;
                final isActive = _activeStepIndex == index;

                return _buildChecklistTile(
                  index: index,
                  title: _steps[index]['title'] as String,
                  desc: _steps[index]['desc'] as String,
                  code: _steps[index]['code'] as String,
                  isCompleted: isCompleted,
                  isActive: isActive,
                  isDark: isDark,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPkgBadge(String name, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPhoneFlowScreen() {
    switch (_phoneScreenState) {
      case "signup":
        return Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.app_registration, color: Colors.orange, size: 36),
              const SizedBox(height: 12),
              const Text("Sign Up", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _isTesting ? "testUser1" : "",
                readOnly: true,
                decoration: const InputDecoration(labelText: "Username", isDense: true, border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text("Register"),
              ),
            ],
          ),
        );
      case "login":
        return Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, color: Colors.orange, size: 36),
              const SizedBox(height: 12),
              const Text("Log In", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _isTesting ? "testUser1@neuro.app" : "",
                readOnly: true,
                decoration: const InputDecoration(labelText: "Email Address", isDense: true, border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text("Login"),
              ),
            ],
          ),
        );
      case "products":
        return Container(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Catalog", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Stack(
                    children: [
                      const Icon(Icons.shopping_cart_outlined, size: 20),
                      if (_isTesting)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            constraints: const BoxConstraints(minWidth: 10, minHeight: 10),
                            child: const Text("1", style: TextStyle(color: Colors.white, fontSize: 6), textAlign: TextAlign.center),
                          ),
                        )
                    ],
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  children: [
                    Card(
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.bookmark_outline, color: Colors.orange),
                        title: const Text("Flutter QA Course", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        subtitle: const Text("\$49.99", style: TextStyle(fontSize: 10)),
                        trailing: ElevatedButton(
                          onPressed: null,
                          style: ElevatedButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(40, 24)),
                          child: const Text("Add", style: TextStyle(fontSize: 9)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      case "cart":
        return Container(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Your Cart", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const Divider(),
              const ListTile(
                dense: true,
                title: Text("Flutter QA Course", style: TextStyle(fontSize: 11)),
                trailing: Text("\$49.99", style: TextStyle(fontSize: 11)),
              ),
              const Spacer(),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Total:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  Text("\$49.99", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 32)),
                child: const Text("Confirm Order", style: TextStyle(fontSize: 11)),
              )
            ],
          ),
        );
      case "success":
        return Container(
          color: Colors.green[50],
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                "Order Verified!",
                style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              const Text(
                "Data persistence checks: OK\nSession state checks: OK",
                style: TextStyle(color: Colors.black54, fontSize: 10),
                textAlign: TextAlign.center,
              )
            ],
          ),
        );
      default:
        return const Center(child: Text("Phone Screen"));
    }
  }

  Widget _buildChecklistTile({
    required int index,
    required String title,
    required String desc,
    required String code,
    required bool isCompleted,
    required bool isActive,
    required bool isDark,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isActive ? 4 : 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive
              ? Colors.orange
              : isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.black.withOpacity(0.05),
        ),
      ),
      child: ExpansionTile(
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive
                ? Colors.orange.withOpacity(0.2)
                : isCompleted
                    ? Colors.green.withOpacity(0.2)
                    : Colors.grey.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive
                ? RotationTransition(
                    turns: _pulseController,
                    child: const Icon(Icons.sync, color: Colors.orange, size: 16),
                  )
                : isCompleted
                    ? const Icon(Icons.check, color: Colors.green, size: 16)
                    : Text(
                        "${index + 1}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                          fontSize: 12,
                        ),
                      ),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted
                ? Colors.grey
                : isDark
                    ? Colors.white
                    : Colors.black87,
          ),
        ),
        subtitle: Text(
          "Step ${index + 1}",
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  desc,
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black26 : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                    ),
                  ),
                  child: SelectableText(
                    code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
