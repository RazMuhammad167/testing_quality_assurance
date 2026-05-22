import 'dart:async';
import 'package:flutter/material.dart';

class ErrorHandlingScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  const ErrorHandlingScreen({super.key, required this.onOpenDrawer});

  @override
  State<ErrorHandlingScreen> createState() => _ErrorHandlingScreenState();
}

class _ErrorHandlingScreenState extends State<ErrorHandlingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  
  bool _hasUIError = false;
  bool _isOfflineMode = false;
  int _retryAttempts = 0;
  Timer? _offlineTimer;
  String _offlineStatus = "";
  final List<String> _crashlyticsLogs = ["Crashlytics initialized. Monitoring for issues..."];

  int _activeStepIndex = -1;
  double _checklistProgress = 0.0;

  final List<Map<String, dynamic>> _steps = [
    {
      "title": "Add firebase_crashlytics",
      "desc": "Include firebase_core and firebase_crashlytics packages in dependencies",
      "code": "dependencies:\n  firebase_core: ^2.27.0\n  firebase_crashlytics: ^3.4.18"
    },
    {
      "title": "Initialize Crashlytics",
      "desc": "Configure Firebase services inside main() before runApp()",
      "code": "void main() async {\n  WidgetsFlutterBinding.ensureInitialized();\n  await Firebase.initializeApp();\n  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;\n  runApp(const MyApp());\n}"
    },
    {
      "title": "Wrap MaterialApp",
      "desc": "Implement a custom ErrorWidget.builder callback to catch layout faults",
      "code": "MaterialApp(\n  builder: (context, widget) {\n    ErrorWidget.builder = (errorDetails) => CustomErrorWidget(details: errorDetails);\n    return widget!;\n  },\n);"
    },
    {
      "title": "FlutterError.onError",
      "desc": "Redirect fatal UI rendering errors to standard report logging",
      "code": "FlutterError.onError = (details) {\n  FlutterError.presentError(details);\n  FirebaseCrashlytics.instance.recordFlutterError(details);\n};"
    },
    {
      "title": "Create ErrorLogger class",
      "desc": "Develop standard interface service for logging runtime logs and keys",
      "code": "class ErrorLogger {\n  static void log(String msg, {dynamic error, StackTrace? stack}) {\n    FirebaseCrashlytics.instance.log(msg);\n    if (error != null) {\n      FirebaseCrashlytics.instance.recordError(error, stack);\n    }\n  }\n}"
    },
    {
      "title": "Log errors to Crashlytics",
      "desc": "Inject recordError invocations inside global catch blocks",
      "code": "try {\n  // risky method\n} catch (e, stack) {\n  ErrorLogger.log('Critical failure', error: e, stack: stack);\n}"
    },
    {
      "title": "Create custom error widgets",
      "desc": "Build visual recovery containers instead of red screen of death",
      "code": "class CustomErrorWidget extends StatelessWidget {\n  final FlutterErrorDetails details;\n  // Build gorgeous retry layout...\n}"
    },
    {
      "title": "Add try-catch blocks",
      "desc": "Wrap async actions and REST requests with try-catch protections",
      "code": "Future<void> loadProfile() async {\n  try {\n    final data = await api.getProfile();\n  } catch (e) { \n    // handle gracefully\n  }\n}"
    },
    {
      "title": "User-friendly error messages",
      "desc": "Map raw stack traces to clean instructions for clients",
      "code": "String getHumanMessage(Object error) {\n  if (error is SocketException) return 'Offline: check internet';\n  return 'Something went wrong. Please try again.';\n}"
    },
    {
      "title": "Implement offline error handling",
      "desc": "Monitor network status and cache responses for offline usage",
      "code": "if (await Connectivity().checkConnectivity() == ConnectivityResult.none) {\n  throw SocketException('No Internet Connection');\n}"
    },
    {
      "title": "Add retry functionality",
      "desc": "Provide action buttons to retry failed operations automatically",
      "code": "ElevatedButton(\n  onPressed: () => retryOperation(),\n  child: Text('Retry Connection'),\n)"
    },
    {
      "title": "Test error scenarios",
      "desc": "Force crash simulations locally to confirm reporting pipes operate",
      "code": "FirebaseCrashlytics.instance.crash(); // Force a test crash"
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _offlineTimer?.cancel();
    super.dispose();
  }

  void _addCrashlyticsLog(String log) {
    setState(() {
      _crashlyticsLogs.add("[CRASHLYTICS] $log");
      if (_crashlyticsLogs.length > 20) _crashlyticsLogs.removeAt(0);
    });
  }

  void _triggerAsyncError() {
    _addCrashlyticsLog("Async Error Occurred: FormatException: Unexpected character at index 12");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Async error caught & sent to Firebase Crashlytics!"),
        backgroundColor: Colors.red[800],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _triggerUIError() {
    setState(() {
      _hasUIError = true;
    });
    _addCrashlyticsLog("Fatal Layout Error: RenderFlex overflowed by 142 pixels on the right");
  }

  void _triggerOfflineError() {
    setState(() {
      _isOfflineMode = true;
      _retryAttempts = 3;
      _offlineStatus = "Network Connection Failed. SocketException.";
    });
    _addCrashlyticsLog("Network Error: SocketException: Connection refused (OS Error 111)");
    _startOfflineRetryTimer();
  }

  void _startOfflineRetryTimer() {
    _offlineTimer?.cancel();
    _offlineTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_retryAttempts > 1) {
        setState(() {
          _retryAttempts--;
          _offlineStatus = "Offline. Retrying connection... ($_retryAttempts attempts remaining)";
        });
        _addCrashlyticsLog("Auto-Retrying request (Attempt ${4 - _retryAttempts}/3)...");
      } else {
        timer.cancel();
        setState(() {
          _isOfflineMode = false;
          _offlineStatus = "";
        });
        _addCrashlyticsLog("Network restored! Re-established connection.");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Internet connection re-established!"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _simulateRecovery() {
    setState(() {
      _hasUIError = false;
    });
    _addCrashlyticsLog("UI State recovered. Re-rendered elements successfully.");
  }

  void _runErrorChecklist() async {
    setState(() {
      _checklistProgress = 0.0;
      _activeStepIndex = 0;
    });

    for (int i = 0; i < _steps.length; i++) {
      setState(() {
        _activeStepIndex = i;
      });
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      setState(() {
        _checklistProgress = ((i + 1) / _steps.length) * 100;
      });
    }

    setState(() {
      _activeStepIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_hasUIError) {
      return _buildCustomErrorWidget(theme);
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: widget.onOpenDrawer,
        ),
        title: const Text('Task 14.4: Error & Logging'),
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
                  colors: [Colors.red.shade700, Colors.deepOrange.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.3),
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
                      const Icon(Icons.bug_report_outlined, color: Colors.white, size: 28),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Fault Tolerance & Crash Reporting",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Integrate Crashlytics tracking, implement customized error overlays, socket exception offline handlers & automatic retries.",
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
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _buildPkgBadge("firebase_crashlytics", Colors.red),
                _buildPkgBadge("firebase_core", Colors.deepOrange),
              ],
            ),
            const SizedBox(height: 24),

            // Interactive Error Sandbox
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Error triggers
                Expanded(
                  flex: 5,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[900] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Trigger Error Scenarios",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const Divider(height: 20),
                        ElevatedButton.icon(
                          onPressed: _triggerUIError,
                          icon: const Icon(Icons.palette_outlined, size: 16),
                          label: const Text("Render Error (UI)"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[600],
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: _triggerOfflineError,
                          icon: const Icon(Icons.wifi_off, size: 16),
                          label: const Text("Offline Error (Socket)"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber[800],
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: _triggerAsyncError,
                          icon: const Icon(Icons.bolt, size: 16),
                          label: const Text("Async Exception"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange[600],
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 36),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Crashlytics Logs Console
                Expanded(
                  flex: 5,
                  child: Container(
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red.withOpacity(0.2)),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text(
                              "Firebase Crashlytics Feed",
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(color: Colors.redAccent, height: 16),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _crashlyticsLogs.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  _crashlyticsLogs[index],
                                  style: const TextStyle(
                                    color: Colors.orangeAccent,
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_isOfflineMode) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _offlineStatus,
                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.amber),
                      onPressed: () {
                        setState(() {
                          _retryAttempts = 1;
                        });
                        _offlineTimer?.cancel();
                        _startOfflineRetryTimer();
                      },
                    )
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),

            // 12 points Checklist title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    "Implementation Checklist (12 Points)",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: _runErrorChecklist,
                  child: const Text("Simulate Checkoff"),
                )
              ],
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
                final isCompleted = _checklistProgress >= ((index + 1) / _steps.length) * 100;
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

  Widget _buildCustomErrorWidget(ThemeData theme) {
    return Scaffold(
      backgroundColor: Colors.red[900],
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.red, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.5),
                blurRadius: 20,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              const Text(
                "UI Render Crash Caught",
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Error details: A RenderFlex layout constraint was violated. This exception has been captured by the custom ErrorWidget.builder callback and forwarded to Firebase Crashlytics.",
                style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _simulateRecovery,
                icon: const Icon(Icons.healing),
                label: const Text("Recover & Re-render"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
              ? Colors.red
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
                ? Colors.red.withOpacity(0.2)
                : isCompleted
                    ? Colors.green.withOpacity(0.2)
                    : Colors.grey.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isActive
                ? RotationTransition(
                    turns: _pulseController,
                    child: const Icon(Icons.sync, color: Colors.red, size: 16),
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
