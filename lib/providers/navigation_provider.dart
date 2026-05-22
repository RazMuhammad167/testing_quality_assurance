import 'package:flutter/material.dart';
import '../models/models.dart';

/// Provider for managing navigation state and route management with animation coordination
class NavigationProvider extends ChangeNotifier {
  NavigationProvider({
    List<NavigationItem>? navigationItems,
    int initialIndex = 0,
  }) : _navigationItems = navigationItems ?? _defaultNavigationItems,
       _currentIndex = initialIndex,
       _isAnimating = false,
       _animationDuration = const Duration(milliseconds: 300),
       _pageHistory = [initialIndex];

  static const List<NavigationItem> _defaultNavigationItems = [
    NavigationItem.unitTesting,
    NavigationItem.widgetTesting,
    NavigationItem.integrationTesting,
    NavigationItem.errorHandling,
  ];

  final List<NavigationItem> _navigationItems;
  int _currentIndex;
  bool _isAnimating;
  Duration _animationDuration;
  final List<int> _pageHistory;
  PageController? _pageController;

  // Getters
  List<NavigationItem> get navigationItems => List.unmodifiable(_navigationItems);
  int get currentIndex => _currentIndex;
  bool get isAnimating => _isAnimating;
  Duration get animationDuration => _animationDuration;
  List<int> get pageHistory => List.unmodifiable(_pageHistory);
  NavigationItem get currentItem => _navigationItems[_currentIndex];
  String get currentRoute => currentItem.route;
  bool get canGoBack => _pageHistory.length > 1;

  /// Sets the page controller for navigation coordination
  void setPageController(PageController controller) {
    _pageController = controller;
  }

  /// Navigates to a specific index with animation
  Future<void> navigateToIndex(int index) async {
    if (index < 0 || index >= _navigationItems.length || index == _currentIndex || _isAnimating) {
      return;
    }

    _isAnimating = true;
    notifyListeners();

    try {
      // Update page history
      _pageHistory.add(index);
      if (_pageHistory.length > 10) {
        _pageHistory.removeAt(0); // Keep history manageable
      }

      // Animate to page if controller is available
      if (_pageController != null) {
        await _pageController!.animateToPage(
          index,
          duration: _animationDuration,
          curve: Curves.easeInOut,
        );
      }

      _currentIndex = index;
    } finally {
      _isAnimating = false;
      notifyListeners();
    }
  }

  /// Navigates to a specific route
  Future<void> navigateToRoute(String route) async {
    final index = _navigationItems.indexWhere((item) => item.route == route);
    if (index != -1) {
      await navigateToIndex(index);
    }
  }

  /// Navigates back to the previous page
  Future<void> goBack() async {
    if (!canGoBack || _isAnimating) return;

    _pageHistory.removeLast(); // Remove current page
    final previousIndex = _pageHistory.last;
    
    _isAnimating = true;
    notifyListeners();

    try {
      if (_pageController != null) {
        await _pageController!.animateToPage(
          previousIndex,
          duration: _animationDuration,
          curve: Curves.easeInOut,
        );
      }

      _currentIndex = previousIndex;
    } finally {
      _isAnimating = false;
      notifyListeners();
    }
  }

  /// Updates the animation duration
  void setAnimationDuration(Duration duration) {
    _animationDuration = duration;
    notifyListeners();
  }

  /// Updates a navigation item's badge
  void updateItemBadge(int index, {int? count, String? text, Color? color}) {
    if (index < 0 || index >= _navigationItems.length) return;

    final item = _navigationItems[index];
    final updatedItem = item.withBadge(count: count, text: text, color: color);
    
    // Replace the item in the list
    _navigationItems[index] = updatedItem;
    notifyListeners();
  }

  /// Clears a navigation item's badge
  void clearItemBadge(int index) {
    if (index < 0 || index >= _navigationItems.length) return;

    final item = _navigationItems[index];
    final updatedItem = item.copyWith(
      badgeCount: null,
      badgeText: null,
      badgeColor: null,
    );
    
    _navigationItems[index] = updatedItem;
    notifyListeners();
  }

  /// Enables or disables a navigation item
  void setItemEnabled(int index, bool enabled) {
    if (index < 0 || index >= _navigationItems.length) return;

    final item = _navigationItems[index];
    final updatedItem = enabled ? item.enabled() : item.disabled();
    
    _navigationItems[index] = updatedItem;
    notifyListeners();
  }

  /// Gets the index of a navigation item by route
  int getIndexByRoute(String route) {
    return _navigationItems.indexWhere((item) => item.route == route);
  }

  /// Gets a navigation item by route
  NavigationItem? getItemByRoute(String route) {
    final index = getIndexByRoute(route);
    return index != -1 ? _navigationItems[index] : null;
  }

  /// Checks if a specific route is currently active
  bool isRouteActive(String route) {
    return currentRoute == route;
  }

  /// Gets the transition direction between two indices
  SlideDirection getTransitionDirection(int fromIndex, int toIndex) {
    if (fromIndex < toIndex) {
      return SlideDirection.left; // Moving forward
    } else {
      return SlideDirection.right; // Moving backward
    }
  }

  /// Resets navigation to initial state
  void reset() {
    _currentIndex = 0;
    _isAnimating = false;
    _pageHistory.clear();
    _pageHistory.add(0);
    notifyListeners();
  }

  /// Validates navigation state consistency
  bool validateState() {
    return _currentIndex >= 0 && 
           _currentIndex < _navigationItems.length &&
           _pageHistory.isNotEmpty &&
           _pageHistory.last == _currentIndex;
  }

  @override
  void dispose() {
    _pageController = null;
    super.dispose();
  }

  @override
  String toString() => 'NavigationProvider('
    'currentIndex: $_currentIndex, '
    'currentRoute: $currentRoute, '
    'isAnimating: $_isAnimating, '
    'historyLength: ${_pageHistory.length}'
    ')';
}