import 'dart:async';
import 'package:flutter/material.dart';
import '../models/models.dart';

/// Provider for coordinating UI animations, performance monitoring, and fallback handling
class AnimationProvider extends ChangeNotifier {
  AnimationProvider({
    bool performanceOptimized = true,
    double targetFrameRate = 60.0,
  }) : _performanceOptimized = performanceOptimized,
       _targetFrameRate = targetFrameRate,
       _activeAnimations = {},
       _animationConfigs = {},
       _performanceMetrics = {},
       _isMonitoring = false;

  bool _performanceOptimized;
  final double _targetFrameRate;
  final Map<String, AnimationController> _activeAnimations;
  final Map<String, AnimationConfig> _animationConfigs;
  final Map<String, double> _performanceMetrics;
  bool _isMonitoring;
  Timer? _performanceTimer;

  // Getters
  bool get performanceOptimized => _performanceOptimized;
  double get targetFrameRate => _targetFrameRate;
  Map<String, AnimationController> get activeAnimations => Map.unmodifiable(_activeAnimations);
  Map<String, AnimationConfig> get animationConfigs => Map.unmodifiable(_animationConfigs);
  Map<String, double> get performanceMetrics => Map.unmodifiable(_performanceMetrics);
  bool get isMonitoring => _isMonitoring;
  int get activeAnimationCount => _activeAnimations.length;
  bool get hasActiveAnimations => _activeAnimations.isNotEmpty;

  /// Registers an animation controller with a unique identifier
  void registerAnimation(String id, AnimationController controller, [AnimationConfig? config]) {
    _activeAnimations[id] = controller;
    
    if (config != null) {
      _animationConfigs[id] = config;
    }

    // Add performance monitoring if enabled
    if (_performanceOptimized) {
      _addPerformanceMonitoring(id, controller);
    }

    // Add disposal listener
    controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed || status == AnimationStatus.completed) {
        _updateAnimationMetrics(id, controller);
      }
    });

    notifyListeners();
  }

  /// Unregisters an animation controller
  void unregisterAnimation(String id) {
    final controller = _activeAnimations.remove(id);
    _animationConfigs.remove(id);
    
    if (controller != null) {
      _performanceMetrics.remove('${id}_frame_rate');
      _performanceMetrics.remove('${id}_duration');
    }
    
    notifyListeners();
  }

  /// Creates and registers a new animation controller
  AnimationController createAnimationController({
    required String id,
    required TickerProvider vsync,
    AnimationConfig? config,
  }) {
    final duration = config?.duration ?? const Duration(milliseconds: 300);
    final controller = AnimationController(
      duration: duration,
      reverseDuration: config?.effectiveReverseDuration,
      vsync: vsync,
    );

    registerAnimation(id, controller, config);
    return controller;
  }

  /// Starts an animation by ID
  Future<void> startAnimation(String id, {bool reverse = false}) async {
    final controller = _activeAnimations[id];
    if (controller == null) return;

    final config = _animationConfigs[id];
    
    // Apply delay if configured
    if (config?.delay != null && config!.delay > Duration.zero) {
      await Future<void>.delayed(config.delay);
    }

    if (reverse) {
      await controller.reverse();
    } else {
      await controller.forward();
    }

    // Handle repeat configuration
    if (config != null && config.repeat == true) {
      _handleRepeatAnimation(id, controller, config);
    }
  }

  /// Stops an animation by ID
  void stopAnimation(String id) {
    final controller = _activeAnimations[id];
    controller?.stop();
  }

  /// Resets an animation by ID
  void resetAnimation(String id) {
    final controller = _activeAnimations[id];
    controller?.reset();
  }

  /// Disposes an animation by ID
  void disposeAnimation(String id) {
    final controller = _activeAnimations[id];
    if (controller != null) {
      controller.dispose();
      unregisterAnimation(id);
    }
  }

  /// Gets an animation controller by ID
  AnimationController? getAnimationController(String id) {
    return _activeAnimations[id];
  }

  /// Gets an animation config by ID
  AnimationConfig? getAnimationConfig(String id) {
    return _animationConfigs[id];
  }

  /// Creates a fade animation
  Animation<double> createFadeAnimation(String id, AnimationController controller) {
    final config = _animationConfigs[id] ?? AnimationConfig.fadeIn;
    return config.createFadeAnimation(controller);
  }

  /// Creates a scale animation
  Animation<double> createScaleAnimation(String id, AnimationController controller) {
    final config = _animationConfigs[id] ?? AnimationConfig.scaleUp;
    return config.createScaleAnimation(controller);
  }

  /// Creates a slide animation
  Animation<Offset> createSlideAnimation(String id, AnimationController controller) {
    final config = _animationConfigs[id] ?? AnimationConfig.slideUp;
    return config.createSlideAnimation(controller);
  }

  /// Creates a rotation animation
  Animation<double> createRotationAnimation(String id, AnimationController controller) {
    final config = _animationConfigs[id] ?? AnimationConfig.rotate360;
    return config.createRotationAnimation(controller);
  }

  /// Starts performance monitoring
  void startPerformanceMonitoring() {
    if (_isMonitoring) return;

    _isMonitoring = true;
    _performanceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updatePerformanceMetrics();
    });
    
    notifyListeners();
  }

  /// Stops performance monitoring
  void stopPerformanceMonitoring() {
    if (!_isMonitoring) return;

    _isMonitoring = false;
    _performanceTimer?.cancel();
    _performanceTimer = null;
    
    notifyListeners();
  }

  /// Gets performance metric by key
  double? getPerformanceMetric(String key) {
    return _performanceMetrics[key];
  }

  /// Gets average frame rate across all animations
  double getAverageFrameRate() {
    final frameRateMetrics = _performanceMetrics.entries
      .where((entry) => entry.key.endsWith('_frame_rate'))
      .map((entry) => entry.value);
    
    if (frameRateMetrics.isEmpty) return 0.0;
    
    return frameRateMetrics.reduce((a, b) => a + b) / frameRateMetrics.length;
  }

  /// Checks if performance is acceptable
  bool isPerformanceAcceptable() {
    final avgFrameRate = getAverageFrameRate();
    return avgFrameRate >= (_targetFrameRate * 0.9); // 90% of target
  }

  /// Enables or disables performance optimization
  void setPerformanceOptimized(bool enabled) {
    _performanceOptimized = enabled;
    
    if (enabled) {
      startPerformanceMonitoring();
    } else {
      stopPerformanceMonitoring();
    }
    
    notifyListeners();
  }

  /// Pauses all active animations
  void pauseAllAnimations() {
    for (final controller in _activeAnimations.values) {
      controller.stop();
    }
  }

  /// Resumes all paused animations
  void resumeAllAnimations() {
    for (final entry in _activeAnimations.entries) {
      final controller = entry.value;
      // ignore unused config variable
      if (controller.status == AnimationStatus.forward) {
        controller.forward();
      } else if (controller.status == AnimationStatus.reverse) {
        controller.reverse();
      }
    }
  }

  /// Disposes all animations
  void disposeAllAnimations() {
    final animationIds = _activeAnimations.keys.toList();
    for (final id in animationIds) {
      disposeAnimation(id);
    }
  }

  /// Gets animation status by ID
  AnimationStatus? getAnimationStatus(String id) {
    return _activeAnimations[id]?.status;
  }

  /// Checks if an animation is running
  bool isAnimationRunning(String id) {
    final status = getAnimationStatus(id);
    return status == AnimationStatus.forward || status == AnimationStatus.reverse;
  }

  /// Gets performance summary
  Map<String, dynamic> getPerformanceSummary() {
    return {
      'activeAnimations': activeAnimationCount,
      'averageFrameRate': getAverageFrameRate(),
      'targetFrameRate': _targetFrameRate,
      'performanceAcceptable': isPerformanceAcceptable(),
      'performanceOptimized': _performanceOptimized,
      'isMonitoring': _isMonitoring,
      'metrics': Map<String, double>.from(_performanceMetrics),
    };
  }

  void _addPerformanceMonitoring(String id, AnimationController controller) {
    // This would typically involve frame rate monitoring
    // For now, we'll simulate performance metrics
    _performanceMetrics['${id}_frame_rate'] = _targetFrameRate;
  }

  void _updateAnimationMetrics(String id, AnimationController controller) {
    final duration = controller.duration?.inMilliseconds ?? 0;
    _performanceMetrics['${id}_duration'] = duration.toDouble();
  }

  void _updatePerformanceMetrics() {
    // Update real-time performance metrics
    // This would typically measure actual frame rates
    for (final id in _activeAnimations.keys) {
      if (isAnimationRunning(id)) {
        // Simulate frame rate measurement
        final baseFrameRate = _targetFrameRate;
        final variation = (DateTime.now().millisecond % 10) - 5; // ±5 fps variation
        _performanceMetrics['${id}_frame_rate'] = baseFrameRate + variation;
      }
    }
  }

  void _handleRepeatAnimation(String id, AnimationController controller, AnimationConfig config) {
    if (!config.repeat) return;

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (config.autoReverse) {
          controller.reverse();
        } else {
          controller.forward(from: 0.0);
        }
      } else if (status == AnimationStatus.dismissed && config.autoReverse) {
        controller.forward();
      }
    });
  }

  /// Validates the current animation state
  bool validateAnimationState() {
    // Check for disposed controllers by testing status access
    for (final entry in _activeAnimations.entries) {
      try {
        // ignore: unnecessary_null_comparison
        entry.value.status;
      } catch (_) {
        return false;
      }
    }
    
    // Check performance monitoring state consistency
    if (_isMonitoring && _performanceTimer == null) return false;
    if (!_isMonitoring && _performanceTimer != null) return false;
    
    return true;
  }

  @override
  void dispose() {
    stopPerformanceMonitoring();
    disposeAllAnimations();
    super.dispose();
  }

  @override
  String toString() => 'AnimationProvider('
    'activeAnimations: $activeAnimationCount, '
    'performanceOptimized: $_performanceOptimized, '
    'averageFrameRate: ${getAverageFrameRate().toStringAsFixed(1)}fps, '
    'isMonitoring: $_isMonitoring'
    ')';
}