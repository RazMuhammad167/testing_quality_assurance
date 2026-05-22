import 'package:flutter/foundation.dart';

/// Represents the current phase of test execution
enum TestPhase {
  initializing,
  discovering,
  executing,
  analyzing,
  reporting,
  completed,
  failed;

  /// Returns a human-readable string representation
  String get displayName {
    switch (this) {
      case TestPhase.initializing:
        return 'Initializing';
      case TestPhase.discovering:
        return 'Discovering Tests';
      case TestPhase.executing:
        return 'Executing Tests';
      case TestPhase.analyzing:
        return 'Analyzing Results';
      case TestPhase.reporting:
        return 'Generating Reports';
      case TestPhase.completed:
        return 'Completed';
      case TestPhase.failed:
        return 'Failed';
    }
  }

  /// Returns true if the phase represents an active operation
  bool get isActive => this != TestPhase.completed && this != TestPhase.failed;

  /// Returns true if the phase represents a successful completion
  bool get isCompleted => this == TestPhase.completed;

  /// Returns true if the phase represents a failure
  bool get isFailed => this == TestPhase.failed;

  /// Returns the progress percentage for this phase (0.0 to 1.0)
  double get progressPercentage {
    switch (this) {
      case TestPhase.initializing:
        return 0.1;
      case TestPhase.discovering:
        return 0.2;
      case TestPhase.executing:
        return 0.6;
      case TestPhase.analyzing:
        return 0.8;
      case TestPhase.reporting:
        return 0.9;
      case TestPhase.completed:
        return 1.0;
      case TestPhase.failed:
        return 0.0;
    }
  }
}

/// Represents detailed statistics about test execution
@immutable
class TestStatistics {
  const TestStatistics({
    this.totalTests = 0,
    this.passedTests = 0,
    this.failedTests = 0,
    this.skippedTests = 0,
    this.executedTests = 0,
    this.totalAssertions = 0,
    this.passedAssertions = 0,
    this.failedAssertions = 0,
  });

  final int totalTests;
  final int passedTests;
  final int failedTests;
  final int skippedTests;
  final int executedTests;
  final int totalAssertions;
  final int passedAssertions;
  final int failedAssertions;

  /// Creates TestStatistics from JSON
  factory TestStatistics.fromJson(Map<String, dynamic> json) {
    return TestStatistics(
      totalTests: json['totalTests'] as int? ?? 0,
      passedTests: json['passedTests'] as int? ?? 0,
      failedTests: json['failedTests'] as int? ?? 0,
      skippedTests: json['skippedTests'] as int? ?? 0,
      executedTests: json['executedTests'] as int? ?? 0,
      totalAssertions: json['totalAssertions'] as int? ?? 0,
      passedAssertions: json['passedAssertions'] as int? ?? 0,
      failedAssertions: json['failedAssertions'] as int? ?? 0,
    );
  }

  /// Converts TestStatistics to JSON
  Map<String, dynamic> toJson() => {
    'totalTests': totalTests,
    'passedTests': passedTests,
    'failedTests': failedTests,
    'skippedTests': skippedTests,
    'executedTests': executedTests,
    'totalAssertions': totalAssertions,
    'passedAssertions': passedAssertions,
    'failedAssertions': failedAssertions,
  };

  /// Creates a copy with optional parameter overrides
  TestStatistics copyWith({
    int? totalTests,
    int? passedTests,
    int? failedTests,
    int? skippedTests,
    int? executedTests,
    int? totalAssertions,
    int? passedAssertions,
    int? failedAssertions,
  }) => TestStatistics(
    totalTests: totalTests ?? this.totalTests,
    passedTests: passedTests ?? this.passedTests,
    failedTests: failedTests ?? this.failedTests,
    skippedTests: skippedTests ?? this.skippedTests,
    executedTests: executedTests ?? this.executedTests,
    totalAssertions: totalAssertions ?? this.totalAssertions,
    passedAssertions: passedAssertions ?? this.passedAssertions,
    failedAssertions: failedAssertions ?? this.failedAssertions,
  );

  /// Returns the number of remaining tests
  int get remainingTests => totalTests - executedTests;

  /// Returns the test execution progress (0.0 to 1.0)
  double get executionProgress => totalTests > 0 ? executedTests / totalTests : 0.0;

  /// Returns the test success rate (0.0 to 1.0)
  double get successRate => executedTests > 0 ? passedTests / executedTests : 0.0;

  /// Returns the assertion success rate (0.0 to 1.0)
  double get assertionSuccessRate => totalAssertions > 0 ? passedAssertions / totalAssertions : 0.0;

  /// Returns true if all executed tests passed
  bool get allTestsPassed => executedTests > 0 && failedTests == 0;

  /// Returns true if any tests failed
  bool get hasFailures => failedTests > 0;

  /// Returns true if execution is complete
  bool get isComplete => executedTests >= totalTests;

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is TestStatistics &&
    runtimeType == other.runtimeType &&
    totalTests == other.totalTests &&
    passedTests == other.passedTests &&
    failedTests == other.failedTests &&
    skippedTests == other.skippedTests &&
    executedTests == other.executedTests &&
    totalAssertions == other.totalAssertions &&
    passedAssertions == other.passedAssertions &&
    failedAssertions == other.failedAssertions;

  @override
  int get hashCode => Object.hash(
    totalTests,
    passedTests,
    failedTests,
    skippedTests,
    executedTests,
    totalAssertions,
    passedAssertions,
    failedAssertions,
  );

  @override
  String toString() => 'TestStatistics('
    'total: $totalTests, '
    'executed: $executedTests, '
    'passed: $passedTests, '
    'failed: $failedTests, '
    'skipped: $skippedTests'
    ')';
}

/// Represents real-time test execution progress with comprehensive tracking
@immutable
class TestProgress {
  const TestProgress({
    required this.phase,
    required this.statistics,
    required this.startTime,
    this.endTime,
    this.currentTestName,
    this.message,
    this.errorMessage,
    this.estimatedTimeRemaining,
    this.coveragePercentage,
    this.performanceMetrics = const {},
    this.metadata = const {},
  });

  final TestPhase phase;
  final TestStatistics statistics;
  final DateTime startTime;
  final DateTime? endTime;
  final String? currentTestName;
  final String? message;
  final String? errorMessage;
  final Duration? estimatedTimeRemaining;
  final double? coveragePercentage;
  final Map<String, double> performanceMetrics;
  final Map<String, dynamic> metadata;

  /// Creates TestProgress from JSON
  factory TestProgress.fromJson(Map<String, dynamic> json) {
    if (json case {
      'phase': String phaseStr,
      'statistics': Map<String, dynamic> statisticsJson,
      'startTime': String startTimeStr,
    }) {
      // Parse phase enum
      final phase = TestPhase.values.firstWhere(
        (e) => e.name == phaseStr,
        orElse: () => throw FormatException('Invalid TestPhase: $phaseStr'),
      );

      // Parse timestamps
      final startTime = DateTime.tryParse(startTimeStr);
      if (startTime == null) {
        throw FormatException('Invalid startTime format: $startTimeStr');
      }

      final endTime = json['endTime'] != null 
        ? DateTime.tryParse(json['endTime'] as String)
        : null;

      // Parse statistics
      final statistics = TestStatistics.fromJson(statisticsJson);

      // Parse performance metrics
      final performanceMetricsJson = json['performanceMetrics'] as Map<String, dynamic>? ?? {};
      final performanceMetrics = performanceMetricsJson.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      );

      // Parse metadata
      final metadata = (json['metadata'] as Map<String, dynamic>?) ?? {};

      return TestProgress(
        phase: phase,
        statistics: statistics,
        startTime: startTime,
        endTime: endTime,
        currentTestName: json['currentTestName'] as String?,
        message: json['message'] as String?,
        errorMessage: json['errorMessage'] as String?,
        estimatedTimeRemaining: json['estimatedTimeRemaining'] != null
          ? Duration(milliseconds: json['estimatedTimeRemaining'] as int)
          : null,
        coveragePercentage: (json['coveragePercentage'] as num?)?.toDouble(),
        performanceMetrics: performanceMetrics,
        metadata: metadata,
      );
    }
    throw FormatException('Invalid TestProgress JSON: missing required fields');
  }

  /// Converts TestProgress to JSON
  Map<String, dynamic> toJson() => {
    'phase': phase.name,
    'statistics': statistics.toJson(),
    'startTime': startTime.toIso8601String(),
    if (endTime != null) 'endTime': endTime!.toIso8601String(),
    if (currentTestName != null) 'currentTestName': currentTestName,
    if (message != null) 'message': message,
    if (errorMessage != null) 'errorMessage': errorMessage,
    if (estimatedTimeRemaining != null) 
      'estimatedTimeRemaining': estimatedTimeRemaining!.inMilliseconds,
    if (coveragePercentage != null) 'coveragePercentage': coveragePercentage,
    'performanceMetrics': performanceMetrics,
    'metadata': metadata,
  };

  /// Creates a copy with optional parameter overrides
  TestProgress copyWith({
    TestPhase? phase,
    TestStatistics? statistics,
    DateTime? startTime,
    DateTime? endTime,
    String? currentTestName,
    String? message,
    String? errorMessage,
    Duration? estimatedTimeRemaining,
    double? coveragePercentage,
    Map<String, double>? performanceMetrics,
    Map<String, dynamic>? metadata,
  }) => TestProgress(
    phase: phase ?? this.phase,
    statistics: statistics ?? this.statistics,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    currentTestName: currentTestName ?? this.currentTestName,
    message: message ?? this.message,
    errorMessage: errorMessage ?? this.errorMessage,
    estimatedTimeRemaining: estimatedTimeRemaining ?? this.estimatedTimeRemaining,
    coveragePercentage: coveragePercentage ?? this.coveragePercentage,
    performanceMetrics: performanceMetrics ?? this.performanceMetrics,
    metadata: metadata ?? this.metadata,
  );

  /// Returns the elapsed time since test execution started
  Duration get elapsedTime => (endTime ?? DateTime.now()).difference(startTime);

  /// Returns the overall progress percentage (0.0 to 1.0)
  double get overallProgress {
    final phaseProgress = phase.progressPercentage;
    final executionProgress = statistics.executionProgress;
    
    // Combine phase progress with execution progress
    if (phase == TestPhase.executing) {
      return 0.2 + (executionProgress * 0.4); // 20% to 60%
    }
    return phaseProgress;
  }

  /// Returns true if the test execution is currently active
  bool get isActive => phase.isActive;

  /// Returns true if the test execution completed successfully
  bool get isCompleted => phase.isCompleted;

  /// Returns true if the test execution failed
  bool get isFailed => phase.isFailed;

  /// Returns true if there are any error messages
  bool get hasErrors => errorMessage != null;

  /// Returns the current status message
  String get statusMessage {
    if (errorMessage != null) return errorMessage!;
    if (message != null) return message!;
    if (currentTestName != null) return 'Running: $currentTestName';
    return phase.displayName;
  }

  /// Returns performance metric by key
  double? getPerformanceMetric(String key) => performanceMetrics[key];

  /// Returns metadata value by key with optional default
  T? getMetadata<T>(String key, [T? defaultValue]) {
    final value = metadata[key];
    return value is T ? value : defaultValue;
  }

  /// Creates a new TestProgress with updated statistics
  TestProgress withUpdatedStatistics({
    int? totalTests,
    int? passedTests,
    int? failedTests,
    int? skippedTests,
    int? executedTests,
  }) => copyWith(
    statistics: statistics.copyWith(
      totalTests: totalTests,
      passedTests: passedTests,
      failedTests: failedTests,
      skippedTests: skippedTests,
      executedTests: executedTests,
    ),
  );

  /// Creates a completed TestProgress
  TestProgress completed({String? finalMessage}) => copyWith(
    phase: TestPhase.completed,
    endTime: DateTime.now(),
    message: finalMessage ?? 'Test execution completed successfully',
    currentTestName: null,
  );

  /// Creates a failed TestProgress
  TestProgress failed(String error) => copyWith(
    phase: TestPhase.failed,
    endTime: DateTime.now(),
    errorMessage: error,
    currentTestName: null,
  );

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is TestProgress &&
    runtimeType == other.runtimeType &&
    phase == other.phase &&
    statistics == other.statistics &&
    startTime == other.startTime &&
    endTime == other.endTime &&
    currentTestName == other.currentTestName &&
    message == other.message &&
    errorMessage == other.errorMessage &&
    estimatedTimeRemaining == other.estimatedTimeRemaining &&
    coveragePercentage == other.coveragePercentage &&
    mapEquals(performanceMetrics, other.performanceMetrics) &&
    mapEquals(metadata, other.metadata);

  @override
  int get hashCode => Object.hash(
    phase,
    statistics,
    startTime,
    endTime,
    currentTestName,
    message,
    errorMessage,
    estimatedTimeRemaining,
    coveragePercentage,
    Object.hashAll(performanceMetrics.entries),
    Object.hashAll(metadata.entries),
  );

  @override
  String toString() => 'TestProgress('
    'phase: ${phase.displayName}, '
    'progress: ${(overallProgress * 100).toStringAsFixed(1)}%, '
    'statistics: $statistics'
    '${currentTestName != null ? ', current: $currentTestName' : ''}'
    '${hasErrors ? ', error: $errorMessage' : ''}'
    ')';
}