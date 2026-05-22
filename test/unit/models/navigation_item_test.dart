import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_quality_assurance/models/navigation_item.dart';

void main() {
  group('NavigationItem', () {
    test('should create NavigationItem with required parameters', () {
      const item = NavigationItem(
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        route: '/home',
      );

      expect(item.label, equals('Home'));
      expect(item.icon, equals(Icons.home_outlined));
      expect(item.activeIcon, equals(Icons.home));
      expect(item.route, equals('/home'));
      expect(item.badgeColor, isNull);
      expect(item.badgeCount, isNull);
      expect(item.badgeText, isNull);
      expect(item.tooltip, isNull);
      expect(item.isEnabled, isTrue);
      expect(item.semanticLabel, isNull);
      expect(item.onTap, isNull);
      expect(item.metadata, isEmpty);
    });

    test('should create NavigationItem with all parameters', () {
      void testCallback() {}

      final item = NavigationItem(
        label: 'Settings',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        route: '/settings',
        badgeColor: Colors.red,
        badgeCount: 5,
        badgeText: 'New',
        tooltip: 'Settings page',
        isEnabled: false,
        semanticLabel: 'Settings navigation',
        onTap: testCallback,
        metadata: {'priority': 'high'},
      );

      expect(item.label, equals('Settings'));
      expect(item.icon, equals(Icons.settings_outlined));
      expect(item.activeIcon, equals(Icons.settings));
      expect(item.route, equals('/settings'));
      expect(item.badgeColor, equals(Colors.red));
      expect(item.badgeCount, equals(5));
      expect(item.badgeText, equals('New'));
      expect(item.tooltip, equals('Settings page'));
      expect(item.isEnabled, isFalse);
      expect(item.semanticLabel, equals('Settings navigation'));
      expect(item.onTap, equals(testCallback));
      expect(item.metadata, equals({'priority': 'high'}));
    });

    test('should enforce badge count constraint', () {
      expect(
        () => NavigationItem(
          label: 'Test',
          icon: Icons.test_outlined,
          activeIcon: Icons.test,
          route: '/test',
          badgeCount: -1, // Invalid: negative
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('should serialize to JSON correctly', () {
      const item = NavigationItem(
        label: 'Profile',
        icon: Icons.person_outlined,
        activeIcon: Icons.person,
        route: '/profile',
        badgeColor: Colors.blue,
        badgeCount: 3,
        badgeText: 'Updates',
        tooltip: 'User profile',
        isEnabled: false,
        semanticLabel: 'Profile navigation',
        metadata: {'category': 'user'},
      );

      final json = item.toJson();

      expect(json['label'], equals('Profile'));
      expect(json['icon'], equals(Icons.person_outlined.codePoint));
      expect(json['activeIcon'], equals(Icons.person.codePoint));
      expect(json['route'], equals('/profile'));
      expect(json['badgeColor'], equals(Colors.blue.value));
      expect(json['badgeCount'], equals(3));
      expect(json['badgeText'], equals('Updates'));
      expect(json['tooltip'], equals('User profile'));
      expect(json['isEnabled'], isFalse);
      expect(json['semanticLabel'], equals('Profile navigation'));
      expect(json['metadata'], equals({'category': 'user'}));
    });

    test('should serialize minimal NavigationItem to JSON correctly', () {
      const item = NavigationItem(
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        route: '/home',
      );

      final json = item.toJson();

      expect(json['label'], equals('Home'));
      expect(json['icon'], equals(Icons.home_outlined.codePoint));
      expect(json['activeIcon'], equals(Icons.home.codePoint));
      expect(json['route'], equals('/home'));
      expect(json['isEnabled'], isTrue);
      expect(json['metadata'], isEmpty);
      expect(json.containsKey('badgeColor'), isFalse);
      expect(json.containsKey('badgeCount'), isFalse);
      expect(json.containsKey('badgeText'), isFalse);
      expect(json.containsKey('tooltip'), isFalse);
      expect(json.containsKey('semanticLabel'), isFalse);
    });

    test('should deserialize from JSON correctly', () {
      final json = {
        'label': 'Profile',
        'icon': Icons.person_outlined.codePoint,
        'activeIcon': Icons.person.codePoint,
        'route': '/profile',
        'badgeColor': Colors.blue.value,
        'badgeCount': 3,
        'badgeText': 'Updates',
        'tooltip': 'User profile',
        'isEnabled': false,
        'semanticLabel': 'Profile navigation',
        'metadata': {'category': 'user'},
      };

      final item = NavigationItem.fromJson(json);

      expect(item.label, equals('Profile'));
      expect(item.icon.codePoint, equals(Icons.person_outlined.codePoint));
      expect(item.activeIcon.codePoint, equals(Icons.person.codePoint));
      expect(item.route, equals('/profile'));
      expect(item.badgeColor, equals(Colors.blue));
      expect(item.badgeCount, equals(3));
      expect(item.badgeText, equals('Updates'));
      expect(item.tooltip, equals('User profile'));
      expect(item.isEnabled, isFalse);
      expect(item.semanticLabel, equals('Profile navigation'));
      expect(item.metadata, equals({'category': 'user'}));
    });

    test('should deserialize minimal JSON correctly', () {
      final json = {
        'label': 'Home',
        'icon': Icons.home_outlined.codePoint,
        'activeIcon': Icons.home.codePoint,
        'route': '/home',
      };

      final item = NavigationItem.fromJson(json);

      expect(item.label, equals('Home'));
      expect(item.icon.codePoint, equals(Icons.home_outlined.codePoint));
      expect(item.activeIcon.codePoint, equals(Icons.home.codePoint));
      expect(item.route, equals('/home'));
      expect(item.badgeColor, isNull);
      expect(item.badgeCount, isNull);
      expect(item.badgeText, isNull);
      expect(item.tooltip, isNull);
      expect(item.isEnabled, isTrue);
      expect(item.semanticLabel, isNull);
      expect(item.metadata, isEmpty);
    });

    test('should throw FormatException for invalid JSON', () {
      expect(
        () => NavigationItem.fromJson({'invalid': 'json'}),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => NavigationItem.fromJson({
          'label': 'Test',
          'icon': Icons.test.codePoint,
          // Missing activeIcon and route
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('should support copyWith method', () {
      const original = NavigationItem(
        label: 'Original',
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        route: '/original',
        badgeCount: 1,
      );

      final copy = original.copyWith(
        label: 'Updated',
        badgeCount: 5,
        badgeColor: Colors.red,
        tooltip: 'New tooltip',
      );

      expect(copy.label, equals('Updated'));
      expect(copy.badgeCount, equals(5));
      expect(copy.badgeColor, equals(Colors.red));
      expect(copy.tooltip, equals('New tooltip'));
      expect(copy.icon, equals(Icons.home_outlined)); // Unchanged
      expect(copy.route, equals('/original')); // Unchanged
    });

    test('should detect badge presence correctly', () {
      const itemWithCountBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
      );

      const itemWithTextBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeText: 'New',
      );

      const itemWithZeroBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 0,
      );

      const itemWithoutBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
      );

      expect(itemWithCountBadge.hasBadge, isTrue);
      expect(itemWithTextBadge.hasBadge, isTrue);
      expect(itemWithZeroBadge.hasBadge, isFalse);
      expect(itemWithoutBadge.hasBadge, isFalse);
    });

    test('should format badge display text correctly', () {
      const itemWithSmallCount = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
      );

      const itemWithLargeCount = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 150,
      );

      const itemWithTextBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeText: 'New',
      );

      const itemWithoutBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
      );

      expect(itemWithSmallCount.badgeDisplayText, equals('5'));
      expect(itemWithLargeCount.badgeDisplayText, equals('99+'));
      expect(itemWithTextBadge.badgeDisplayText, equals('New'));
      expect(itemWithoutBadge.badgeDisplayText, isNull);
    });

    test('should provide effective tooltip and semantic label', () {
      const itemWithTooltip = NavigationItem(
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        route: '/home',
        tooltip: 'Go to home page',
      );

      const itemWithSemanticLabel = NavigationItem(
        label: 'Settings',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        route: '/settings',
        semanticLabel: 'Application settings',
      );

      const itemWithoutExtras = NavigationItem(
        label: 'Profile',
        icon: Icons.person_outlined,
        activeIcon: Icons.person,
        route: '/profile',
      );

      expect(itemWithTooltip.effectiveTooltip, equals('Go to home page'));
      expect(itemWithSemanticLabel.effectiveSemanticLabel, equals('Application settings'));
      expect(itemWithoutExtras.effectiveTooltip, equals('Profile'));
      expect(itemWithoutExtras.effectiveSemanticLabel, equals('Profile'));
    });

    test('should detect notification status correctly', () {
      const enabledWithBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
        isEnabled: true,
      );

      const disabledWithBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
        isEnabled: false,
      );

      const enabledWithoutBadge = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        isEnabled: true,
      );

      expect(enabledWithBadge.hasNotification, isTrue);
      expect(disabledWithBadge.hasNotification, isFalse);
      expect(enabledWithoutBadge.hasNotification, isFalse);
    });

    test('should provide predefined navigation items', () {
      expect(NavigationItem.unitTesting.label, equals('Unit Tests'));
      expect(NavigationItem.unitTesting.route, equals('/unit-testing'));
      expect(NavigationItem.unitTesting.tooltip, equals('Unit Testing Demonstrations'));

      expect(NavigationItem.providerTesting.label, equals('Providers'));
      expect(NavigationItem.providerTesting.route, equals('/provider-testing'));
      expect(NavigationItem.providerTesting.tooltip, equals('Provider Testing with Mocks'));

      expect(NavigationItem.utilityTesting.label, equals('Utilities'));
      expect(NavigationItem.utilityTesting.route, equals('/utility-testing'));
      expect(NavigationItem.utilityTesting.tooltip, equals('Utility Function Testing'));

      expect(NavigationItem.coverageAnalysis.label, equals('Coverage'));
      expect(NavigationItem.coverageAnalysis.route, equals('/coverage-analysis'));
      expect(NavigationItem.coverageAnalysis.tooltip, equals('Coverage Analysis & Reports'));
    });

    test('should create item with badge using withBadge method', () {
      const original = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
      );

      final withCountBadge = original.withBadge(count: 5);
      final withTextBadge = original.withBadge(text: 'New');
      final withColorBadge = original.withBadge(count: 3, color: Colors.green);

      expect(withCountBadge.badgeCount, equals(5));
      expect(withCountBadge.badgeColor, equals(Colors.red)); // Default

      expect(withTextBadge.badgeText, equals('New'));
      expect(withTextBadge.badgeColor, equals(Colors.red)); // Default

      expect(withColorBadge.badgeCount, equals(3));
      expect(withColorBadge.badgeColor, equals(Colors.green));
    });

    test('should create disabled/enabled versions', () {
      const original = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        isEnabled: true,
      );

      final disabled = original.disabled();
      final enabled = disabled.enabled();

      expect(disabled.isEnabled, isFalse);
      expect(enabled.isEnabled, isTrue);
      expect(disabled.label, equals('Test')); // Other properties unchanged
      expect(enabled.label, equals('Test')); // Other properties unchanged
    });

    test('should manage metadata correctly', () {
      const original = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        metadata: {'priority': 'high'},
      );

      final withAdditionalMetadata = original.withMetadata({'category': 'user'});

      expect(withAdditionalMetadata.metadata, equals({
        'priority': 'high',
        'category': 'user',
      }));

      expect(original.getMetadata<String>('priority'), equals('high'));
      expect(original.getMetadata<String>('nonexistent'), isNull);
      expect(original.getMetadata<String>('nonexistent', 'default'), equals('default'));
      expect(original.getMetadata<int>('priority'), isNull); // Wrong type
    });

    test('should implement equality correctly', () {
      const item1 = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
      );

      const item2 = NavigationItem(
        label: 'Test',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
      );

      const item3 = NavigationItem(
        label: 'Different',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
      );

      expect(item1, equals(item2));
      expect(item1.hashCode, equals(item2.hashCode));
      expect(item1, isNot(equals(item3)));
    });

    test('should have meaningful toString', () {
      const item = NavigationItem(
        label: 'Test Item',
        icon: Icons.test_outlined,
        activeIcon: Icons.test,
        route: '/test',
        badgeCount: 5,
        isEnabled: false,
      );

      final string = item.toString();
      expect(string, contains('NavigationItem'));
      expect(string, contains('label: Test Item'));
      expect(string, contains('route: /test'));
      expect(string, contains('badge: 5'));
      expect(string, contains('disabled'));
    });
  });
}