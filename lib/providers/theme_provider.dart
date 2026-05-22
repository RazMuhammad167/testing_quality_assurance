import 'package:flutter/material.dart';

/// Provider for dynamic theming and accessibility support
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({
    ThemeMode initialThemeMode = ThemeMode.system,
    bool highContrast = false,
    double textScaleFactor = 1.0,
    bool reduceAnimations = false,
  }) : _themeMode = initialThemeMode,
       _highContrast = highContrast,
       _textScaleFactor = textScaleFactor,
       _reduceAnimations = reduceAnimations,
       _customColors = {};

  ThemeMode _themeMode;
  bool _highContrast;
  double _textScaleFactor;
  bool _reduceAnimations;
  final Map<String, Color> _customColors;

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get highContrast => _highContrast;
  double get textScaleFactor => _textScaleFactor;
  bool get reduceAnimations => _reduceAnimations;
  Map<String, Color> get customColors => Map.unmodifiable(_customColors);
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLightMode => _themeMode == ThemeMode.light;
  bool get isSystemMode => _themeMode == ThemeMode.system;

  /// Sets the theme mode
  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  /// Toggles between light and dark mode
  void toggleTheme() {
    switch (_themeMode) {
      case ThemeMode.light:
        setThemeMode(ThemeMode.dark);
        break;
      case ThemeMode.dark:
        setThemeMode(ThemeMode.light);
        break;
      case ThemeMode.system:
        // When in system mode, toggle to the opposite of current system setting
        final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
        setThemeMode(brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
        break;
    }
  }

  /// Sets high contrast mode
  void setHighContrast(bool enabled) {
    if (_highContrast != enabled) {
      _highContrast = enabled;
      notifyListeners();
    }
  }

  /// Sets text scale factor for accessibility
  void setTextScaleFactor(double factor) {
    if (factor < 0.5 || factor > 3.0) {
      throw ArgumentError('Text scale factor must be between 0.5 and 3.0');
    }
    
    if (_textScaleFactor != factor) {
      _textScaleFactor = factor;
      notifyListeners();
    }
  }

  /// Sets reduced animations for accessibility
  void setReduceAnimations(bool enabled) {
    if (_reduceAnimations != enabled) {
      _reduceAnimations = enabled;
      notifyListeners();
    }
  }

  /// Sets a custom color
  void setCustomColor(String key, Color color) {
    _customColors[key] = color;
    notifyListeners();
  }

  /// Gets a custom color
  Color? getCustomColor(String key) {
    return _customColors[key];
  }

  /// Removes a custom color
  void removeCustomColor(String key) {
    if (_customColors.remove(key) != null) {
      notifyListeners();
    }
  }

  /// Clears all custom colors
  void clearCustomColors() {
    if (_customColors.isNotEmpty) {
      _customColors.clear();
      notifyListeners();
    }
  }

  /// Gets the light theme data
  ThemeData getLightTheme() {
    final baseTheme = ThemeData(
      colorScheme: _highContrast 
        ? const ColorScheme.highContrastLight()
        : ColorScheme.fromSeed(
            seedColor: _customColors['primary'] ?? Colors.blue,
            brightness: Brightness.light,
          ),
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );

    return _applyCustomizations(baseTheme);
  }

  /// Gets the dark theme data
  ThemeData getDarkTheme() {
    final baseTheme = ThemeData(
      colorScheme: _highContrast 
        ? const ColorScheme.highContrastDark()
        : ColorScheme.fromSeed(
            seedColor: _customColors['primary'] ?? Colors.blue,
            brightness: Brightness.dark,
          ),
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );

    return _applyCustomizations(baseTheme);
  }

  /// Applies custom theme modifications
  ThemeData _applyCustomizations(ThemeData baseTheme) {
    return baseTheme.copyWith(
      // Apply custom colors if available
      primaryColor: _customColors['primary'],
      
      // Accessibility customizations
      appBarTheme: baseTheme.appBarTheme.copyWith(
        centerTitle: true,
        elevation: _highContrast ? 4.0 : 0.0,
      ),
      
      // Button themes with accessibility considerations
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(88, 48), // Minimum touch target
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(88, 48), // Minimum touch target
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      
      // Card theme with proper contrast
      cardTheme: baseTheme.cardTheme.copyWith(
        elevation: _highContrast ? 8.0 : 1.0,
        margin: const EdgeInsets.all(8.0),
      ),
      
      // Input decoration theme
      inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
        border: _highContrast 
          ? const OutlineInputBorder(
              borderSide: BorderSide(width: 2.0),
            )
          : null,
      ),
      
      // Animation duration based on accessibility settings
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: _reduceAnimations 
              ? const FadeUpwardsPageTransitionsBuilder()
              : const CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Gets animation duration based on accessibility settings
  Duration getAnimationDuration(Duration defaultDuration) {
    if (_reduceAnimations) {
      return Duration(milliseconds: (defaultDuration.inMilliseconds * 0.5).round());
    }
    return defaultDuration;
  }

  /// Gets animation curve based on accessibility settings
  Curve getAnimationCurve(Curve defaultCurve) {
    if (_reduceAnimations) {
      return Curves.linear;
    }
    return defaultCurve;
  }

  /// Checks if the current theme is accessible
  bool isAccessible() {
    // Basic accessibility checks
    if (_textScaleFactor < 1.0 && !_highContrast) return false;
    if (_textScaleFactor > 2.0 && !_reduceAnimations) return false;
    return true;
  }

  /// Gets accessibility settings summary
  Map<String, dynamic> getAccessibilitySettings() {
    return {
      'highContrast': _highContrast,
      'textScaleFactor': _textScaleFactor,
      'reduceAnimations': _reduceAnimations,
      'isAccessible': isAccessible(),
      'themeMode': _themeMode.name,
    };
  }

  /// Applies accessibility preset
  void applyAccessibilityPreset(AccessibilityPreset preset) {
    switch (preset) {
      case AccessibilityPreset.none:
        _highContrast = false;
        _textScaleFactor = 1.0;
        _reduceAnimations = false;
        break;
      case AccessibilityPreset.lowVision:
        _highContrast = true;
        _textScaleFactor = 1.5;
        _reduceAnimations = false;
        break;
      case AccessibilityPreset.motorImpairment:
        _highContrast = false;
        _textScaleFactor = 1.2;
        _reduceAnimations = true;
        break;
      case AccessibilityPreset.full:
        _highContrast = true;
        _textScaleFactor = 1.8;
        _reduceAnimations = true;
        break;
    }
    notifyListeners();
  }

  /// Resets theme to defaults
  void resetToDefaults() {
    _themeMode = ThemeMode.system;
    _highContrast = false;
    _textScaleFactor = 1.0;
    _reduceAnimations = false;
    _customColors.clear();
    notifyListeners();
  }

  /// Validates theme configuration
  bool validateThemeConfiguration() {
    if (_textScaleFactor < 0.5 || _textScaleFactor > 3.0) return false;
    return true;
  }

  @override
  String toString() => 'ThemeProvider('
    'themeMode: ${_themeMode.name}, '
    'highContrast: $_highContrast, '
    'textScaleFactor: $_textScaleFactor, '
    'reduceAnimations: $_reduceAnimations, '
    'customColors: ${_customColors.length}'
    ')';
}

/// Predefined accessibility presets
enum AccessibilityPreset {
  none,
  lowVision,
  motorImpairment,
  full,
}

extension AccessibilityPresetExtension on AccessibilityPreset {
  String get displayName {
    switch (this) {
      case AccessibilityPreset.none:
        return 'Default';
      case AccessibilityPreset.lowVision:
        return 'Low Vision';
      case AccessibilityPreset.motorImpairment:
        return 'Motor Impairment';
      case AccessibilityPreset.full:
        return 'Full Accessibility';
    }
  }

  String get description {
    switch (this) {
      case AccessibilityPreset.none:
        return 'Standard theme settings';
      case AccessibilityPreset.lowVision:
        return 'High contrast and larger text';
      case AccessibilityPreset.motorImpairment:
        return 'Reduced animations and larger touch targets';
      case AccessibilityPreset.full:
        return 'All accessibility features enabled';
    }
  }
}