import 'package:mockito/annotations.dart';
import 'package:testing_quality_assurance/services/services.dart';

/// Mock generation configuration for all service dependencies
/// 
/// This file configures Mockito to generate mock objects for all service classes
/// used throughout the application. Run `flutter packages pub run build_runner build`
/// to generate the mock classes.

@GenerateMocks([
  TestExecutionService,
  CoverageAnalysisService,
])
void main() {
  // This file is used only for mock generation
  // The actual mock classes will be generated in mock_services.mocks.dart
}