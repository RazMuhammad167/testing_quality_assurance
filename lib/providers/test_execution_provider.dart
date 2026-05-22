import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/test_execution_service.dart';

/// Provider for managing real-time test execution, progress tracking, and result management
class TestExecutionProvider extends ChangeNotifier {
  TestExecutionProvider({
    TestExecutionService? testExecutionService,
  }) : _testExecutionService = testExecutionService ?? TestExecutionService(),
       _testResults = {},
       _currentProgress = null,
       _isExecuting = false,
       _executionHistory = [];

  final TestExecutionService _testExecutionService;
  final Map<String, TestResult> _testResults;
  TestProgress? _currentProgress;
  bool _isExecuting;
  final List<TestResult> _executionHistory;
  StreamSubscription<TestProgress>? _progressSubscription;

  // Getters
  Map<String, TestResult> get testResults => Map.unmodifiable(_testResults);
  TestProgress? get currentProgress => _currentProgress;
  bool get isExecuting => _isExecuting;
  List<TestResult> get executionHistory => List.unmodifiable(_executionHistory);
  bool get hasResults => _testResults.isNotEmpty;
  bool get hasFailures => _testResults.values.any((result) => result.status == TestStatus.failed);
  int get totalTests => _testResults.length;
  int get passedTests => _testResults.values.where((r) => r.status == TestStatus.passed).length;
  int get failedTests => _testResults.values.where((r) => r.status == TestStatus.failed).length;
  int get skippedTests => _testResults.values.where((r) => r.status == TestStatus.skipped).length;
  double get successRate => totalTests > 0 ? passedTests / totalTests : 0.0;

  /// Executes unit tests with real-time progress tracking
  Future<void> executeUnitTests() async {
    if (_isExecuting) return;

    _isExecuting = true;
    _currentProgress = TestProgress(
      phase: TestPhase.initializing,
      statistics: const TestStatistics(),
      startTime: DateTime.now(),
      message: 'Initializing unit test execution...',
    );
    notifyListeners();

    try {
      // Subscribe to progress updates
      _progressSubscription = _testExecutionService.getTestProgress().listen(
        (progress) {
          _currentProgress = progress;
          notifyListeners();
        },
        onError: (Object error) {
          _currentProgress = _currentProgress?.failed('Test execution failed: $error');
          notifyListeners();
        },
      );

      // Execute tests
      final result = await _testExecutionService.runUnitTests();
      _addTestResult('unit_tests', result);

      _currentProgress = _currentProgress?.completed(finalMessage: 'Unit tests completed successfully');
    } catch (error) {
      _currentProgress = _currentProgress?.failed('Unit test execution failed: $error');
    } finally {
      _isExecuting = false;
      await _progressSubscription?.cancel();
      _progressSubscription = null;
      notifyListeners();
    }
  }

  /// Executes provider tests with mock validation
  Future<void> executeProviderTests() async {
    if (_isExecuting) return;

    _isExecuting = true;
    _currentProgress = TestProgress(
      phase: TestPhase.initializing,
      statistics: const TestStatistics(),
      startTime: DateTime.now(),
      message: 'Initializing provider test execution...',
    );
    notifyListeners();

    try {
      _progressSubscription = _testExecutionService.getTestProgress().listen(
        (progress) {
          _currentProgress = progress;
          notifyListeners();
        },
        onError: (Object error) {
          _currentProgress = _currentProgress?.failed('Provider test execution failed: $error');
          notifyListeners();
        },
      );

      final result = await _testExecutionService.runProviderTests();
      _addTestResult('provider_tests', result);

      _currentProgress = _currentProgress?.completed(finalMessage: 'Provider tests completed successfully');
    } catch (error) {
      _currentProgress = _currentProgress?.failed('Provider test execution failed: $error');
    } finally {
      _isExecuting = false;
      await _progressSubscription?.cancel();
      _progressSubscription = null;
      notifyListeners();
    }
  }

  /// Executes utility function tests
  Future<void> executeUtilityTests() async {
    if (_isExecuting) return;

    _isExecuting = true;
    _currentProgress = TestProgress(
      phase: TestPhase.initializing,
      statistics: const TestStatistics(),
      startTime: DateTime.now(),
      message: 'Initializing utility test execution...',
    );
    notifyListeners();

    try {
      _progressSubscription = _testExecutionService.getTestProgress().listen(
        (progress) {
          _currentProgress = progress;
          notifyListeners();
        },
        onError: (Object error) {
          _currentProgress = _currentProgress?.failed('Utility test execution failed: $error');
          notifyListeners();
        },
      );

      final result = await _testExecutionService.runUtilityTests();
      _addTestResult('utility_tests', result);

      _currentProgress = _currentProgress?.completed(finalMessage: 'Utility tests completed successfully');
    } catch (error) {
      _currentProgress = _currentProgress?.failed('Utility test execution failed: $error');
    } finally {
      _isExecuting = false;
      await _progressSubscription?.cancel();
      _progressSubscription = null;
      notifyListeners();
    }
  }

  /// Executes all tests sequentially
  Future<void> executeAllTests() async {
    if (_isExecuting) return;

    await executeUnitTests();
    if (!hasFailures) {
      await executeProviderTests();
    }
    if (!hasFailures) {
      await executeUtilityTests();
    }
  }

  /// Cancels the current test execution
  Future<void> cancelExecution() async {
    if (!_isExecuting) return;

    await _progressSubscription?.cancel();
    _progressSubscription = null;
    
    _currentProgress = _currentProgress?.failed('Test execution cancelled by user');
    _isExecuting = false;
    notifyListeners();
  }

  /// Gets a specific test result by name
  TestResult? getTestResult(String testName) {
    return _testResults[testName];
  }

  /// Gets test results by status
  List<TestResult> getTestResultsByStatus(TestStatus status) {
    return _testResults.values.where((result) => result.status == status).toList();
  }

  /// Gets the latest test results (last 10)
  List<TestResult> getLatestResults([int limit = 10]) {
    final sortedResults = _executionHistory.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sortedResults.take(limit).toList();
  }

  /// Clears all test results
  void clearResults() {
    _testResults.clear();
    _executionHistory.clear();
    _currentProgress = null;
    notifyListeners();
  }

  /// Clears a specific test result
  void clearTestResult(String testName) {
    _testResults.remove(testName);
    _executionHistory.removeWhere((result) => result.testName == testName);
    notifyListeners();
  }

  /// Gets execution statistics
  Map<String, dynamic> getExecutionStatistics() {
    return {
      'totalTests': totalTests,
      'passedTests': passedTests,
      'failedTests': failedTests,
      'skippedTests': skippedTests,
      'successRate': successRate,
      'hasFailures': hasFailures,
      'isExecuting': isExecuting,
      'executionHistoryCount': _executionHistory.length,
    };
  }

  /// Gets performance metrics from the current progress
  Map<String, double> getPerformanceMetrics() {
    return _currentProgress?.performanceMetrics ?? {};
  }

  /// Gets the estimated time remaining for current execution
  Duration? getEstimatedTimeRemaining() {
    return _currentProgress?.estimatedTimeRemaining;
  }

  /// Checks if a specific test type is currently running
  bool isTestTypeRunning(String testType) {
    return _isExecuting && _currentProgress?.currentTestName?.contains(testType) == true;
  }

  /// Gets the current execution phase
  TestPhase? getCurrentPhase() {
    return _currentProgress?.phase;
  }

  /// Adds a test result to the collection
  void _addTestResult(String testName, TestResult result) {
    _testResults[testName] = result;
    _executionHistory.add(result);
    
    // Keep history manageable (last 100 results)
    if (_executionHistory.length > 100) {
      _executionHistory.removeAt(0);
    }
  }

  /// Validates the current execution state
  bool validateExecutionState() {
    if (_isExecuting && _currentProgress == null) return false;
    if (!_isExecuting && _progressSubscription != null) return false;
    return true;
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }

  @override
  String toString() => 'TestExecutionProvider('
    'isExecuting: $_isExecuting, '
    'totalTests: $totalTests, '
    'passedTests: $passedTests, '
    'failedTests: $failedTests, '
    'currentPhase: ${_currentProgress?.phase.displayName ?? 'None'}'
    ')';
}