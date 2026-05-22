import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_quality_assurance/models/animation_config.dart';

void main() {
  group('AnimationType', () {
    test('should have correct display names', () {
      expect(AnimationType.fade.displayName, equals('Fade'));
      expect(AnimationType.scale.displayName, equals('Scale'));
      expect(AnimationType.slide.displayName, equals('Slide'));
      expect(AnimationType.rotate.displayName, equals('Rotate'));
      expect(AnimationType.custom.displayName, equals('Custom'));
    });
  });

  group('SlideDirection', () {
    test('should have correct offset values', () {
      expect(SlideDirection.up.offset, equals(const Offset(0, -1)));
      expect(SlideDirection.down.offset, equals(const Offset(0, 1)));
      expect(SlideDirection.left.offset, equals(const Offset(-1, 0)));
      expect(SlideDirection.right.offset, equals(const Offset(1, 0)));
    });
  });

  group('AnimationConfig', () {
    test('should create AnimationConfig with required parameters', () {
      const config = AnimationConfig(
        type: AnimationType.fade,
      );

      expect(config.type, equals(AnimationType.fade));
      expect(config.duration, equals(const Duration(milliseconds: 300)));
      expect(config.curve, equals(Curves.easeInOut));
      expect(config.beginValue, equals(0.0));
      expect(config.endValue, equals(1.0));
      expect(config.slideDirection, equals(SlideDirection.up));
      expect(config.rotationAngle, equals(0.0));
      expect(config.scaleBegin, equals(0.0));
      expect(config.scaleEnd, equals(1.0));
      expect(config.fadeBegin, equals(0.0));
      expect(config.fadeEnd, equals(1.0));
      expect(config.reverseDuration, isNull);
      expect(config.delay, equals(Duration.zero));
      expect(config.repeat, isFalse);
      expect(config.autoReverse, isFalse);
      expect(config.performanceOptimized, isTrue);
    });

    test('should create AnimationConfig with all parameters', () {
      const config = AnimationConfig(
        duration: Duration(milliseconds: 500),
        curve: Curves.bounceOut,
        beginValue: 0.2,
        endValue: 0.8,
        type: AnimationType.scale,
        slideDirection: SlideDirection.left,
        rotationAngle: 3.14159,
        scaleBegin: 0.5,
        scaleEnd: 1.5,
        fadeBegin: 0.1,
        fadeEnd: 0.9,
        reverseDuration: Duration(milliseconds: 200),
        delay: Duration(milliseconds: 100),
        repeat: true,
        autoReverse: true,
        performanceOptimized: false,
      );

      expect(config.duration, equals(const Duration(milliseconds: 500)));
      expect(config.curve, equals(Curves.bounceOut));
      expect(config.beginValue, equals(0.2));
      expect(config.endValue, equals(0.8));
      expect(config.type, equals(AnimationType.scale));
      expect(config.slideDirection, equals(SlideDirection.left));
      expect(config.rotationAngle, equals(3.14159));
      expect(config.scaleBegin, equals(0.5));
      expect(config.scaleEnd, equals(1.5));
      expect(config.fadeBegin, equals(0.1));
      expect(config.fadeEnd, equals(0.9));
      expect(config.reverseDuration, equals(const Duration(milliseconds: 200)));
      expect(config.delay, equals(const Duration(milliseconds: 100)));
      expect(config.repeat, isTrue);
      expect(config.autoReverse, isTrue);
      expect(config.performanceOptimized, isFalse);
    });

    test('should enforce value constraints', () {
      expect(
        () => AnimationConfig(
          type: AnimationType.fade,
          beginValue: -0.1, // Invalid: below 0.0
        ),
        throwsA(isA<AssertionError>()),
      );

      expect(
        () => AnimationConfig(
          type: AnimationType.fade,
          beginValue: 1.1, // Invalid: above 1.0
        ),
        throwsA(isA<AssertionError>()),
      );

      expect(
        () => AnimationConfig(
          type: AnimationType.scale,
          scaleBegin: -0.1, // Invalid: negative
        ),
        throwsA(isA<AssertionError>()),
      );

      expect(
        () => AnimationConfig(
          type: AnimationType.fade,
          fadeBegin: 1.1, // Invalid: above 1.0
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('should serialize to JSON correctly', () {
      const config = AnimationConfig(
        duration: Duration(milliseconds: 500),
        curve: Curves.bounceOut,
        beginValue: 0.2,
        endValue: 0.8,
        type: AnimationType.scale,
        slideDirection: SlideDirection.left,
        rotationAngle: 3.14159,
        scaleBegin: 0.5,
        scaleEnd: 1.5,
        fadeBegin: 0.1,
        fadeEnd: 0.9,
        reverseDuration: Duration(milliseconds: 200),
        delay: Duration(milliseconds: 100),
        repeat: true,
        autoReverse: true,
        performanceOptimized: false,
      );

      final json = config.toJson();

      expect(json['duration'], equals(500));
      expect(json['curve'], equals('bounceOut'));
      expect(json['beginValue'], equals(0.2));
      expect(json['endValue'], equals(0.8));
      expect(json['type'], equals('scale'));
      expect(json['slideDirection'], equals('left'));
      expect(json['rotationAngle'], equals(3.14159));
      expect(json['scaleBegin'], equals(0.5));
      expect(json['scaleEnd'], equals(1.5));
      expect(json['fadeBegin'], equals(0.1));
      expect(json['fadeEnd'], equals(0.9));
      expect(json['reverseDuration'], equals(200));
      expect(json['delay'], equals(100));
      expect(json['repeat'], isTrue);
      expect(json['autoReverse'], isTrue);
      expect(json['performanceOptimized'], isFalse);
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'duration': 500,
        'curve': 'bounceOut',
        'beginValue': 0.2,
        'endValue': 0.8,
        'type': 'scale',
        'slideDirection': 'left',
        'rotationAngle': 3.14159,
        'scaleBegin': 0.5,
        'scaleEnd': 1.5,
        'fadeBegin': 0.1,
        'fadeEnd': 0.9,
        'reverseDuration': 200,
        'delay': 100,
        'repeat': true,
        'autoReverse': true,
        'performanceOptimized': false,
      };

      final config = AnimationConfig.fromJson(json);

      expect(config.duration, equals(const Duration(milliseconds: 500)));
      expect(config.curve, equals(Curves.bounceOut));
      expect(config.beginValue, equals(0.2));
      expect(config.endValue, equals(0.8));
      expect(config.type, equals(AnimationType.scale));
      expect(config.slideDirection, equals(SlideDirection.left));
      expect(config.rotationAngle, equals(3.14159));
      expect(config.scaleBegin, equals(0.5));
      expect(config.scaleEnd, equals(1.5));
      expect(config.fadeBegin, equals(0.1));
      expect(config.fadeEnd, equals(0.9));
      expect(config.reverseDuration, equals(const Duration(milliseconds: 200)));
      expect(config.delay, equals(const Duration(milliseconds: 100)));
      expect(config.repeat, isTrue);
      expect(config.autoReverse, isTrue);
      expect(config.performanceOptimized, isFalse);
    });

    test('should handle minimal JSON correctly', () {
      final json = {
        'type': 'fade',
      };

      final config = AnimationConfig.fromJson(json);

      expect(config.type, equals(AnimationType.fade));
      expect(config.duration, equals(const Duration(milliseconds: 300)));
      expect(config.curve, equals(Curves.easeInOut));
      expect(config.beginValue, equals(0.0));
      expect(config.endValue, equals(1.0));
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => AnimationConfig.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => AnimationConfig.fromJson({'type': 'invalid_type'}),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      const original = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );

      final copy = original.copyWith(
        duration: const Duration(milliseconds: 500),
        type: AnimationType.scale,
        scaleBegin: 0.5,
      );

      expect(copy.duration, equals(const Duration(milliseconds: 500)));
      expect(copy.type, equals(AnimationType.scale));
      expect(copy.scaleBegin, equals(0.5));
      expect(copy.curve, equals(Curves.easeIn)); // Unchanged
      expect(copy.beginValue, equals(0.0)); // Unchanged
    });

    test('should create animations correctly', () {
      const config = AnimationConfig(
        type: AnimationType.fade,
        beginValue: 0.2,
        endValue: 0.8,
        curve: Curves.linear,
      );

      // Create a mock animation controller
      final controller = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: const TestVSync(),
      );

      final animation = config.createAnimation(controller);
      expect(animation, isA<Animation<double>>());

      final slideAnimation = config.createSlideAnimation(controller);
      expect(slideAnimation, isA<Animation<Offset>>());

      final scaleAnimation = config.createScaleAnimation(controller);
      expect(scaleAnimation, isA<Animation<double>>());

      final fadeAnimation = config.createFadeAnimation(controller);
      expect(fadeAnimation, isA<Animation<double>>());

      final rotationAnimation = config.createRotationAnimation(controller);
      expect(rotationAnimation, isA<Animation<double>>());

      controller.dispose();
    });

    test('should check performance optimization correctly', () {
      const fastConfig = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 200),
        performanceOptimized: true,
      );

      const slowConfig = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 1000),
        performanceOptimized: true,
      );

      const unoptimizedConfig = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 200),
        performanceOptimized: false,
      );

      expect(fastConfig.isPerformanceOptimized, isTrue);
      expect(slowConfig.isPerformanceOptimized, isFalse);
      expect(unoptimizedConfig.isPerformanceOptimized, isFalse);
    });

    test('should calculate effective reverse duration correctly', () {
      const configWithReverse = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 300),
        reverseDuration: Duration(milliseconds: 150),
      );

      const configWithoutReverse = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 300),
      );

      expect(configWithReverse.effectiveReverseDuration, 
             equals(const Duration(milliseconds: 150)));
      expect(configWithoutReverse.effectiveReverseDuration, 
             equals(const Duration(milliseconds: 300)));
    });

    test('should provide predefined configurations', () {
      expect(AnimationConfig.fadeIn.type, equals(AnimationType.fade));
      expect(AnimationConfig.fadeIn.fadeBegin, equals(0.0));
      expect(AnimationConfig.fadeIn.fadeEnd, equals(1.0));

      expect(AnimationConfig.fadeOut.type, equals(AnimationType.fade));
      expect(AnimationConfig.fadeOut.fadeBegin, equals(1.0));
      expect(AnimationConfig.fadeOut.fadeEnd, equals(0.0));

      expect(AnimationConfig.scaleUp.type, equals(AnimationType.scale));
      expect(AnimationConfig.scaleUp.scaleBegin, equals(0.0));
      expect(AnimationConfig.scaleUp.scaleEnd, equals(1.0));
      expect(AnimationConfig.scaleUp.curve, equals(Curves.elasticOut));

      expect(AnimationConfig.slideUp.type, equals(AnimationType.slide));
      expect(AnimationConfig.slideUp.slideDirection, equals(SlideDirection.up));

      expect(AnimationConfig.slideDown.type, equals(AnimationType.slide));
      expect(AnimationConfig.slideDown.slideDirection, equals(SlideDirection.down));

      expect(AnimationConfig.slideLeft.type, equals(AnimationType.slide));
      expect(AnimationConfig.slideLeft.slideDirection, equals(SlideDirection.left));

      expect(AnimationConfig.slideRight.type, equals(AnimationType.slide));
      expect(AnimationConfig.slideRight.slideDirection, equals(SlideDirection.right));

      expect(AnimationConfig.rotate360.type, equals(AnimationType.rotate));
      expect(AnimationConfig.rotate360.rotationAngle, closeTo(6.28318, 0.001));
      expect(AnimationConfig.rotate360.duration, equals(const Duration(milliseconds: 1000)));
    });

    test('should handle curve parsing correctly', () {
      final testCases = {
        'linear': Curves.linear,
        'easeIn': Curves.easeIn,
        'easeOut': Curves.easeOut,
        'easeInOut': Curves.easeInOut,
        'bounceIn': Curves.bounceIn,
        'bounceOut': Curves.bounceOut,
        'bounceInOut': Curves.bounceInOut,
        'elasticIn': Curves.elasticIn,
        'elasticOut': Curves.elasticOut,
        'elasticInOut': Curves.elasticInOut,
        'unknown': Curves.easeInOut, // Default fallback
      };

      for (final entry in testCases.entries) {
        final json = {
          'type': 'fade',
          'curve': entry.key,
        };

        final config = AnimationConfig.fromJson(json);
        expect(config.curve, equals(entry.value));
      }
    });

    test('should implement equality correctly', () {
      const config1 = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );

      const config2 = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );

      const config3 = AnimationConfig(
        type: AnimationType.scale,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );

      expect(config1, equals(config2));
      expect(config1.hashCode, equals(config2.hashCode));
      expect(config1, isNot(equals(config3)));
    });

    test('should have meaningful toString', () {
      const config = AnimationConfig(
        type: AnimationType.fade,
        duration: Duration(milliseconds: 500),
        curve: Curves.bounceOut,
        delay: Duration(milliseconds: 100),
        repeat: true,
        autoReverse: true,
      );

      final string = config.toString();
      expect(string, contains('AnimationConfig'));
      expect(string, contains('type: Fade'));
      expect(string, contains('duration: 500ms'));
      expect(string, contains('curve: bounceOut'));
      expect(string, contains('delay: 100ms'));
      expect(string, contains('repeat: true'));
      expect(string, contains('autoReverse: true'));
    });
  });
}

// Test helper class for AnimationController
class TestVSync implements TickerProvider {
  const TestVSync();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}