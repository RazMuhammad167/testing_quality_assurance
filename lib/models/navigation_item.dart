import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// Represents a navigation item with badge support and routing information
@immutable
class NavigationItem {
  const NavigationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
    this.badgeColor,
    this.badgeCount,
    this.badgeText,
    this.tooltip,
    this.isEnabled = true,
    this.semanticLabel,
    this.onTap,
    this.metadata = const {},
  }) : assert(badgeCount == null || badgeCount >= 0, 'badgeCount must be non-negative');

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
  final Color? badgeColor;
  final int? badgeCount;
  final String? badgeText;
  final String? tooltip;
  final bool isEnabled;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final Map<String, dynamic> metadata;

  /// Creates a NavigationItem from JSON
  factory NavigationItem.fromJson(Map<String, dynamic> json) {
    if (json case {
      'label': String label,
      'icon': int iconCodePoint,
      'activeIcon': int activeIconCodePoint,
      'route': String route,
    }) {
      return NavigationItem(
        label: label,
        icon: IconData(iconCodePoint, fontFamily: 'MaterialIcons'),
        activeIcon: IconData(activeIconCodePoint, fontFamily: 'MaterialIcons'),
        route: route,
        badgeColor: json['badgeColor'] != null 
          ? Color(json['badgeColor'] as int)
          : null,
        badgeCount: json['badgeCount'] as int?,
        badgeText: json['badgeText'] as String?,
        tooltip: json['tooltip'] as String?,
        isEnabled: json['isEnabled'] as bool? ?? true,
        semanticLabel: json['semanticLabel'] as String?,
        metadata: (json['metadata'] as Map<String, dynamic>?) ?? {},
      );
    }
    throw FormatException('Invalid NavigationItem JSON: missing required fields');
  }

  /// Converts the NavigationItem to JSON
  Map<String, dynamic> toJson() => {
    'label': label,
    'icon': icon.codePoint,
    'activeIcon': activeIcon.codePoint,
    'route': route,
    if (badgeColor != null) 'badgeColor': badgeColor!.value,
    if (badgeCount != null) 'badgeCount': badgeCount,
    if (badgeText != null) 'badgeText': badgeText,
    if (tooltip != null) 'tooltip': tooltip,
    'isEnabled': isEnabled,
    if (semanticLabel != null) 'semanticLabel': semanticLabel,
    'metadata': metadata,
  };

  /// Creates a copy with optional parameter overrides
  NavigationItem copyWith({
    String? label,
    IconData? icon,
    IconData? activeIcon,
    String? route,
    Color? badgeColor,
    int? badgeCount,
    String? badgeText,
    String? tooltip,
    bool? isEnabled,
    String? semanticLabel,
    VoidCallback? onTap,
    Map<String, dynamic>? metadata,
  }) => NavigationItem(
    label: label ?? this.label,
    icon: icon ?? this.icon,
    activeIcon: activeIcon ?? this.activeIcon,
    route: route ?? this.route,
    badgeColor: badgeColor ?? this.badgeColor,
    badgeCount: badgeCount ?? this.badgeCount,
    badgeText: badgeText ?? this.badgeText,
    tooltip: tooltip ?? this.tooltip,
    isEnabled: isEnabled ?? this.isEnabled,
    semanticLabel: semanticLabel ?? this.semanticLabel,
    onTap: onTap ?? this.onTap,
    metadata: metadata ?? this.metadata,
  );

  /// Returns true if this item has a badge
  bool get hasBadge => badgeCount != null && badgeCount! > 0 || badgeText != null;

  /// Returns the badge display text
  String? get badgeDisplayText {
    if (badgeText != null) return badgeText;
    if (badgeCount != null && badgeCount! > 0) {
      return badgeCount! > 99 ? '99+' : badgeCount.toString();
    }
    return null;
  }

  /// Returns the effective tooltip text
  String get effectiveTooltip => tooltip ?? label;

  /// Returns the effective semantic label
  String get effectiveSemanticLabel => semanticLabel ?? label;

  /// Returns true if this item should show a notification indicator
  bool get hasNotification => hasBadge && isEnabled;

  /// Predefined navigation items for common screens
  static const NavigationItem unitTesting = NavigationItem(
    label: 'Unit Testing',
    icon: Icons.fact_check_outlined,
    activeIcon: Icons.fact_check,
    route: '/unit-testing',
    tooltip: 'Task 14.1: Unit Testing',
  );

  static const NavigationItem widgetTesting = NavigationItem(
    label: 'Widget Testing',
    icon: Icons.widgets_outlined,
    activeIcon: Icons.widgets,
    route: '/widget-testing',
    tooltip: 'Task 14.2: Widget Testing',
  );

  static const NavigationItem integrationTesting = NavigationItem(
    label: 'Integration Testing',
    icon: Icons.devices_outlined,
    activeIcon: Icons.devices,
    route: '/integration-testing',
    tooltip: 'Task 14.3: Integration Testing',
  );

  static const NavigationItem errorHandling = NavigationItem(
    label: 'Error & Logging',
    icon: Icons.bug_report_outlined,
    activeIcon: Icons.bug_report,
    route: '/error-handling',
    tooltip: 'Task 14.4: Error Handling & Logging',
  );

  /// Creates a navigation item with a badge
  NavigationItem withBadge({
    int? count,
    String? text,
    Color? color,
  }) => copyWith(
    badgeCount: count,
    badgeText: text,
    badgeColor: color ?? Colors.red,
  );

  /// Creates a disabled version of this navigation item
  NavigationItem disabled() => copyWith(isEnabled: false);

  /// Creates an enabled version of this navigation item
  NavigationItem enabled() => copyWith(isEnabled: true);

  /// Adds metadata to this navigation item
  NavigationItem withMetadata(Map<String, dynamic> additionalMetadata) => copyWith(
    metadata: {...metadata, ...additionalMetadata},
  );

  /// Gets metadata value by key with optional default
  T? getMetadata<T>(String key, [T? defaultValue]) {
    final value = metadata[key];
    return value is T ? value : defaultValue;
  }

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is NavigationItem &&
    runtimeType == other.runtimeType &&
    label == other.label &&
    icon == other.icon &&
    activeIcon == other.activeIcon &&
    route == other.route &&
    badgeColor == other.badgeColor &&
    badgeCount == other.badgeCount &&
    badgeText == other.badgeText &&
    tooltip == other.tooltip &&
    isEnabled == other.isEnabled &&
    semanticLabel == other.semanticLabel &&
    mapEquals(metadata, other.metadata);

  @override
  int get hashCode => Object.hash(
    label,
    icon,
    activeIcon,
    route,
    badgeColor,
    badgeCount,
    badgeText,
    tooltip,
    isEnabled,
    semanticLabel,
    Object.hashAll(metadata.entries),
  );

  @override
  String toString() => 'NavigationItem('
    'label: $label, '
    'route: $route'
    '${hasBadge ? ', badge: ${badgeDisplayText}' : ''}'
    '${!isEnabled ? ', disabled' : ''}'
    ')';
}