import 'package:flutter/foundation.dart';

/// Represents coverage information for a single file
@immutable
class FileCoverage {
  const FileCoverage({
    required this.filePath,
    required this.coveragePercentage,
    required this.totalLines,
    required this.coveredLines,
    required this.uncoveredLineNumbers,
    this.branchCoverage = 0.0,
    this.functionCoverage = 0.0,
  });

  final String filePath;
  final double coveragePercentage;
  final int totalLines;
  final int coveredLines;
  final List<int> uncoveredLineNumbers;
  final double branchCoverage;
  final double functionCoverage;

  /// Creates a FileCoverage from JSON
  factory FileCoverage.fromJson(Map<String, dynamic> json) {
    if (json case {
      'filePath': String filePath,
      'coveragePercentage': num coveragePercentage,
      'totalLines': int totalLines,
      'coveredLines': int coveredLines,
    }) {
      final uncoveredLines = (json['uncoveredLineNumbers'] as List<dynamic>?)
        ?.cast<int>() ?? <int>[];
      
      return FileCoverage(
        filePath: filePath,
        coveragePercentage: coveragePercentage.toDouble(),
        totalLines: totalLines,
        coveredLines: coveredLines,
        uncoveredLineNumbers: uncoveredLines,
        branchCoverage: (json['branchCoverage'] as num?)?.toDouble() ?? 0.0,
        functionCoverage: (json['functionCoverage'] as num?)?.toDouble() ?? 0.0,
      );
    }
    throw FormatException('Invalid FileCoverage JSON: missing required fields');
  }

  /// Converts the FileCoverage to JSON
  Map<String, dynamic> toJson() => {
    'filePath': filePath,
    'coveragePercentage': coveragePercentage,
    'totalLines': totalLines,
    'coveredLines': coveredLines,
    'uncoveredLineNumbers': uncoveredLineNumbers,
    'branchCoverage': branchCoverage,
    'functionCoverage': functionCoverage,
  };

  /// Creates a copy with optional parameter overrides
  FileCoverage copyWith({
    String? filePath,
    double? coveragePercentage,
    int? totalLines,
    int? coveredLines,
    List<int>? uncoveredLineNumbers,
    double? branchCoverage,
    double? functionCoverage,
  }) => FileCoverage(
    filePath: filePath ?? this.filePath,
    coveragePercentage: coveragePercentage ?? this.coveragePercentage,
    totalLines: totalLines ?? this.totalLines,
    coveredLines: coveredLines ?? this.coveredLines,
    uncoveredLineNumbers: uncoveredLineNumbers ?? this.uncoveredLineNumbers,
    branchCoverage: branchCoverage ?? this.branchCoverage,
    functionCoverage: functionCoverage ?? this.functionCoverage,
  );

  /// Returns the number of uncovered lines
  int get uncoveredLines => totalLines - coveredLines;

  /// Returns true if the file meets the specified coverage threshold
  bool meetsThreshold(double threshold) => coveragePercentage >= threshold;

  /// Returns the file name without the path
  String get fileName => filePath.split('/').last;

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is FileCoverage &&
    runtimeType == other.runtimeType &&
    filePath == other.filePath &&
    coveragePercentage == other.coveragePercentage &&
    totalLines == other.totalLines &&
    coveredLines == other.coveredLines &&
    listEquals(uncoveredLineNumbers, other.uncoveredLineNumbers) &&
    branchCoverage == other.branchCoverage &&
    functionCoverage == other.functionCoverage;

  @override
  int get hashCode => Object.hash(
    filePath,
    coveragePercentage,
    totalLines,
    coveredLines,
    Object.hashAll(uncoveredLineNumbers),
    branchCoverage,
    functionCoverage,
  );

  @override
  String toString() => 'FileCoverage('
    'filePath: $filePath, '
    'coverage: ${coveragePercentage.toStringAsFixed(1)}%, '
    'lines: $coveredLines/$totalLines'
    ')';
}

/// Represents an uncovered line in the codebase
@immutable
class UncoveredLine {
  const UncoveredLine({
    required this.filePath,
    required this.lineNumber,
    required this.content,
    this.reason,
  });

  final String filePath;
  final int lineNumber;
  final String content;
  final String? reason;

  /// Creates an UncoveredLine from JSON
  factory UncoveredLine.fromJson(Map<String, dynamic> json) {
    if (json case {
      'filePath': String filePath,
      'lineNumber': int lineNumber,
      'content': String content,
    }) {
      return UncoveredLine(
        filePath: filePath,
        lineNumber: lineNumber,
        content: content,
        reason: json['reason'] as String?,
      );
    }
    throw FormatException('Invalid UncoveredLine JSON: missing required fields');
  }

  /// Converts the UncoveredLine to JSON
  Map<String, dynamic> toJson() => {
    'filePath': filePath,
    'lineNumber': lineNumber,
    'content': content,
    if (reason != null) 'reason': reason,
  };

  /// Creates a copy with optional parameter overrides
  UncoveredLine copyWith({
    String? filePath,
    int? lineNumber,
    String? content,
    String? reason,
  }) => UncoveredLine(
    filePath: filePath ?? this.filePath,
    lineNumber: lineNumber ?? this.lineNumber,
    content: content ?? this.content,
    reason: reason ?? this.reason,
  );

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is UncoveredLine &&
    runtimeType == other.runtimeType &&
    filePath == other.filePath &&
    lineNumber == other.lineNumber &&
    content == other.content &&
    reason == other.reason;

  @override
  int get hashCode => Object.hash(filePath, lineNumber, content, reason);

  @override
  String toString() => 'UncoveredLine('
    'filePath: $filePath, '
    'lineNumber: $lineNumber, '
    'content: ${content.trim()}'
    '${reason != null ? ', reason: $reason' : ''}'
    ')';
}

/// Represents detailed coverage metrics
@immutable
class CoverageMetrics {
  const CoverageMetrics({
    required this.lineCoverage,
    required this.branchCoverage,
    required this.functionCoverage,
    required this.totalLines,
    required this.coveredLines,
    required this.totalBranches,
    required this.coveredBranches,
    required this.totalFunctions,
    required this.coveredFunctions,
  });

  final double lineCoverage;
  final double branchCoverage;
  final double functionCoverage;
  final int totalLines;
  final int coveredLines;
  final int totalBranches;
  final int coveredBranches;
  final int totalFunctions;
  final int coveredFunctions;

  /// Creates CoverageMetrics from JSON
  factory CoverageMetrics.fromJson(Map<String, dynamic> json) {
    if (json case {
      'lineCoverage': num lineCoverage,
      'branchCoverage': num branchCoverage,
      'functionCoverage': num functionCoverage,
      'totalLines': int totalLines,
      'coveredLines': int coveredLines,
      'totalBranches': int totalBranches,
      'coveredBranches': int coveredBranches,
      'totalFunctions': int totalFunctions,
      'coveredFunctions': int coveredFunctions,
    }) {
      return CoverageMetrics(
        lineCoverage: lineCoverage.toDouble(),
        branchCoverage: branchCoverage.toDouble(),
        functionCoverage: functionCoverage.toDouble(),
        totalLines: totalLines,
        coveredLines: coveredLines,
        totalBranches: totalBranches,
        coveredBranches: coveredBranches,
        totalFunctions: totalFunctions,
        coveredFunctions: coveredFunctions,
      );
    }
    throw FormatException('Invalid CoverageMetrics JSON: missing required fields');
  }

  /// Converts the CoverageMetrics to JSON
  Map<String, dynamic> toJson() => {
    'lineCoverage': lineCoverage,
    'branchCoverage': branchCoverage,
    'functionCoverage': functionCoverage,
    'totalLines': totalLines,
    'coveredLines': coveredLines,
    'totalBranches': totalBranches,
    'coveredBranches': coveredBranches,
    'totalFunctions': totalFunctions,
    'coveredFunctions': coveredFunctions,
  };

  /// Creates a copy with optional parameter overrides
  CoverageMetrics copyWith({
    double? lineCoverage,
    double? branchCoverage,
    double? functionCoverage,
    int? totalLines,
    int? coveredLines,
    int? totalBranches,
    int? coveredBranches,
    int? totalFunctions,
    int? coveredFunctions,
  }) => CoverageMetrics(
    lineCoverage: lineCoverage ?? this.lineCoverage,
    branchCoverage: branchCoverage ?? this.branchCoverage,
    functionCoverage: functionCoverage ?? this.functionCoverage,
    totalLines: totalLines ?? this.totalLines,
    coveredLines: coveredLines ?? this.coveredLines,
    totalBranches: totalBranches ?? this.totalBranches,
    coveredBranches: coveredBranches ?? this.coveredBranches,
    totalFunctions: totalFunctions ?? this.totalFunctions,
    coveredFunctions: coveredFunctions ?? this.coveredFunctions,
  );

  /// Returns the overall coverage as a weighted average
  double get overallCoverage => (lineCoverage + branchCoverage + functionCoverage) / 3;

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is CoverageMetrics &&
    runtimeType == other.runtimeType &&
    lineCoverage == other.lineCoverage &&
    branchCoverage == other.branchCoverage &&
    functionCoverage == other.functionCoverage &&
    totalLines == other.totalLines &&
    coveredLines == other.coveredLines &&
    totalBranches == other.totalBranches &&
    coveredBranches == other.coveredBranches &&
    totalFunctions == other.totalFunctions &&
    coveredFunctions == other.coveredFunctions;

  @override
  int get hashCode => Object.hash(
    lineCoverage,
    branchCoverage,
    functionCoverage,
    totalLines,
    coveredLines,
    totalBranches,
    coveredBranches,
    totalFunctions,
    coveredFunctions,
  );

  @override
  String toString() => 'CoverageMetrics('
    'line: ${lineCoverage.toStringAsFixed(1)}%, '
    'branch: ${branchCoverage.toStringAsFixed(1)}%, '
    'function: ${functionCoverage.toStringAsFixed(1)}%'
    ')';
}

/// Represents a comprehensive coverage report with detailed analysis
@immutable
class CoverageReport {
  const CoverageReport({
    required this.overallCoverage,
    required this.fileCoverage,
    required this.uncoveredLines,
    required this.generatedAt,
    required this.metrics,
    this.threshold = 80.0,
    this.projectName,
    this.version,
  });

  final double overallCoverage;
  final Map<String, FileCoverage> fileCoverage;
  final List<UncoveredLine> uncoveredLines;
  final DateTime generatedAt;
  final CoverageMetrics metrics;
  final double threshold;
  final String? projectName;
  final String? version;

  /// Creates a CoverageReport from JSON
  factory CoverageReport.fromJson(Map<String, dynamic> json) {
    if (json case {
      'overallCoverage': num overallCoverage,
      'generatedAt': String generatedAtStr,
      'metrics': Map<String, dynamic> metricsJson,
    }) {
      // Parse timestamp
      final generatedAt = DateTime.tryParse(generatedAtStr);
      if (generatedAt == null) {
        throw FormatException('Invalid timestamp format: $generatedAtStr');
      }

      // Parse file coverage
      final fileCoverageJson = json['fileCoverage'] as Map<String, dynamic>? ?? {};
      final fileCoverage = fileCoverageJson.map(
        (key, value) => MapEntry(
          key,
          FileCoverage.fromJson(value as Map<String, dynamic>),
        ),
      );

      // Parse uncovered lines
      final uncoveredLinesJson = json['uncoveredLines'] as List<dynamic>? ?? [];
      final uncoveredLines = uncoveredLinesJson
        .cast<Map<String, dynamic>>()
        .map(UncoveredLine.fromJson)
        .toList();

      // Parse metrics
      final metrics = CoverageMetrics.fromJson(metricsJson);

      return CoverageReport(
        overallCoverage: overallCoverage.toDouble(),
        fileCoverage: fileCoverage,
        uncoveredLines: uncoveredLines,
        generatedAt: generatedAt,
        metrics: metrics,
        threshold: (json['threshold'] as num?)?.toDouble() ?? 80.0,
        projectName: json['projectName'] as String?,
        version: json['version'] as String?,
      );
    }
    throw FormatException('Invalid CoverageReport JSON: missing required fields');
  }

  /// Converts the CoverageReport to JSON
  Map<String, dynamic> toJson() => {
    'overallCoverage': overallCoverage,
    'fileCoverage': fileCoverage.map((key, value) => MapEntry(key, value.toJson())),
    'uncoveredLines': uncoveredLines.map((line) => line.toJson()).toList(),
    'generatedAt': generatedAt.toIso8601String(),
    'metrics': metrics.toJson(),
    'threshold': threshold,
    if (projectName != null) 'projectName': projectName,
    if (version != null) 'version': version,
  };

  /// Creates a copy with optional parameter overrides
  CoverageReport copyWith({
    double? overallCoverage,
    Map<String, FileCoverage>? fileCoverage,
    List<UncoveredLine>? uncoveredLines,
    DateTime? generatedAt,
    CoverageMetrics? metrics,
    double? threshold,
    String? projectName,
    String? version,
  }) => CoverageReport(
    overallCoverage: overallCoverage ?? this.overallCoverage,
    fileCoverage: fileCoverage ?? this.fileCoverage,
    uncoveredLines: uncoveredLines ?? this.uncoveredLines,
    generatedAt: generatedAt ?? this.generatedAt,
    metrics: metrics ?? this.metrics,
    threshold: threshold ?? this.threshold,
    projectName: projectName ?? this.projectName,
    version: version ?? this.version,
  );

  /// Returns true if the overall coverage meets the threshold
  bool meetsThreshold([double? customThreshold]) {
    final targetThreshold = customThreshold ?? threshold;
    return overallCoverage >= targetThreshold;
  }

  /// Returns files that don't meet the threshold
  List<FileCoverage> get filesBelowThreshold => fileCoverage.values
    .where((file) => !file.meetsThreshold(threshold))
    .toList();

  /// Returns the number of files analyzed
  int get totalFiles => fileCoverage.length;

  /// Returns the number of files that meet the threshold
  int get filesAboveThreshold => fileCoverage.values
    .where((file) => file.meetsThreshold(threshold))
    .length;

  /// Returns coverage summary statistics
  Map<String, dynamic> get summary => {
    'overallCoverage': overallCoverage,
    'threshold': threshold,
    'meetsThreshold': meetsThreshold(),
    'totalFiles': totalFiles,
    'filesAboveThreshold': filesAboveThreshold,
    'filesBelowThreshold': filesBelowThreshold.length,
    'totalUncoveredLines': uncoveredLines.length,
    'generatedAt': generatedAt.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is CoverageReport &&
    runtimeType == other.runtimeType &&
    overallCoverage == other.overallCoverage &&
    mapEquals(fileCoverage, other.fileCoverage) &&
    listEquals(uncoveredLines, other.uncoveredLines) &&
    generatedAt == other.generatedAt &&
    metrics == other.metrics &&
    threshold == other.threshold &&
    projectName == other.projectName &&
    version == other.version;

  @override
  int get hashCode => Object.hash(
    overallCoverage,
    Object.hashAll(fileCoverage.entries),
    Object.hashAll(uncoveredLines),
    generatedAt,
    metrics,
    threshold,
    projectName,
    version,
  );

  @override
  String toString() => 'CoverageReport('
    'overallCoverage: ${overallCoverage.toStringAsFixed(1)}%, '
    'files: $totalFiles, '
    'threshold: ${threshold.toStringAsFixed(1)}%, '
    'meetsThreshold: ${meetsThreshold()}, '
    'generatedAt: $generatedAt'
    ')';
}