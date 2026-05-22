import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

/// Defines the type of animation to be performed
enum AnimationType {
  fade,
  scale,
  slide,
  rotate,
  custom;

  /// Returns a human-readable string representation
  String get displayName {
    switch (this) {
      case AnimationType.fade:
        return 'Fade';
      case AnimationType.scale:
        return 'Scale';
      case AnimationType.slide:
        return 'Slide';
      case AnimationType.rotate:
        return 'Rotate';
      case AnimationType.custom:
        return 'Custom';
    }
  }
}

/// Defines the direction for slide animations
enum SlideDirection {
  up,
  down,
  left,
  right;

  /// Returns the offset for the slide direction
  Offset get offset {
    switch (this) {
      case SlideDirection.up:
        return const Offset(0, -1);
      case SlideDirection.down:
        return const Offset(0, 1);
      case SlideDirection.left:
        return const Offset(-1, 0);
      case SlideDirection.right:
        return const Offset(1, 0);
    }
  }
}

/// Configuration class for animations with performance optimization
@immutable
class AnimationConfig {
  const AnimationConfig({
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOut,
    this.beginValue = 0.0,
    this.endValue = 1.0,
    required this.type,
    this.slideDirection = SlideDirection.up,
    this.rotationAngle = 0.0,
    this.scaleBegin = 0.0,
    this.scaleEnd = 1.0,
    this.fadeBegin = 0.0,
    this.fadeEnd = 1.0,
    this.reverseDuration,
    this.delay = Duration.zero,
    this.repeat = false,
    this.autoReverse = false,
    this.performanceOptimized = true,
  }) : assert(beginValue >= 0.0 && beginValue <= 1.0, 'beginValue must be between 0.0 and 1.0'),
       assert(endValue >= 0.0 && endValue <= 1.0, 'endValue must be between 0.0 and 1.0'),
       assert(scaleBegin >= 0.0, 'scaleBegin must be non-negative'),
       assert(scaleEnd >= 0.0, 'scaleEnd must be non-negative'),
       assert(fadeBegin >= 0.0 && fadeBegin <= 1.0, 'fadeBegin must be between 0.0 and 1.0'),
       assert(fadeEnd >= 0.0 && fadeEnd <= 1.0, 'fadeEnd must be between 0.0 and 1.0');

  final Duration duration;
  final Curve curve;
  final double beginValue;
  final double endValue;
  final AnimationType type;
  final SlideDirection slideDirection;
  final double rotationAngle;
  final double scaleBegin;
  final double scaleEnd;
  final double fadeBegin;
  final double fadeEnd;
  final Duration? reverseDuration;
  final Duration delay;
  final bool repeat;
  final bool autoReverse;
  final bool performanceOptimized;

  /// Creates an AnimationConfig from JSON
  factory AnimationConfig.fromJson(Map<String, dynamic> json) {
    if (json case {
      'type': String typeStr,
    }) {
      // Parse animation type
      final type = AnimationType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => throw FormatException('Invalid AnimationType: $typeStr'),
      );

      // Parse curve
      final curveStr = json['curve'] as String? ?? 'easeInOut';
      final curve = _parseCurve(curveStr);

      // Parse slide direction
      final slideDirectionStr = json['slideDirection'] as String? ?? 'up';
      final slideDirection = SlideDirection.values.firstWhere(
        (e) => e.name == slideDirectionStr,
        orElse: () => SlideDirection.up,
      );

      return AnimationConfig(
        duration: Duration(milliseconds: json['duration'] as int? ?? 300),
        curve: curve,
        beginValue: (json['beginValue'] as num?)?.toDouble() ?? 0.0,
        endValue: (json['endValue'] as num?)?.toDouble() ?? 1.0,
        type: type,
        slideDirection: slideDirection,
        rotationAngle: (json['rotationAngle'] as num?)?.toDouble() ?? 0.0,
        scaleBegin: (json['scaleBegin'] as num?)?.toDouble() ?? 0.0,
        scaleEnd: (json['scaleEnd'] as num?)?.toDouble() ?? 1.0,
        fadeBegin: (json['fadeBegin'] as num?)?.toDouble() ?? 0.0,
        fadeEnd: (json['fadeEnd'] as num?)?.toDouble() ?? 1.0,
        reverseDuration: json['reverseDuration'] != null 
          ? Duration(milliseconds: json['reverseDuration'] as int)
          : null,
        delay: Duration(milliseconds: json['delay'] as int? ?? 0),
        repeat: json['repeat'] as bool? ?? false,
        autoReverse: json['autoReverse'] as bool? ?? false,
        performanceOptimized: json['performanceOptimized'] as bool? ?? true,
      );
    }
    throw FormatException('Invalid AnimationConfig JSON: missing required fields');
  }

  /// Converts the AnimationConfig to JSON
  Map<String, dynamic> toJson() => {
    'duration': duration.inMilliseconds,
    'curve': _curveToString(curve),
    'beginValue': beginValue,
    'endValue': endValue,
    'type': type.name,
    'slideDirection': slideDirection.name,
    'rotationAngle': rotationAngle,
    'scaleBegin': scaleBegin,
    'scaleEnd': scaleEnd,
    'fadeBegin': fadeBegin,
    'fadeEnd': fadeEnd,
    if (reverseDuration != null) 'reverseDuration': reverseDuration!.inMilliseconds,
    'delay': delay.inMilliseconds,
    'repeat': repeat,
    'autoReverse': autoReverse,
    'performanceOptimized': performanceOptimized,
  };

  /// Creates a copy with optional parameter overrides
  AnimationConfig copyWith({
    Duration? duration,
    Curve? curve,
    double? beginValue,
    double? endValue,
    AnimationType? type,
    SlideDirection? slideDirection,
    double? rotationAngle,
    double? scaleBegin,
    double? scaleEnd,
    double? fadeBegin,
    double? fadeEnd,
    Duration? reverseDuration,
    Duration? delay,
    bool? repeat,
    bool? autoReverse,
    bool? performanceOptimized,
  }) => AnimationConfig(
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    beginValue: beginValue ?? this.beginValue,
    endValue: endValue ?? this.endValue,
    type: type ?? this.type,
    slideDirection: slideDirection ?? this.slideDirection,
    rotationAngle: rotationAngle ?? this.rotationAngle,
    scaleBegin: scaleBegin ?? this.scaleBegin,
    scaleEnd: scaleEnd ?? this.scaleEnd,
    fadeBegin: fadeBegin ?? this.fadeBegin,
    fadeEnd: fadeEnd ?? this.fadeEnd,
    reverseDuration: reverseDuration ?? this.reverseDuration,
    delay: delay ?? this.delay,
    repeat: repeat ?? this.repeat,
    autoReverse: autoReverse ?? this.autoReverse,
    performanceOptimized: performanceOptimized ?? this.performanceOptimized,
  );

  /// Creates an Animation from this configuration
  Animation<double> createAnimation(AnimationController controller) {
    final animation = Tween<double>(
      begin: beginValue,
      end: endValue,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
      reverseCurve: curve.flipped,
    ));

    return animation;
  }

  /// Creates a slide animation from this configuration
  Animation<Offset> createSlideAnimation(AnimationController controller) {
    return Tween<Offset>(
      begin: slideDirection.offset,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  /// Creates a scale animation from this configuration
  Animation<double> createScaleAnimation(AnimationController controller) {
    return Tween<double>(
      begin: scaleBegin,
      end: scaleEnd,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  /// Creates a fade animation from this configuration
  Animation<double> createFadeAnimation(AnimationController controller) {
    return Tween<double>(
      begin: fadeBegin,
      end: fadeEnd,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  /// Creates a rotation animation from this configuration
  Animation<double> createRotationAnimation(AnimationController controller) {
    return Tween<double>(
      begin: 0.0,
      end: rotationAngle,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  /// Returns true if this is a performance-optimized configuration
  bool get isPerformanceOptimized => performanceOptimized && duration.inMilliseconds <= 500;

  /// Returns the effective reverse duration
  Duration get effectiveReverseDuration => reverseDuration ?? duration;

  /// Predefined animation configurations for common use cases
  static const AnimationConfig fadeIn = AnimationConfig(
    type: AnimationType.fade,
    fadeBegin: 0.0,
    fadeEnd: 1.0,
    duration: Duration(milliseconds: 300),
  );

  static const AnimationConfig fadeOut = AnimationConfig(
    type: AnimationType.fade,
    fadeBegin: 1.0,
    fadeEnd: 0.0,
    duration: Duration(milliseconds: 300),
  );

  static const AnimationConfig scaleUp = AnimationConfig(
    type: AnimationType.scale,
    scaleBegin: 0.0,
    scaleEnd: 1.0,
    duration: Duration(milliseconds: 300),
    curve: Curves.elasticOut,
  );

  static const AnimationConfig slideUp = AnimationConfig(
    type: AnimationType.slide,
    slideDirection: SlideDirection.up,
    duration: Duration(milliseconds: 300),
  );

  static const AnimationConfig slideDown = AnimationConfig(
    type: AnimationType.slide,
    slideDirection: SlideDirection.down,
    duration: Duration(milliseconds: 300),
  );

  static const AnimationConfig slideLeft = AnimationConfig(
    type: AnimationType.slide,
    slideDirection: SlideDirection.left,
    duration: Duration(milliseconds: 300),
  );

  static const AnimationConfig slideRight = AnimationConfig(
    type: AnimationType.slide,
    slideDirection: SlideDirection.right,
    duration: Duration(milliseconds: 300),
  );

  static const AnimationConfig rotate360 = AnimationConfig(
    type: AnimationType.rotate,
    rotationAngle: 6.28318, // 2 * pi radians = 360 degrees
    duration: Duration(milliseconds: 1000),
  );

  /// Helper method to parse curve from string
  static Curve _parseCurve(String curveStr) {
    switch (curveStr) {
      case 'linear':
        return Curves.linear;
      case 'easeIn':
        return Curves.easeIn;
      case 'easeOut':
        return Curves.easeOut;
      case 'easeInOut':
        return Curves.easeInOut;
      case 'bounceIn':
        return Curves.bounceIn;
      case 'bounceOut':
        return Curves.bounceOut;
      case 'bounceInOut':
        return Curves.bounceInOut;
      case 'elasticIn':
        return Curves.elasticIn;
      case 'elasticOut':
        return Curves.elasticOut;
      case 'elasticInOut':
        return Curves.elasticInOut;
      default:
        return Curves.easeInOut;
    }
  }

  /// Helper method to convert curve to string
  static String _curveToString(Curve curve) {
    if (curve == Curves.linear) return 'linear';
    if (curve == Curves.easeIn) return 'easeIn';
    if (curve == Curves.easeOut) return 'easeOut';
    if (curve == Curves.easeInOut) return 'easeInOut';
    if (curve == Curves.bounceIn) return 'bounceIn';
    if (curve == Curves.bounceOut) return 'bounceOut';
    if (curve == Curves.bounceInOut) return 'bounceInOut';
    if (curve == Curves.elasticIn) return 'elasticIn';
    if (curve == Curves.elasticOut) return 'elasticOut';
    if (curve == Curves.elasticInOut) return 'elasticInOut';
    return 'easeInOut';
  }

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is AnimationConfig &&
    runtimeType == other.runtimeType &&
    duration == other.duration &&
    curve == other.curve &&
    beginValue == other.beginValue &&
    endValue == other.endValue &&
    type == other.type &&
    slideDirection == other.slideDirection &&
    rotationAngle == other.rotationAngle &&
    scaleBegin == other.scaleBegin &&
    scaleEnd == other.scaleEnd &&
    fadeBegin == other.fadeBegin &&
    fadeEnd == other.fadeEnd &&
    reverseDuration == other.reverseDuration &&
    delay == other.delay &&
    repeat == other.repeat &&
    autoReverse == other.autoReverse &&
    performanceOptimized == other.performanceOptimized;

  @override
  int get hashCode => Object.hash(
    duration,
    curve,
    beginValue,
    endValue,
    type,
    slideDirection,
    rotationAngle,
    scaleBegin,
    scaleEnd,
    fadeBegin,
    fadeEnd,
    reverseDuration,
    delay,
    repeat,
    autoReverse,
    performanceOptimized,
  );

  @override
  String toString() => 'AnimationConfig('
    'type: ${type.displayName}, '
    'duration: ${duration.inMilliseconds}ms, '
    'curve: ${_curveToString(curve)}'
    '${delay != Duration.zero ? ', delay: ${delay.inMilliseconds}ms' : ''}'
    '${repeat ? ', repeat: true' : ''}'
    '${autoReverse ? ', autoReverse: true' : ''}'
    ')';
}