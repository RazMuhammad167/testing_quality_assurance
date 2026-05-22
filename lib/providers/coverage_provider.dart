import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/coverage_analysis_service.dart';

/// Provider for coverage analysis, metrics calculation, and threshold monitoring
class CoverageProvider extends ChangeNotifier {
  CoverageProvider({
    CoverageAnalysisService? coverageAnalysisService,
    double threshold = 80.0,
  }) : _coverageAnalysisService = coverageAnalysisService ?? CoverageAnalysisService(),
       _threshold = threshold,
       _currentReport = null,
       _isAnalyzing = false,
       _realtimeMetrics = null,
       _coverageHistory = [];

  final CoverageAnalysisService _coverageAnalysisService;
  double _threshold;
  CoverageReport? _currentReport;
  bool _isAnalyzing;
  CoverageMetrics? _realtimeMetrics;
  final List<CoverageReport> _coverageHistory;
  StreamSubscription<CoverageMetrics>? _metricsSubscription;

  // Getters
  double get threshold => _threshold;
  CoverageReport? get currentReport => _currentReport;
  bool get isAnalyzing => _isAnalyzing;
  CoverageMetrics? get realtimeMetrics => _realtimeMetrics;
  List<CoverageReport> get coverageHistory => List.unmodifiable(_coverageHistory);
  bool get hasReport => _currentReport != null;
  bool get meetsThreshold => _currentReport?.meetsThreshold(_threshold) ?? false;
  double get currentCoverage => _currentReport?.overallCoverage ?? 0.0;
  int get totalFiles => _currentReport?.totalFiles ?? 0;
  int get filesAboveThreshold => _currentReport?.filesAboveThreshold ?? 0;
  int get filesBelowThreshold => _currentReport?.filesBelowThreshold.length ?? 0;
  List<UncoveredLine> get uncoveredLines => _currentReport?.uncoveredLines ?? [];

  /// Generates a new coverage report
  Future<void> generateCoverageReport() async {
    if (_isAnalyzing) return;

    _isAnalyzing = true;
    notifyListeners();

    try {
      // Start real-time metrics streaming
      _metricsSubscription = _coverageAnalysisService.getRealTimeMetrics().listen(
        (metrics) {
          _realtimeMetrics = metrics;
          notifyListeners();
        },
        onError: (Object error) {
          debugPrint('Coverage metrics streaming error: $error');
        },
      );

      // Generate the coverage report
      final report = await _coverageAnalysisService.analyzeCoverage();
      _currentReport = report;
      
      // Add to history
      _coverageHistory.add(report);
      if (_coverageHistory.length > 50) {
        _coverageHistory.removeAt(0); // Keep history manageable
      }

    } catch (error) {
      debugPrint('Coverage analysis failed: $error');
      rethrow;
    } finally {
      _isAnalyzing = false;
      await _metricsSubscription?.cancel();
      _metricsSubscription = null;
      notifyListeners();
    }
  }

  /// Updates the coverage threshold
  void setThreshold(double newThreshold) {
    if (newThreshold < 0.0 || newThreshold > 100.0) {
      throw ArgumentError('Threshold must be between 0.0 and 100.0');
    }
    
    _threshold = newThreshold;
    notifyListeners();
  }

  /// Gets files that don't meet the threshold
  List<FileCoverage> getFilesBelowThreshold() {
    return _currentReport?.filesBelowThreshold ?? [];
  }

  /// Gets coverage for a specific file
  FileCoverage? getFileCoverage(String filePath) {
    return _currentReport?.fileCoverage[filePath];
  }

  /// Gets uncovered lines for a specific file
  List<UncoveredLine> getUncoveredLinesForFile(String filePath) {
    return uncoveredLines.where((line) => line.filePath == filePath).toList();
  }

  /// Validates that coverage meets the specified threshold
  Future<bool> validateCoverageThreshold([double? customThreshold]) async {
    final targetThreshold = customThreshold ?? _threshold;
    return await _coverageAnalysisService.validateCoverageThreshold(targetThreshold);
  }

  /// Gets coverage trend over time (last N reports)
  List<double> getCoverageTrend([int limit = 10]) {
    final recentReports = _coverageHistory.reversed.take(limit).toList();
    return recentReports.map((report) => report.overallCoverage).toList();
  }

  /// Gets coverage improvement since last report
  double? getCoverageImprovement() {
    if (_coverageHistory.length < 2) return null;
    
    final current = _coverageHistory.last.overallCoverage;
    final previous = _coverageHistory[_coverageHistory.length - 2].overallCoverage;
    return current - previous;
  }

  /// Gets the worst performing files (lowest coverage)
  List<FileCoverage> getWorstPerformingFiles([int limit = 5]) {
    if (_currentReport == null) return [];
    
    final files = _currentReport!.fileCoverage.values.toList()
      ..sort((a, b) => a.coveragePercentage.compareTo(b.coveragePercentage));
    
    return files.take(limit).toList();
  }

  /// Gets the best performing files (highest coverage)
  List<FileCoverage> getBestPerformingFiles([int limit = 5]) {
    if (_currentReport == null) return [];
    
    final files = _currentReport!.fileCoverage.values.toList()
      ..sort((a, b) => b.coveragePercentage.compareTo(a.coveragePercentage));
    
    return files.take(limit).toList();
  }

  /// Gets coverage statistics summary
  Map<String, dynamic> getCoverageStatistics() {
    if (_currentReport == null) {
      return {
        'overallCoverage': 0.0,
        'threshold': _threshold,
        'meetsThreshold': false,
        'totalFiles': 0,
        'filesAboveThreshold': 0,
        'filesBelowThreshold': 0,
        'uncoveredLines': 0,
        'hasReport': false,
      };
    }

    return {
      'overallCoverage': _currentReport!.overallCoverage,
      'threshold': _threshold,
      'meetsThreshold': meetsThreshold,
      'totalFiles': totalFiles,
      'filesAboveThreshold': filesAboveThreshold,
      'filesBelowThreshold': filesBelowThreshold,
      'uncoveredLines': uncoveredLines.length,
      'hasReport': true,
      'generatedAt': _currentReport!.generatedAt.toIso8601String(),
      'lineCoverage': _currentReport!.metrics.lineCoverage,
      'branchCoverage': _currentReport!.metrics.branchCoverage,
      'functionCoverage': _currentReport!.metrics.functionCoverage,
    };
  }

  /// Exports coverage report in different formats
  Future<String> exportReport(String format) async {
    if (_currentReport == null) {
      throw StateError('No coverage report available to export');
    }

    switch (format.toLowerCase()) {
      case 'json':
        return _exportAsJson();
      case 'csv':
        return _exportAsCsv();
      case 'html':
        return await _exportAsHtml();
      default:
        throw ArgumentError('Unsupported export format: $format');
    }
  }

  /// Clears the current coverage report
  void clearReport() {
    _currentReport = null;
    _realtimeMetrics = null;
    notifyListeners();
  }

  /// Clears coverage history
  void clearHistory() {
    _coverageHistory.clear();
    notifyListeners();
  }

  /// Refreshes the current coverage report
  Future<void> refreshReport() async {
    await generateCoverageReport();
  }

  /// Checks if coverage has improved since last report
  bool hasCoverageImproved() {
    final improvement = getCoverageImprovement();
    return improvement != null && improvement > 0;
  }

  /// Gets files that need attention (below threshold or many uncovered lines)
  List<FileCoverage> getFilesNeedingAttention() {
    if (_currentReport == null) return [];
    
    return _currentReport!.fileCoverage.values
      .where((file) => 
        !file.meetsThreshold(_threshold) || 
        file.uncoveredLineNumbers.length > 10)
      .toList()
      ..sort((a, b) => a.coveragePercentage.compareTo(b.coveragePercentage));
  }

  String _exportAsJson() {
    // Implementation would convert report to JSON string
    return 'JSON export not implemented yet';
  }

  String _exportAsCsv() {
    // Implementation would convert report to CSV string
    return 'CSV export not implemented yet';
  }

  Future<String> _exportAsHtml() async {
    // Implementation would generate HTML report
    return 'HTML export not implemented yet';
  }

  /// Validates the current coverage state
  bool validateCoverageState() {
    if (_isAnalyzing && _currentReport != null) return false;
    if (_threshold < 0.0 || _threshold > 100.0) return false;
    return true;
  }

  @override
  void dispose() {
    _metricsSubscription?.cancel();
    super.dispose();
  }

  @override
  String toString() => 'CoverageProvider('
    'threshold: ${_threshold.toStringAsFixed(1)}%, '
    'currentCoverage: ${currentCoverage.toStringAsFixed(1)}%, '
    'meetsThreshold: $meetsThreshold, '
    'totalFiles: $totalFiles, '
    'isAnalyzing: $_isAnalyzing'
    ')';
}