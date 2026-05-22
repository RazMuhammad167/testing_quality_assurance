import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/providers.dart';
import 'screens/animated_splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_navigation_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Task 14.4: Firebase Crashlytics imports
// COMMENTED OUT: Uncomment after completing Firebase project setup.
// See pubspec.yaml for full setup instructions.
// ─────────────────────────────────────────────────────────────────────────────
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ─────────────────────────────────────────────────────────────────────────
  // Task 14.4: Initialize Firebase & Crashlytics
  // COMMENTED OUT: Uncomment after completing Firebase project setup.
  // ─────────────────────────────────────────────────────────────────────────
  // await Firebase.initializeApp();
  //
  // // Catch all Flutter framework errors and send to Crashlytics
  // FlutterError.onError = (FlutterErrorDetails details) {
  //   FlutterError.presentError(details);
  //   FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  // };
  //
  // // Catch all async/platform errors outside Flutter framework
  // PlatformDispatcher.instance.onError = (error, stack) {
  //   FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  //   return true;
  // };

  runApp(const TestingQualityAssuranceApp());
}

class TestingQualityAssuranceApp extends StatelessWidget {
  const TestingQualityAssuranceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => TestExecutionProvider()),
        ChangeNotifierProvider(create: (_) => CoverageProvider()),
        ChangeNotifierProvider(create: (_) => AnimationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Testing & Quality Assurance',
            theme: themeProvider.getLightTheme(),
            darkTheme: themeProvider.getDarkTheme(),
            themeMode: themeProvider.themeMode,
            home: const AppFlowController(),
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(themeProvider.textScaleFactor),
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}

class AppFlowController extends StatefulWidget {
  const AppFlowController({super.key});

  @override
  State<AppFlowController> createState() => _AppFlowControllerState();
}

class _AppFlowControllerState extends State<AppFlowController> {
  AppFlowState _currentState = AppFlowState.splash;

  @override
  Widget build(BuildContext context) {
    switch (_currentState) {
      case AppFlowState.splash:
        return AnimatedSplashScreen(
          onAnimationComplete: () {
            setState(() {
              _currentState = AppFlowState.onboarding;
            });
          },
        );
      
      case AppFlowState.onboarding:
        return OnboardingScreen(
          onComplete: () {
            setState(() {
              _currentState = AppFlowState.main;
            });
          },
        );
      
      case AppFlowState.main:
        return const MainNavigationScreen();
    }
  }
}

enum AppFlowState {
  splash,
  onboarding,
  main,
}