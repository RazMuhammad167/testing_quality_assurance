import 'package:flutter_test/flutter_test.dart';
import 'package:testing_quality_assurance/models/coverage_report.dart';

void main() {
  group('FileCoverage', () {
    test('should create FileCoverage with required parameters', () {
      const fileCoverage = FileCoverage(
        filePath: '/path/to/file.dart',
        coveragePercentage: 85.5,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [10, 20, 30],
      );

      expect(fileCoverage.filePath, equals('/path/to/file.dart'));
      expect(fileCoverage.coveragePercentage, equals(85.5));
      expect(fileCoverage.totalLines, equals(100));
      expect(fileCoverage.coveredLines, equals(85));
      expect(fileCoverage.uncoveredLineNumbers, equals([10, 20, 30]));
      expect(fileCoverage.branchCoverage, equals(0.0));
      expect(fileCoverage.functionCoverage, equals(0.0));
    });

    test('should create FileCoverage with all parameters', () {
      const fileCoverage = FileCoverage(
        filePath: '/path/to/file.dart',
        coveragePercentage: 85.5,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [10, 20, 30],
        branchCoverage: 90.0,
        functionCoverage: 95.0,
      );

      expect(fileCoverage.branchCoverage, equals(90.0));
      expect(fileCoverage.functionCoverage, equals(95.0));
    });

    test('should serialize to JSON correctly', () {
      const fileCoverage = FileCoverage(
        filePath: '/path/to/file.dart',
        coveragePercentage: 85.5,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [10, 20, 30],
        branchCoverage: 90.0,
        functionCoverage: 95.0,
      );

      final json = fileCoverage.toJson();

      expect(json['filePath'], equals('/path/to/file.dart'));
      expect(json['coveragePercentage'], equals(85.5));
      expect(json['totalLines'], equals(100));
      expect(json['coveredLines'], equals(85));
      expect(json['uncoveredLineNumbers'], equals([10, 20, 30]));
      expect(json['branchCoverage'], equals(90.0));
      expect(json['functionCoverage'], equals(95.0));
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'filePath': '/path/to/file.dart',
        'coveragePercentage': 85.5,
        'totalLines': 100,
        'coveredLines': 85,
        'uncoveredLineNumbers': [10, 20, 30],
        'branchCoverage': 90.0,
        'functionCoverage': 95.0,
      };

      final fileCoverage = FileCoverage.fromJson(json);

      expect(fileCoverage.filePath, equals('/path/to/file.dart'));
      expect(fileCoverage.coveragePercentage, equals(85.5));
      expect(fileCoverage.totalLines, equals(100));
      expect(fileCoverage.coveredLines, equals(85));
      expect(fileCoverage.uncoveredLineNumbers, equals([10, 20, 30]));
      expect(fileCoverage.branchCoverage, equals(90.0));
      expect(fileCoverage.functionCoverage, equals(95.0));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => FileCoverage.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      const original = FileCoverage(
        filePath: '/original.dart',
        coveragePercentage: 80.0,
        totalLines: 100,
        coveredLines: 80,
        uncoveredLineNumbers: [1, 2, 3],
      );

      final copy = original.copyWith(
        filePath: '/updated.dart',
        coveragePercentage: 90.0,
        branchCoverage: 85.0,
      );

      expect(copy.filePath, equals('/updated.dart'));
      expect(copy.coveragePercentage, equals(90.0));
      expect(copy.branchCoverage, equals(85.0));
      expect(copy.totalLines, equals(100));
      expect(copy.coveredLines, equals(80));
    });

    test('should calculate uncovered lines correctly', () {
      const fileCoverage = FileCoverage(
        filePath: '/path/to/file.dart',
        coveragePercentage: 80.0,
        totalLines: 100,
        coveredLines: 80,
        uncoveredLineNumbers: [1, 2, 3],
      );

      expect(fileCoverage.uncoveredLines, equals(20));
    });

    test('should check threshold correctly', () {
      const fileCoverage = FileCoverage(
        filePath: '/path/to/file.dart',
        coveragePercentage: 85.0,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [],
      );

      expect(fileCoverage.meetsThreshold(80.0), isTrue);
      expect(fileCoverage.meetsThreshold(90.0), isFalse);
    });

    test('should extract file name correctly', () {
      const fileCoverage = FileCoverage(
        filePath: '/path/to/my_file.dart',
        coveragePercentage: 85.0,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [],
      );

      expect(fileCoverage.fileName, equals('my_file.dart'));
    });

    test('should implement equality correctly', () {
      const fileCoverage1 = FileCoverage(
        filePath: '/path/to/file.dart',
        coveragePercentage: 85.0,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [1, 2, 3],
      );

      const fileCoverage2 = FileCoverage(
        filePath: '/path/to/file.dart',
        coveragePercentage: 85.0,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [1, 2, 3],
      );

      const fileCoverage3 = FileCoverage(
        filePath: '/different/file.dart',
        coveragePercentage: 85.0,
        totalLines: 100,
        coveredLines: 85,
        uncoveredLineNumbers: [1, 2, 3],
      );

      expect(fileCoverage1, equals(fileCoverage2));
      expect(fileCoverage1.hashCode, equals(fileCoverage2.hashCode));
      expect(fileCoverage1, isNot(equals(fileCoverage3)));
    });
  });

  group('UncoveredLine', () {
    test('should create UncoveredLine with required parameters', () {
      const uncoveredLine = UncoveredLine(
        filePath: '/path/to/file.dart',
        lineNumber: 42,
        content: 'print("uncovered line");',
      );

      expect(uncoveredLine.filePath, equals('/path/to/file.dart'));
      expect(uncoveredLine.lineNumber, equals(42));
      expect(uncoveredLine.content, equals('print("uncovered line");'));
      expect(uncoveredLine.reason, isNull);
    });

    test('should create UncoveredLine with reason', () {
      const uncoveredLine = UncoveredLine(
        filePath: '/path/to/file.dart',
        lineNumber: 42,
        content: 'print("uncovered line");',
        reason: 'Dead code',
      );

      expect(uncoveredLine.reason, equals('Dead code'));
    });

    test('should serialize to JSON correctly', () {
      const uncoveredLine = UncoveredLine(
        filePath: '/path/to/file.dart',
        lineNumber: 42,
        content: 'print("uncovered line");',
        reason: 'Dead code',
      );

      final json = uncoveredLine.toJson();

      expect(json['filePath'], equals('/path/to/file.dart'));
      expect(json['lineNumber'], equals(42));
      expect(json['content'], equals('print("uncovered line");'));
      expect(json['reason'], equals('Dead code'));
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'filePath': '/path/to/file.dart',
        'lineNumber': 42,
        'content': 'print("uncovered line");',
        'reason': 'Dead code',
      };

      final uncoveredLine = UncoveredLine.fromJson(json);

      expect(uncoveredLine.filePath, equals('/path/to/file.dart'));
      expect(uncoveredLine.lineNumber, equals(42));
      expect(uncoveredLine.content, equals('print("uncovered line");'));
      expect(uncoveredLine.reason, equals('Dead code'));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => UncoveredLine.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      const original = UncoveredLine(
        filePath: '/original.dart',
        lineNumber: 10,
        content: 'original content',
      );

      final copy = original.copyWith(
        filePath: '/updated.dart',
        reason: 'New reason',
      );

      expect(copy.filePath, equals('/updated.dart'));
      expect(copy.lineNumber, equals(10));
      expect(copy.content, equals('original content'));
      expect(copy.reason, equals('New reason'));
    });

    test('should implement equality correctly', () {
      const line1 = UncoveredLine(
        filePath: '/path/to/file.dart',
        lineNumber: 42,
        content: 'content',
      );

      const line2 = UncoveredLine(
        filePath: '/path/to/file.dart',
        lineNumber: 42,
        content: 'content',
      );

      const line3 = UncoveredLine(
        filePath: '/path/to/file.dart',
        lineNumber: 43,
        content: 'content',
      );

      expect(line1, equals(line2));
      expect(line1.hashCode, equals(line2.hashCode));
      expect(line1, isNot(equals(line3)));
    });
  });

  group('CoverageMetrics', () {
    test('should create CoverageMetrics with all parameters', () {
      const metrics = CoverageMetrics(
        lineCoverage: 85.0,
        branchCoverage: 90.0,
        functionCoverage: 95.0,
        totalLines: 1000,
        coveredLines: 850,
        totalBranches: 200,
        coveredBranches: 180,
        totalFunctions: 100,
        coveredFunctions: 95,
      );

      expect(metrics.lineCoverage, equals(85.0));
      expect(metrics.branchCoverage, equals(90.0));
      expect(metrics.functionCoverage, equals(95.0));
      expect(metrics.totalLines, equals(1000));
      expect(metrics.coveredLines, equals(850));
      expect(metrics.totalBranches, equals(200));
      expect(metrics.coveredBranches, equals(180));
      expect(metrics.totalFunctions, equals(100));
      expect(metrics.coveredFunctions, equals(95));
    });

    test('should serialize to JSON correctly', () {
      const metrics = CoverageMetrics(
        lineCoverage: 85.0,
        branchCoverage: 90.0,
        functionCoverage: 95.0,
        totalLines: 1000,
        coveredLines: 850,
        totalBranches: 200,
        coveredBranches: 180,
        totalFunctions: 100,
        coveredFunctions: 95,
      );

      final json = metrics.toJson();

      expect(json['lineCoverage'], equals(85.0));
      expect(json['branchCoverage'], equals(90.0));
      expect(json['functionCoverage'], equals(95.0));
      expect(json['totalLines'], equals(1000));
      expect(json['coveredLines'], equals(850));
      expect(json['totalBranches'], equals(200));
      expect(json['coveredBranches'], equals(180));
      expect(json['totalFunctions'], equals(100));
      expect(json['coveredFunctions'], equals(95));
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'lineCoverage': 85.0,
        'branchCoverage': 90.0,
        'functionCoverage': 95.0,
        'totalLines': 1000,
        'coveredLines': 850,
        'totalBranches': 200,
        'coveredBranches': 180,
        'totalFunctions': 100,
        'coveredFunctions': 95,
      };

      final metrics = CoverageMetrics.fromJson(json);

      expect(metrics.lineCoverage, equals(85.0));
      expect(metrics.branchCoverage, equals(90.0));
      expect(metrics.functionCoverage, equals(95.0));
      expect(metrics.totalLines, equals(1000));
      expect(metrics.coveredLines, equals(850));
      expect(metrics.totalBranches, equals(200));
      expect(metrics.coveredBranches, equals(180));
      expect(metrics.totalFunctions, equals(100));
      expect(metrics.coveredFunctions, equals(95));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => CoverageMetrics.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      const original = CoverageMetrics(
        lineCoverage: 80.0,
        branchCoverage: 85.0,
        functionCoverage: 90.0,
        totalLines: 1000,
        coveredLines: 800,
        totalBranches: 200,
        coveredBranches: 170,
        totalFunctions: 100,
        coveredFunctions: 90,
      );

      final copy = original.copyWith(
        lineCoverage: 85.0,
        coveredLines: 850,
      );

      expect(copy.lineCoverage, equals(85.0));
      expect(copy.coveredLines, equals(850));
      expect(copy.branchCoverage, equals(85.0));
      expect(copy.functionCoverage, equals(90.0));
    });

    test('should calculate overall coverage correctly', () {
      const metrics = CoverageMetrics(
        lineCoverage: 80.0,
        branchCoverage: 90.0,
        functionCoverage: 85.0,
        totalLines: 1000,
        coveredLines: 800,
        totalBranches: 200,
        coveredBranches: 180,
        totalFunctions: 100,
        coveredFunctions: 85,
      );

      expect(metrics.overallCoverage, closeTo(85.0, 0.001));
    });

    test('should implement equality correctly', () {
      const metrics1 = CoverageMetrics(
        lineCoverage: 85.0,
        branchCoverage: 90.0,
        functionCoverage: 95.0,
        totalLines: 1000,
        coveredLines: 850,
        totalBranches: 200,
        coveredBranches: 180,
        totalFunctions: 100,
        coveredFunctions: 95,
      );

      const metrics2 = CoverageMetrics(
        lineCoverage: 85.0,
        branchCoverage: 90.0,
        functionCoverage: 95.0,
        totalLines: 1000,
        coveredLines: 850,
        totalBranches: 200,
        coveredBranches: 180,
        totalFunctions: 100,
        coveredFunctions: 95,
      );

      const metrics3 = CoverageMetrics(
        lineCoverage: 80.0,
        branchCoverage: 90.0,
        functionCoverage: 95.0,
        totalLines: 1000,
        coveredLines: 850,
        totalBranches: 200,
        coveredBranches: 180,
        totalFunctions: 100,
        coveredFunctions: 95,
      );

      expect(metrics1, equals(metrics2));
      expect(metrics1.hashCode, equals(metrics2.hashCode));
      expect(metrics1, isNot(equals(metrics3)));
    });
  });

  group('CoverageReport', () {
    late DateTime testTimestamp;
    late Map<String, FileCoverage> testFileCoverage;
    late List<UncoveredLine> testUncoveredLines;
    late CoverageMetrics testMetrics;

    setUp(() {
      testTimestamp = DateTime.now();
      testFileCoverage = {
        'file1.dart': const FileCoverage(
          filePath: 'file1.dart',
          coveragePercentage: 85.0,
          totalLines: 100,
          coveredLines: 85,
          uncoveredLineNumbers: [10, 20],
        ),
        'file2.dart': const FileCoverage(
          filePath: 'file2.dart',
          coveragePercentage: 90.0,
          totalLines: 50,
          coveredLines: 45,
          uncoveredLineNumbers: [5],
        ),
      };
      testUncoveredLines = [
        const UncoveredLine(
          filePath: 'file1.dart',
          lineNumber: 10,
          content: 'uncovered line 1',
        ),
        const UncoveredLine(
          filePath: 'file1.dart',
          lineNumber: 20,
          content: 'uncovered line 2',
        ),
      ];
      testMetrics = const CoverageMetrics(
        lineCoverage: 87.0,
        branchCoverage: 85.0,
        functionCoverage: 90.0,
        totalLines: 150,
        coveredLines: 130,
        totalBranches: 50,
        coveredBranches: 42,
        totalFunctions: 20,
        coveredFunctions: 18,
      );
    });

    test('should create CoverageReport with required parameters', () {
      final report = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
      );

      expect(report.overallCoverage, equals(87.0));
      expect(report.fileCoverage, equals(testFileCoverage));
      expect(report.uncoveredLines, equals(testUncoveredLines));
      expect(report.generatedAt, equals(testTimestamp));
      expect(report.metrics, equals(testMetrics));
      expect(report.threshold, equals(80.0));
      expect(report.projectName, isNull);
      expect(report.version, isNull);
    });

    test('should create CoverageReport with all parameters', () {
      final report = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
        threshold: 85.0,
        projectName: 'Test Project',
        version: '1.0.0',
      );

      expect(report.threshold, equals(85.0));
      expect(report.projectName, equals('Test Project'));
      expect(report.version, equals('1.0.0'));
    });

    test('should serialize to JSON correctly', () {
      final report = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
        threshold: 85.0,
        projectName: 'Test Project',
        version: '1.0.0',
      );

      final json = report.toJson();

      expect(json['overallCoverage'], equals(87.0));
      expect(json['fileCoverage'], isA<Map<String, dynamic>>());
      expect(json['uncoveredLines'], isA<List<dynamic>>());
      expect(json['generatedAt'], equals(testTimestamp.toIso8601String()));
      expect(json['metrics'], isA<Map<String, dynamic>>());
      expect(json['threshold'], equals(85.0));
      expect(json['projectName'], equals('Test Project'));
      expect(json['version'], equals('1.0.0'));
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'overallCoverage': 87.0,
        'fileCoverage': {
          'file1.dart': {
            'filePath': 'file1.dart',
            'coveragePercentage': 85.0,
            'totalLines': 100,
            'coveredLines': 85,
            'uncoveredLineNumbers': [10, 20],
          },
        },
        'uncoveredLines': [
          {
            'filePath': 'file1.dart',
            'lineNumber': 10,
            'content': 'uncovered line 1',
          },
        ],
        'generatedAt': testTimestamp.toIso8601String(),
        'metrics': {
          'lineCoverage': 87.0,
          'branchCoverage': 85.0,
          'functionCoverage': 90.0,
          'totalLines': 150,
          'coveredLines': 130,
          'totalBranches': 50,
          'coveredBranches': 42,
          'totalFunctions': 20,
          'coveredFunctions': 18,
        },
        'threshold': 85.0,
        'projectName': 'Test Project',
        'version': '1.0.0',
      };

      final report = CoverageReport.fromJson(json);

      expect(report.overallCoverage, equals(87.0));
      expect(report.fileCoverage, hasLength(1));
      expect(report.uncoveredLines, hasLength(1));
      expect(report.generatedAt, equals(testTimestamp));
      expect(report.threshold, equals(85.0));
      expect(report.projectName, equals('Test Project'));
      expect(report.version, equals('1.0.0'));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => CoverageReport.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => CoverageReport.fromJson({
          'overallCoverage': 87.0,
          'generatedAt': 'invalid_timestamp',
          'metrics': {},
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      final original = CoverageReport(
        overallCoverage: 80.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
      );

      final copy = original.copyWith(
        overallCoverage: 90.0,
        threshold: 85.0,
        projectName: 'Updated Project',
      );

      expect(copy.overallCoverage, equals(90.0));
      expect(copy.threshold, equals(85.0));
      expect(copy.projectName, equals('Updated Project'));
      expect(copy.fileCoverage, equals(testFileCoverage));
      expect(copy.generatedAt, equals(testTimestamp));
    });

    test('should check threshold correctly', () {
      final report = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
        threshold: 85.0,
      );

      expect(report.meetsThreshold(), isTrue);
      expect(report.meetsThreshold(90.0), isFalse);
    });

    test('should identify files below threshold', () {
      final fileCoverageWithLowCoverage = {
        'file1.dart': const FileCoverage(
          filePath: 'file1.dart',
          coveragePercentage: 70.0, // Below 80% threshold
          totalLines: 100,
          coveredLines: 70,
          uncoveredLineNumbers: [],
        ),
        'file2.dart': const FileCoverage(
          filePath: 'file2.dart',
          coveragePercentage: 90.0, // Above 80% threshold
          totalLines: 50,
          coveredLines: 45,
          uncoveredLineNumbers: [],
        ),
      };

      final report = CoverageReport(
        overallCoverage: 80.0,
        fileCoverage: fileCoverageWithLowCoverage,
        uncoveredLines: [],
        generatedAt: testTimestamp,
        metrics: testMetrics,
        threshold: 80.0,
      );

      final filesBelowThreshold = report.filesBelowThreshold;
      expect(filesBelowThreshold, hasLength(1));
      expect(filesBelowThreshold.first.filePath, equals('file1.dart'));
    });

    test('should calculate summary statistics correctly', () {
      final report = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
        threshold: 85.0,
      );

      expect(report.totalFiles, equals(2));
      expect(report.filesAboveThreshold, equals(2));

      final summary = report.summary;
      expect(summary['overallCoverage'], equals(87.0));
      expect(summary['threshold'], equals(85.0));
      expect(summary['meetsThreshold'], isTrue);
      expect(summary['totalFiles'], equals(2));
      expect(summary['filesAboveThreshold'], equals(2));
      expect(summary['filesBelowThreshold'], equals(0));
      expect(summary['totalUncoveredLines'], equals(2));
    });

    test('should implement equality correctly', () {
      final report1 = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
      );

      final report2 = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
      );

      final report3 = CoverageReport(
        overallCoverage: 90.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
      );

      expect(report1, equals(report2));
      expect(report1.hashCode, equals(report2.hashCode));
      expect(report1, isNot(equals(report3)));
    });

    test('should have meaningful toString', () {
      final report = CoverageReport(
        overallCoverage: 87.0,
        fileCoverage: testFileCoverage,
        uncoveredLines: testUncoveredLines,
        generatedAt: testTimestamp,
        metrics: testMetrics,
        threshold: 85.0,
      );

      final string = report.toString();
      expect(string, contains('CoverageReport'));
      expect(string, contains('87.0%'));
      expect(string, contains('files: 2'));
      expect(string, contains('threshold: 85.0%'));
      expect(string, contains('meetsThreshold: true'));
    });
  });
}