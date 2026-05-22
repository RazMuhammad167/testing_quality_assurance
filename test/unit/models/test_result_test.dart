import 'package:flutter_test/flutter_test.dart';
import 'package:testing_quality_assurance/models/test_result.dart';

void main() {
  group('TestStatus', () {
    test('should have correct display names', () {
      expect(TestStatus.pending.displayName, equals('Pending'));
      expect(TestStatus.running.displayName, equals('Running'));
      expect(TestStatus.passed.displayName, equals('Passed'));
      expect(TestStatus.failed.displayName, equals('Failed'));
      expect(TestStatus.skipped.displayName, equals('Skipped'));
    });

    test('should correctly identify completed status', () {
      expect(TestStatus.pending.isCompleted, isFalse);
      expect(TestStatus.running.isCompleted, isFalse);
      expect(TestStatus.passed.isCompleted, isTrue);
      expect(TestStatus.failed.isCompleted, isTrue);
      expect(TestStatus.skipped.isCompleted, isTrue);
    });

    test('should correctly identify successful status', () {
      expect(TestStatus.pending.isSuccessful, isFalse);
      expect(TestStatus.running.isSuccessful, isFalse);
      expect(TestStatus.passed.isSuccessful, isTrue);
      expect(TestStatus.failed.isSuccessful, isFalse);
      expect(TestStatus.skipped.isSuccessful, isFalse);
    });
  });

  group('TestAssertion', () {
    test('should create TestAssertion with required parameters', () {
      const assertion = TestAssertion(
        description: 'Test assertion',
        passed: true,
      );

      expect(assertion.description, equals('Test assertion'));
      expect(assertion.passed, isTrue);
      expect(assertion.expected, isNull);
      expect(assertion.actual, isNull);
      expect(assertion.errorMessage, isNull);
    });

    test('should create TestAssertion with all parameters', () {
      const assertion = TestAssertion(
        description: 'Test assertion',
        passed: false,
        expected: 'expected value',
        actual: 'actual value',
        errorMessage: 'Error occurred',
      );

      expect(assertion.description, equals('Test assertion'));
      expect(assertion.passed, isFalse);
      expect(assertion.expected, equals('expected value'));
      expect(assertion.actual, equals('actual value'));
      expect(assertion.errorMessage, equals('Error occurred'));
    });

    test('should serialize to JSON correctly', () {
      const assertion = TestAssertion(
        description: 'Test assertion',
        passed: true,
        expected: 42,
        actual: 42,
      );

      final json = assertion.toJson();

      expect(json['description'], equals('Test assertion'));
      expect(json['passed'], isTrue);
      expect(json['expected'], equals(42));
      expect(json['actual'], equals(42));
      expect(json.containsKey('errorMessage'), isFalse);
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'description': 'Test assertion',
        'passed': true,
        'expected': 42,
        'actual': 42,
        'errorMessage': 'Test error',
      };

      final assertion = TestAssertion.fromJson(json);

      expect(assertion.description, equals('Test assertion'));
      expect(assertion.passed, isTrue);
      expect(assertion.expected, equals(42));
      expect(assertion.actual, equals(42));
      expect(assertion.errorMessage, equals('Test error'));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => TestAssertion.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => TestAssertion.fromJson({'description': 'test'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      const original = TestAssertion(
        description: 'Original',
        passed: false,
      );

      final copy = original.copyWith(
        description: 'Updated',
        passed: true,
        expected: 'new expected',
      );

      expect(copy.description, equals('Updated'));
      expect(copy.passed, isTrue);
      expect(copy.expected, equals('new expected'));
      expect(copy.actual, isNull);
      expect(copy.errorMessage, isNull);
    });

    test('should implement equality correctly', () {
      const assertion1 = TestAssertion(
        description: 'Test',
        passed: true,
        expected: 42,
      );

      const assertion2 = TestAssertion(
        description: 'Test',
        passed: true,
        expected: 42,
      );

      const assertion3 = TestAssertion(
        description: 'Different',
        passed: true,
        expected: 42,
      );

      expect(assertion1, equals(assertion2));
      expect(assertion1.hashCode, equals(assertion2.hashCode));
      expect(assertion1, isNot(equals(assertion3)));
    });

    test('should have meaningful toString', () {
      const assertion = TestAssertion(
        description: 'Test assertion',
        passed: true,
        expected: 42,
        actual: 42,
      );

      final string = assertion.toString();
      expect(string, contains('TestAssertion'));
      expect(string, contains('Test assertion'));
      expect(string, contains('passed: true'));
      expect(string, contains('expected: 42'));
      expect(string, contains('actual: 42'));
    });
  });

  group('TestResult', () {
    late DateTime testTimestamp;
    late List<TestAssertion> testAssertions;

    setUp(() {
      testTimestamp = DateTime.now();
      testAssertions = [
        const TestAssertion(description: 'Assertion 1', passed: true),
        const TestAssertion(description: 'Assertion 2', passed: false),
      ];
    });

    test('should create TestResult with required parameters', () {
      final result = TestResult(
        testName: 'Test Name',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: testAssertions,
        timestamp: testTimestamp,
      );

      expect(result.testName, equals('Test Name'));
      expect(result.status, equals(TestStatus.passed));
      expect(result.executionTime, equals(const Duration(milliseconds: 100)));
      expect(result.assertions, equals(testAssertions));
      expect(result.timestamp, equals(testTimestamp));
      expect(result.errorMessage, isNull);
      expect(result.stackTrace, isNull);
      expect(result.tags, isEmpty);
      expect(result.metadata, isEmpty);
    });

    test('should create TestResult with all parameters', () {
      final result = TestResult(
        testName: 'Test Name',
        status: TestStatus.failed,
        executionTime: const Duration(milliseconds: 200),
        errorMessage: 'Test failed',
        stackTrace: 'Stack trace here',
        assertions: testAssertions,
        timestamp: testTimestamp,
        tags: ['unit', 'critical'],
        metadata: {'priority': 'high'},
      );

      expect(result.testName, equals('Test Name'));
      expect(result.status, equals(TestStatus.failed));
      expect(result.executionTime, equals(const Duration(milliseconds: 200)));
      expect(result.errorMessage, equals('Test failed'));
      expect(result.stackTrace, equals('Stack trace here'));
      expect(result.assertions, equals(testAssertions));
      expect(result.timestamp, equals(testTimestamp));
      expect(result.tags, equals(['unit', 'critical']));
      expect(result.metadata, equals({'priority': 'high'}));
    });

    test('should serialize to JSON correctly', () {
      final result = TestResult(
        testName: 'Test Name',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: testAssertions,
        timestamp: testTimestamp,
        tags: ['unit'],
        metadata: {'priority': 'high'},
      );

      final json = result.toJson();

      expect(json['testName'], equals('Test Name'));
      expect(json['status'], equals('passed'));
      expect(json['executionTime'], equals(100));
      expect(json['timestamp'], equals(testTimestamp.toIso8601String()));
      expect(json['assertions'], hasLength(2));
      expect(json['tags'], equals(['unit']));
      expect(json['metadata'], equals({'priority': 'high'}));
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'testName': 'Test Name',
        'status': 'failed',
        'executionTime': 200,
        'timestamp': testTimestamp.toIso8601String(),
        'errorMessage': 'Test failed',
        'stackTrace': 'Stack trace',
        'assertions': [
          {'description': 'Assertion 1', 'passed': true},
          {'description': 'Assertion 2', 'passed': false},
        ],
        'tags': ['unit', 'critical'],
        'metadata': {'priority': 'high'},
      };

      final result = TestResult.fromJson(json);

      expect(result.testName, equals('Test Name'));
      expect(result.status, equals(TestStatus.failed));
      expect(result.executionTime, equals(const Duration(milliseconds: 200)));
      expect(result.errorMessage, equals('Test failed'));
      expect(result.stackTrace, equals('Stack trace'));
      expect(result.assertions, hasLength(2));
      expect(result.timestamp, equals(testTimestamp));
      expect(result.tags, equals(['unit', 'critical']));
      expect(result.metadata, equals({'priority': 'high'}));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => TestResult.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => TestResult.fromJson({
          'testName': 'Test',
          'status': 'invalid_status',
          'executionTime': 100,
          'timestamp': testTimestamp.toIso8601String(),
        }),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => TestResult.fromJson({
          'testName': 'Test',
          'status': 'passed',
          'executionTime': 100,
          'timestamp': 'invalid_timestamp',
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      final original = TestResult(
        testName: 'Original',
        status: TestStatus.pending,
        executionTime: const Duration(milliseconds: 100),
        assertions: testAssertions,
        timestamp: testTimestamp,
      );

      final copy = original.copyWith(
        testName: 'Updated',
        status: TestStatus.passed,
        errorMessage: 'New error',
      );

      expect(copy.testName, equals('Updated'));
      expect(copy.status, equals(TestStatus.passed));
      expect(copy.errorMessage, equals('New error'));
      expect(copy.executionTime, equals(const Duration(milliseconds: 100)));
      expect(copy.assertions, equals(testAssertions));
      expect(copy.timestamp, equals(testTimestamp));
    });

    test('should calculate assertion statistics correctly', () {
      final result = TestResult(
        testName: 'Test',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: [
          const TestAssertion(description: 'Pass 1', passed: true),
          const TestAssertion(description: 'Pass 2', passed: true),
          const TestAssertion(description: 'Fail 1', passed: false),
        ],
        timestamp: testTimestamp,
      );

      expect(result.passedAssertions, equals(2));
      expect(result.failedAssertions, equals(1));
      expect(result.successRate, closeTo(0.667, 0.001));
      expect(result.allAssertionsPassed, isFalse);
    });

    test('should handle empty assertions list', () {
      final result = TestResult(
        testName: 'Test',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: [],
        timestamp: testTimestamp,
      );

      expect(result.passedAssertions, equals(0));
      expect(result.failedAssertions, equals(0));
      expect(result.successRate, equals(0.0));
      expect(result.allAssertionsPassed, isFalse);
    });

    test('should implement equality correctly', () {
      final result1 = TestResult(
        testName: 'Test',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: testAssertions,
        timestamp: testTimestamp,
      );

      final result2 = TestResult(
        testName: 'Test',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: testAssertions,
        timestamp: testTimestamp,
      );

      final result3 = TestResult(
        testName: 'Different',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: testAssertions,
        timestamp: testTimestamp,
      );

      expect(result1, equals(result2));
      expect(result1.hashCode, equals(result2.hashCode));
      expect(result1, isNot(equals(result3)));
    });

    test('should have meaningful toString', () {
      final result = TestResult(
        testName: 'Test Name',
        status: TestStatus.passed,
        executionTime: const Duration(milliseconds: 100),
        assertions: testAssertions,
        timestamp: testTimestamp,
      );

      final string = result.toString();
      expect(string, contains('TestResult'));
      expect(string, contains('Test Name'));
      expect(string, contains('Passed'));
      expect(string, contains('100ms'));
    });
  });
}