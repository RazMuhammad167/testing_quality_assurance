import 'package:flutter/foundation.dart';

/// Represents the status of a test execution
enum TestStatus {
  pending,
  running,
  passed,
  failed,
  skipped;

  /// Returns a human-readable string representation
  String get displayName {
    switch (this) {
      case TestStatus.pending:
        return 'Pending';
      case TestStatus.running:
        return 'Running';
      case TestStatus.passed:
        return 'Passed';
      case TestStatus.failed:
        return 'Failed';
      case TestStatus.skipped:
        return 'Skipped';
    }
  }

  /// Returns true if the test has completed (passed, failed, or skipped)
  bool get isCompleted => this != TestStatus.pending && this != TestStatus.running;

  /// Returns true if the test was successful
  bool get isSuccessful => this == TestStatus.passed;
}

/// Represents a single test assertion within a test
@immutable
class TestAssertion {
  const TestAssertion({
    required this.description,
    required this.passed,
    this.expected,
    this.actual,
    this.errorMessage,
  });

  final String description;
  final bool passed;
  final dynamic expected;
  final dynamic actual;
  final String? errorMessage;

  /// Creates a TestAssertion from JSON
  factory TestAssertion.fromJson(Map<String, dynamic> json) {
    if (json case {
      'description': String description,
      'passed': bool passed,
    }) {
      return TestAssertion(
        description: description,
        passed: passed,
        expected: json['expected'],
        actual: json['actual'],
        errorMessage: json['errorMessage'] as String?,
      );
    }
    throw FormatException('Invalid TestAssertion JSON: missing required fields');
  }

  /// Converts the TestAssertion to JSON
  Map<String, dynamic> toJson() => {
    'description': description,
    'passed': passed,
    if (expected != null) 'expected': expected,
    if (actual != null) 'actual': actual,
    if (errorMessage != null) 'errorMessage': errorMessage,
  };

  /// Creates a copy with optional parameter overrides
  TestAssertion copyWith({
    String? description,
    bool? passed,
    dynamic expected,
    dynamic actual,
    String? errorMessage,
  }) => TestAssertion(
    description: description ?? this.description,
    passed: passed ?? this.passed,
    expected: expected ?? this.expected,
    actual: actual ?? this.actual,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is TestAssertion &&
    runtimeType == other.runtimeType &&
    description == other.description &&
    passed == other.passed &&
    expected == other.expected &&
    actual == other.actual &&
    errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(
    description,
    passed,
    expected,
    actual,
    errorMessage,
  );

  @override
  String toString() => 'TestAssertion('
    'description: $description, '
    'passed: $passed'
    '${expected != null ? ', expected: $expected' : ''}'
    '${actual != null ? ', actual: $actual' : ''}'
    '${errorMessage != null ? ', error: $errorMessage' : ''}'
    ')';
}

/// Represents the result of a test execution with comprehensive details
@immutable
class TestResult {
  const TestResult({
    required this.testName,
    required this.status,
    required this.executionTime,
    this.errorMessage,
    this.stackTrace,
    required this.assertions,
    required this.timestamp,
    this.tags = const [],
    this.metadata = const {},
  });

  final String testName;
  final TestStatus status;
  final Duration executionTime;
  final String? errorMessage;
  final String? stackTrace;
  final List<TestAssertion> assertions;
  final DateTime timestamp;
  final List<String> tags;
  final Map<String, dynamic> metadata;

  /// Creates a TestResult from JSON
  factory TestResult.fromJson(Map<String, dynamic> json) {
    if (json case {
      'testName': String testName,
      'status': String statusStr,
      'executionTime': int executionTimeMs,
      'timestamp': String timestampStr,
    }) {
      // Parse status enum
      final status = TestStatus.values.firstWhere(
        (e) => e.name == statusStr,
        orElse: () => throw FormatException('Invalid TestStatus: $statusStr'),
      );

      // Parse timestamp
      final timestamp = DateTime.tryParse(timestampStr);
      if (timestamp == null) {
        throw FormatException('Invalid timestamp format: $timestampStr');
      }

      // Parse assertions
      final assertionsJson = json['assertions'] as List<dynamic>? ?? [];
      final assertions = assertionsJson
        .cast<Map<String, dynamic>>()
        .map(TestAssertion.fromJson)
        .toList();

      // Parse tags and metadata
      final tags = (json['tags'] as List<dynamic>?)?.cast<String>() ?? <String>[];
      final metadata = (json['metadata'] as Map<String, dynamic>?) ?? <String, dynamic>{};

      return TestResult(
        testName: testName,
        status: status,
        executionTime: Duration(milliseconds: executionTimeMs),
        errorMessage: json['errorMessage'] as String?,
        stackTrace: json['stackTrace'] as String?,
        assertions: assertions,
        timestamp: timestamp,
        tags: tags,
        metadata: metadata,
      );
    }
    throw FormatException('Invalid TestResult JSON: missing required fields');
  }

  /// Converts the TestResult to JSON
  Map<String, dynamic> toJson() => {
    'testName': testName,
    'status': status.name,
    'executionTime': executionTime.inMilliseconds,
    'timestamp': timestamp.toIso8601String(),
    'assertions': assertions.map((a) => a.toJson()).toList(),
    'tags': tags,
    'metadata': metadata,
    if (errorMessage != null) 'errorMessage': errorMessage,
    if (stackTrace != null) 'stackTrace': stackTrace,
  };

  /// Creates a copy with optional parameter overrides
  TestResult copyWith({
    String? testName,
    TestStatus? status,
    Duration? executionTime,
    String? errorMessage,
    String? stackTrace,
    List<TestAssertion>? assertions,
    DateTime? timestamp,
    List<String>? tags,
    Map<String, dynamic>? metadata,
  }) => TestResult(
    testName: testName ?? this.testName,
    status: status ?? this.status,
    executionTime: executionTime ?? this.executionTime,
    errorMessage: errorMessage ?? this.errorMessage,
    stackTrace: stackTrace ?? this.stackTrace,
    assertions: assertions ?? this.assertions,
    timestamp: timestamp ?? this.timestamp,
    tags: tags ?? this.tags,
    metadata: metadata ?? this.metadata,
  );

  /// Returns the number of passed assertions
  int get passedAssertions => assertions.where((a) => a.passed).length;

  /// Returns the number of failed assertions
  int get failedAssertions => assertions.where((a) => !a.passed).length;

  /// Returns the success rate as a percentage (0.0 to 1.0)
  double get successRate => assertions.isEmpty ? 0.0 : passedAssertions / assertions.length;

  /// Returns true if all assertions passed
  bool get allAssertionsPassed => assertions.isNotEmpty && failedAssertions == 0;

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is TestResult &&
    runtimeType == other.runtimeType &&
    testName == other.testName &&
    status == other.status &&
    executionTime == other.executionTime &&
    errorMessage == other.errorMessage &&
    stackTrace == other.stackTrace &&
    listEquals(assertions, other.assertions) &&
    timestamp == other.timestamp &&
    listEquals(tags, other.tags) &&
    mapEquals(metadata, other.metadata);

  @override
  int get hashCode => Object.hash(
    testName,
    status,
    executionTime,
    errorMessage,
    stackTrace,
    Object.hashAll(assertions),
    timestamp,
    Object.hashAll(tags),
    Object.hashAll(metadata.entries),
  );

  @override
  String toString() => 'TestResult('
    'testName: $testName, '
    'status: ${status.displayName}, '
    'executionTime: ${executionTime.inMilliseconds}ms, '
    'assertions: ${assertions.length}, '
    'timestamp: $timestamp'
    '${errorMessage != null ? ', error: $errorMessage' : ''}'
    ')';
}