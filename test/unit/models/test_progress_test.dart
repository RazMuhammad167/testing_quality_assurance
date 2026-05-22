import 'package:flutter_test/flutter_test.dart';
import 'package:testing_quality_assurance/models/test_progress.dart';

void main() {
  group('TestPhase', () {
    test('should have correct display names', () {
      expect(TestPhase.initializing.displayName, equals('Initializing'));
      expect(TestPhase.discovering.displayName, equals('Discovering Tests'));
      expect(TestPhase.executing.displayName, equals('Executing Tests'));
      expect(TestPhase.analyzing.displayName, equals('Analyzing Results'));
      expect(TestPhase.reporting.displayName, equals('Generating Reports'));
      expect(TestPhase.completed.displayName, equals('Completed'));
      expect(TestPhase.failed.displayName, equals('Failed'));
    });

    test('should correctly identify active phases', () {
      expect(TestPhase.initializing.isActive, isTrue);
      expect(TestPhase.discovering.isActive, isTrue);
      expect(TestPhase.executing.isActive, isTrue);
      expect(TestPhase.analyzing.isActive, isTrue);
      expect(TestPhase.reporting.isActive, isTrue);
      expect(TestPhase.completed.isActive, isFalse);
      expect(TestPhase.failed.isActive, isFalse);
    });

    test('should correctly identify completion status', () {
      expect(TestPhase.initializing.isCompleted, isFalse);
      expect(TestPhase.discovering.isCompleted, isFalse);
      expect(TestPhase.executing.isCompleted, isFalse);
      expect(TestPhase.analyzing.isCompleted, isFalse);
      expect(TestPhase.reporting.isCompleted, isFalse);
      expect(TestPhase.completed.isCompleted, isTrue);
      expect(TestPhase.failed.isCompleted, isFalse);
    });

    test('should correctly identify failure status', () {
      expect(TestPhase.initializing.isFailed, isFalse);
      expect(TestPhase.discovering.isFailed, isFalse);
      expect(TestPhase.executing.isFailed, isFalse);
      expect(TestPhase.analyzing.isFailed, isFalse);
      expect(TestPhase.reporting.isFailed, isFalse);
      expect(TestPhase.completed.isFailed, isFalse);
      expect(TestPhase.failed.isFailed, isTrue);
    });

    test('should have correct progress percentages', () {
      expect(TestPhase.initializing.progressPercentage, equals(0.1));
      expect(TestPhase.discovering.progressPercentage, equals(0.2));
      expect(TestPhase.executing.progressPercentage, equals(0.6));
      expect(TestPhase.analyzing.progressPercentage, equals(0.8));
      expect(TestPhase.reporting.progressPercentage, equals(0.9));
      expect(TestPhase.completed.progressPercentage, equals(1.0));
      expect(TestPhase.failed.progressPercentage, equals(0.0));
    });
  });

  group('TestStatistics', () {
    test('should create TestStatistics with default values', () {
      const stats = TestStatistics();

      expect(stats.totalTests, equals(0));
      expect(stats.passedTests, equals(0));
      expect(stats.failedTests, equals(0));
      expect(stats.skippedTests, equals(0));
      expect(stats.executedTests, equals(0));
      expect(stats.totalAssertions, equals(0));
      expect(stats.passedAssertions, equals(0));
      expect(stats.failedAssertions, equals(0));
    });

    test('should create TestStatistics with all parameters', () {
      const stats = TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
        skippedTests: 5,
        executedTests: 95,
        totalAssertions: 500,
        passedAssertions: 450,
        failedAssertions: 50,
      );

      expect(stats.totalTests, equals(100));
      expect(stats.passedTests, equals(80));
      expect(stats.failedTests, equals(15));
      expect(stats.skippedTests, equals(5));
      expect(stats.executedTests, equals(95));
      expect(stats.totalAssertions, equals(500));
      expect(stats.passedAssertions, equals(450));
      expect(stats.failedAssertions, equals(50));
    });

    test('should serialize to JSON correctly', () {
      const stats = TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
        skippedTests: 5,
        executedTests: 95,
        totalAssertions: 500,
        passedAssertions: 450,
        failedAssertions: 50,
      );

      final json = stats.toJson();

      expect(json['totalTests'], equals(100));
      expect(json['passedTests'], equals(80));
      expect(json['failedTests'], equals(15));
      expect(json['skippedTests'], equals(5));
      expect(json['executedTests'], equals(95));
      expect(json['totalAssertions'], equals(500));
      expect(json['passedAssertions'], equals(450));
      expect(json['failedAssertions'], equals(50));
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'totalTests': 100,
        'passedTests': 80,
        'failedTests': 15,
        'skippedTests': 5,
        'executedTests': 95,
        'totalAssertions': 500,
        'passedAssertions': 450,
        'failedAssertions': 50,
      };

      final stats = TestStatistics.fromJson(json);

      expect(stats.totalTests, equals(100));
      expect(stats.passedTests, equals(80));
      expect(stats.failedTests, equals(15));
      expect(stats.skippedTests, equals(5));
      expect(stats.executedTests, equals(95));
      expect(stats.totalAssertions, equals(500));
      expect(stats.passedAssertions, equals(450));
      expect(stats.failedAssertions, equals(50));
    });

    test('should handle missing JSON fields with defaults', () {
      final json = {
        'totalTests': 50,
        'passedTests': 40,
      };

      final stats = TestStatistics.fromJson(json);

      expect(stats.totalTests, equals(50));
      expect(stats.passedTests, equals(40));
      expect(stats.failedTests, equals(0));
      expect(stats.skippedTests, equals(0));
      expect(stats.executedTests, equals(0));
      expect(stats.totalAssertions, equals(0));
      expect(stats.passedAssertions, equals(0));
      expect(stats.failedAssertions, equals(0));
    });

    test('should support copyWith method', () {
      const original = TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
        skippedTests: 5,
      );

      final copy = original.copyWith(
        passedTests: 85,
        failedTests: 10,
        executedTests: 95,
      );

      expect(copy.totalTests, equals(100)); // Unchanged
      expect(copy.passedTests, equals(85)); // Changed
      expect(copy.failedTests, equals(10)); // Changed
      expect(copy.skippedTests, equals(5)); // Unchanged
      expect(copy.executedTests, equals(95)); // Changed
    });

    test('should calculate derived statistics correctly', () {
      const stats = TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
        skippedTests: 5,
        executedTests: 95,
        totalAssertions: 500,
        passedAssertions: 400,
        failedAssertions: 100,
      );

      expect(stats.remainingTests, equals(5));
      expect(stats.executionProgress, equals(0.95));
      expect(stats.successRate, closeTo(0.842, 0.001)); // 80/95
      expect(stats.assertionSuccessRate, equals(0.8)); // 400/500
      expect(stats.allTestsPassed, isFalse); // Has failed tests
      expect(stats.hasFailures, isTrue);
      expect(stats.isComplete, isFalse); // 95 < 100
    });

    test('should handle edge cases in calculations', () {
      const emptyStats = TestStatistics();
      expect(emptyStats.executionProgress, equals(0.0));
      expect(emptyStats.successRate, equals(0.0));
      expect(emptyStats.assertionSuccessRate, equals(0.0));
      expect(emptyStats.allTestsPassed, isFalse);
      expect(emptyStats.hasFailures, isFalse);
      expect(emptyStats.isComplete, isTrue); // 0 >= 0

      const allPassedStats = TestStatistics(
        totalTests: 50,
        passedTests: 50,
        failedTests: 0,
        executedTests: 50,
      );
      expect(allPassedStats.allTestsPassed, isTrue);
      expect(allPassedStats.hasFailures, isFalse);
      expect(allPassedStats.isComplete, isTrue);
    });

    test('should implement equality correctly', () {
      const stats1 = TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
      );

      const stats2 = TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
      );

      const stats3 = TestStatistics(
        totalTests: 100,
        passedTests: 85,
        failedTests: 15,
      );

      expect(stats1, equals(stats2));
      expect(stats1.hashCode, equals(stats2.hashCode));
      expect(stats1, isNot(equals(stats3)));
    });

    test('should have meaningful toString', () {
      const stats = TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
        skippedTests: 5,
        executedTests: 95,
      );

      final string = stats.toString();
      expect(string, contains('TestStatistics'));
      expect(string, contains('total: 100'));
      expect(string, contains('executed: 95'));
      expect(string, contains('passed: 80'));
      expect(string, contains('failed: 15'));
      expect(string, contains('skipped: 5'));
    });
  });

  group('TestProgress', () {
    late DateTime testStartTime;
    late TestStatistics testStatistics;

    setUp(() {
      testStartTime = DateTime.now();
      testStatistics = const TestStatistics(
        totalTests: 100,
        passedTests: 80,
        failedTests: 15,
        skippedTests: 5,
        executedTests: 95,
      );
    });

    test('should create TestProgress with required parameters', () {
      final progress = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
      );

      expect(progress.phase, equals(TestPhase.executing));
      expect(progress.statistics, equals(testStatistics));
      expect(progress.startTime, equals(testStartTime));
      expect(progress.endTime, isNull);
      expect(progress.currentTestName, isNull);
      expect(progress.message, isNull);
      expect(progress.errorMessage, isNull);
      expect(progress.estimatedTimeRemaining, isNull);
      expect(progress.coveragePercentage, isNull);
      expect(progress.performanceMetrics, isEmpty);
      expect(progress.metadata, isEmpty);
    });

    test('should create TestProgress with all parameters', () {
      final endTime = testStartTime.add(const Duration(minutes: 5));
      final performanceMetrics = {'cpu': 45.5, 'memory': 128.0};
      final metadata = {'environment': 'test'};

      final progress = TestProgress(
        phase: TestPhase.completed,
        statistics: testStatistics,
        startTime: testStartTime,
        endTime: endTime,
        currentTestName: 'test_example',
        message: 'All tests completed',
        errorMessage: null,
        estimatedTimeRemaining: const Duration(seconds: 30),
        coveragePercentage: 85.5,
        performanceMetrics: performanceMetrics,
        metadata: metadata,
      );

      expect(progress.phase, equals(TestPhase.completed));
      expect(progress.statistics, equals(testStatistics));
      expect(progress.startTime, equals(testStartTime));
      expect(progress.endTime, equals(endTime));
      expect(progress.currentTestName, equals('test_example'));
      expect(progress.message, equals('All tests completed'));
      expect(progress.errorMessage, isNull);
      expect(progress.estimatedTimeRemaining, equals(const Duration(seconds: 30)));
      expect(progress.coveragePercentage, equals(85.5));
      expect(progress.performanceMetrics, equals(performanceMetrics));
      expect(progress.metadata, equals(metadata));
    });

    test('should serialize to JSON correctly', () {
      final progress = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'test_example',
        message: 'Running tests',
        estimatedTimeRemaining: const Duration(seconds: 30),
        coveragePercentage: 75.0,
        performanceMetrics: const {'cpu': 45.5},
        metadata: const {'environment': 'test'},
      );

      final json = progress.toJson();

      expect(json['phase'], equals('executing'));
      expect(json['statistics'], isA<Map<String, dynamic>>());
      expect(json['startTime'], equals(testStartTime.toIso8601String()));
      expect(json['currentTestName'], equals('test_example'));
      expect(json['message'], equals('Running tests'));
      expect(json['estimatedTimeRemaining'], equals(30000));
      expect(json['coveragePercentage'], equals(75.0));
      expect(json['performanceMetrics'], equals({'cpu': 45.5}));
      expect(json['metadata'], equals({'environment': 'test'}));
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'phase': 'executing',
        'statistics': {
          'totalTests': 100,
          'passedTests': 80,
          'failedTests': 15,
          'skippedTests': 5,
          'executedTests': 95,
        },
        'startTime': testStartTime.toIso8601String(),
        'endTime': testStartTime.add(const Duration(minutes: 5)).toIso8601String(),
        'currentTestName': 'test_example',
        'message': 'Running tests',
        'errorMessage': 'Test failed',
        'estimatedTimeRemaining': 30000,
        'coveragePercentage': 75.0,
        'performanceMetrics': {'cpu': 45.5, 'memory': 128.0},
        'metadata': {'environment': 'test'},
      };

      final progress = TestProgress.fromJson(json);

      expect(progress.phase, equals(TestPhase.executing));
      expect(progress.statistics.totalTests, equals(100));
      expect(progress.startTime, equals(testStartTime));
      expect(progress.endTime, equals(testStartTime.add(const Duration(minutes: 5))));
      expect(progress.currentTestName, equals('test_example'));
      expect(progress.message, equals('Running tests'));
      expect(progress.errorMessage, equals('Test failed'));
      expect(progress.estimatedTimeRemaining, equals(const Duration(seconds: 30)));
      expect(progress.coveragePercentage, equals(75.0));
      expect(progress.performanceMetrics, equals({'cpu': 45.5, 'memory': 128.0}));
      expect(progress.metadata, equals({'environment': 'test'}));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => TestProgress.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => TestProgress.fromJson({
          'phase': 'invalid_phase',
          'statistics': {},
          'startTime': testStartTime.toIso8601String(),
        }),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => TestProgress.fromJson({
          'phase': 'executing',
          'statistics': {},
          'startTime': 'invalid_timestamp',
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      final original = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'original_test',
      );

      final copy = original.copyWith(
        phase: TestPhase.completed,
        currentTestName: 'updated_test',
        message: 'Tests completed',
        endTime: testStartTime.add(const Duration(minutes: 5)),
      );

      expect(copy.phase, equals(TestPhase.completed));
      expect(copy.currentTestName, equals('updated_test'));
      expect(copy.message, equals('Tests completed'));
      expect(copy.endTime, equals(testStartTime.add(const Duration(minutes: 5))));
      expect(copy.statistics, equals(testStatistics)); // Unchanged
      expect(copy.startTime, equals(testStartTime)); // Unchanged
    });

    test('should calculate elapsed time correctly', () {
      final progress = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
      );

      final progressWithEndTime = TestProgress(
        phase: TestPhase.completed,
        statistics: testStatistics,
        startTime: testStartTime,
        endTime: testStartTime.add(const Duration(minutes: 5)),
      );

      // For ongoing progress, elapsed time should be close to current time
      expect(progress.elapsedTime.inSeconds, greaterThanOrEqualTo(0));
      expect(progress.elapsedTime.inMinutes, lessThan(1));

      // For completed progress, elapsed time should be exact
      expect(progressWithEndTime.elapsedTime, equals(const Duration(minutes: 5)));
    });

    test('should calculate overall progress correctly', () {
      final initializingProgress = TestProgress(
        phase: TestPhase.initializing,
        statistics: const TestStatistics(),
        startTime: testStartTime,
      );

      final executingProgress = TestProgress(
        phase: TestPhase.executing,
        statistics: const TestStatistics(
          totalTests: 100,
          executedTests: 50,
        ),
        startTime: testStartTime,
      );

      final completedProgress = TestProgress(
        phase: TestPhase.completed,
        statistics: testStatistics,
        startTime: testStartTime,
      );

      expect(initializingProgress.overallProgress, equals(0.1));
      expect(executingProgress.overallProgress, equals(0.4)); // 0.2 + (0.5 * 0.4)
      expect(completedProgress.overallProgress, equals(1.0));
    });

    test('should identify status correctly', () {
      final activeProgress = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
      );

      final completedProgress = TestProgress(
        phase: TestPhase.completed,
        statistics: testStatistics,
        startTime: testStartTime,
      );

      final failedProgress = TestProgress(
        phase: TestPhase.failed,
        statistics: testStatistics,
        startTime: testStartTime,
        errorMessage: 'Test execution failed',
      );

      expect(activeProgress.isActive, isTrue);
      expect(activeProgress.isCompleted, isFalse);
      expect(activeProgress.isFailed, isFalse);
      expect(activeProgress.hasErrors, isFalse);

      expect(completedProgress.isActive, isFalse);
      expect(completedProgress.isCompleted, isTrue);
      expect(completedProgress.isFailed, isFalse);
      expect(completedProgress.hasErrors, isFalse);

      expect(failedProgress.isActive, isFalse);
      expect(failedProgress.isCompleted, isFalse);
      expect(failedProgress.isFailed, isTrue);
      expect(failedProgress.hasErrors, isTrue);
    });

    test('should provide appropriate status messages', () {
      final progressWithError = TestProgress(
        phase: TestPhase.failed,
        statistics: testStatistics,
        startTime: testStartTime,
        errorMessage: 'Test execution failed',
      );

      final progressWithMessage = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        message: 'Running unit tests',
      );

      final progressWithCurrentTest = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'test_example',
      );

      final progressWithPhaseOnly = TestProgress(
        phase: TestPhase.analyzing,
        statistics: testStatistics,
        startTime: testStartTime,
      );

      expect(progressWithError.statusMessage, equals('Test execution failed'));
      expect(progressWithMessage.statusMessage, equals('Running unit tests'));
      expect(progressWithCurrentTest.statusMessage, equals('Running: test_example'));
      expect(progressWithPhaseOnly.statusMessage, equals('Analyzing Results'));
    });

    test('should access performance metrics and metadata', () {
      final progress = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        performanceMetrics: const {'cpu': 45.5, 'memory': 128.0},
        metadata: const {'environment': 'test', 'version': '1.0.0'},
      );

      expect(progress.getPerformanceMetric('cpu'), equals(45.5));
      expect(progress.getPerformanceMetric('memory'), equals(128.0));
      expect(progress.getPerformanceMetric('nonexistent'), isNull);

      expect(progress.getMetadata<String>('environment'), equals('test'));
      expect(progress.getMetadata<String>('version'), equals('1.0.0'));
      expect(progress.getMetadata<String>('nonexistent'), isNull);
      expect(progress.getMetadata<String>('nonexistent', 'default'), equals('default'));
      expect(progress.getMetadata<int>('environment'), isNull); // Wrong type
    });

    test('should update statistics correctly', () {
      final original = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
      );

      final updated = original.withUpdatedStatistics(
        passedTests: 85,
        failedTests: 10,
        executedTests: 95,
      );

      expect(updated.statistics.passedTests, equals(85));
      expect(updated.statistics.failedTests, equals(10));
      expect(updated.statistics.executedTests, equals(95));
      expect(updated.statistics.totalTests, equals(100)); // Unchanged
    });

    test('should create completed and failed states', () {
      final original = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'running_test',
      );

      final completed = original.completed(finalMessage: 'All tests passed');
      final failed = original.failed('Test execution error');

      expect(completed.phase, equals(TestPhase.completed));
      expect(completed.message, equals('All tests passed'));
      expect(completed.currentTestName, isNull);
      expect(completed.endTime, isNotNull);

      expect(failed.phase, equals(TestPhase.failed));
      expect(failed.errorMessage, equals('Test execution error'));
      expect(failed.currentTestName, isNull);
      expect(failed.endTime, isNotNull);
    });

    test('should implement equality correctly', () {
      final progress1 = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'test_example',
      );

      final progress2 = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'test_example',
      );

      final progress3 = TestProgress(
        phase: TestPhase.completed,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'test_example',
      );

      expect(progress1, equals(progress2));
      expect(progress1.hashCode, equals(progress2.hashCode));
      expect(progress1, isNot(equals(progress3)));
    });

    test('should have meaningful toString', () {
      final progress = TestProgress(
        phase: TestPhase.executing,
        statistics: testStatistics,
        startTime: testStartTime,
        currentTestName: 'test_example',
        errorMessage: 'Test failed',
      );

      final string = progress.toString();
      expect(string, contains('TestProgress'));
      expect(string, contains('phase: Executing Tests'));
      expect(string, contains('progress: '));
      expect(string, contains('statistics: '));
      expect(string, contains('current: test_example'));
      expect(string, contains('error: Test failed'));
    });
  });
}