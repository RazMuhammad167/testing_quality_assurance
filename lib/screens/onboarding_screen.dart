import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../controllers/onboarding_animation_controller.dart';

/// Comprehensive onboarding screen with smooth animations and educational content
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onComplete,
    this.backgroundColor,
  });

  final VoidCallback onComplete;
  final Color? backgroundColor;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late OnboardingAnimationController _animationController;
  late PageController _pageController;
  
  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'Task 14.1: Unit Testing',
      subtitle: 'Business Logic, Models & Providers',
      description: 'Write comprehensive tests for model classes, provider methods, utility functions and mock dependencies with Mockito to achieve 80% coverage.',
      icon: Icons.fact_check,
      color: Colors.blue,
      features: [
        'Write tests for model classes',
        'Test toJson() and fromJson()',
        'Mock dependencies with Mockito',
        'Verify provider & utility logic',
      ],
    ),
    OnboardingPageData(
      title: 'Task 14.2: Widget Testing',
      subtitle: 'UI Components & Interactions',
      description: 'Test widget rendering, button taps, form validations, text entries, errors, state transitions and custom widgets using WidgetTester.',
      icon: Icons.widgets,
      color: Colors.teal,
      features: [
        'Test widget rendering & UI',
        'Simulate button taps & text entry',
        'Validate forms & error displays',
        'Test state changes & animations',
      ],
    ),
    OnboardingPageData(
      title: 'Task 14.3: Integration Testing',
      subtitle: 'End-to-End User Flows',
      description: 'Verify complete flows like signup, login, cart interactions, checkout, and navigation on emulators and physical devices with integration_test.',
      icon: Icons.devices,
      color: Colors.orange,
      features: [
        'End-to-end user flow testing',
        'Automated checkout & cart tests',
        'Verify persistence & navigation',
        'Generate execution reports',
      ],
    ),
    OnboardingPageData(
      title: 'Task 14.4: Error & Logging',
      subtitle: 'Robustness & Crash Reporting',
      description: 'Implement try-catch blocks, custom error widgets, a global error handler, and Firebase Crashlytics logging for resilient production code.',
      icon: Icons.bug_report,
      color: Colors.red,
      features: [
        'Global FlutterError handler',
        'Firebase Crashlytics logging',
        'Offline handling & retry options',
        'Stunning custom error displays',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = OnboardingAnimationController(
      vsync: this,
      pageCount: _pages.length,
    );
    _pageController = PageController();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _handleNextPage() async {
    HapticFeedback.lightImpact();
    
    if (_animationController.isLastPage) {
      widget.onComplete();
    } else {
      await _animationController.animateToNextPage();
      _pageController.nextPage(
        duration: _animationController.animationDuration,
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _handlePreviousPage() async {
    if (!_animationController.isFirstPage) {
      HapticFeedback.lightImpact();
      await _animationController.animateToPreviousPage();
      _pageController.previousPage(
        duration: _animationController.animationDuration,
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _handlePageTap(int index) async {
    if (index != _animationController.currentPage) {
      HapticFeedback.selectionClick();
      await _animationController.animateToPage(index);
      _pageController.animateToPage(
        index,
        duration: _animationController.animationDuration,
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = widget.backgroundColor ?? theme.colorScheme.surface;
    
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Column(
              children: [
                // Header with progress indicator
                _buildHeader(theme),
                
                // Page content
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      _animationController.animateToPage(index);
                    },
                    itemBuilder: (context, index) {
                      return _buildPage(context, _pages[index], index);
                    },
                  ),
                ),
                
                // Navigation controls
                _buildNavigationControls(theme),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          // Progress indicator
          Row(
            children: List.generate(_pages.length, (index) {
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(
                    right: index < _pages.length - 1 ? 8 : 0,
                  ),
                  child: AnimatedBuilder(
                    animation: _animationController.progressAnimation,
                    builder: (context, child) {
                      final isActive = index <= _animationController.currentPage;
                      final progress = index == _animationController.currentPage
                          ? _animationController.progressAnimation.value
                          : isActive ? 1.0 : 0.0;
                      
                      return LinearProgressIndicator(
                        value: progress,
                        backgroundColor: theme.colorScheme.outline.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _pages[index].color,
                        ),
                        minHeight: 4,
                      );
                    },
                  ),
                ),
              );
            }),
          ),
          
          const SizedBox(height: 16),
          
          // Page indicator dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_pages.length, (index) {
              return GestureDetector(
                onTap: () => _handlePageTap(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: index == _animationController.currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == _animationController.currentPage
                        ? _pages[index].color
                        : theme.colorScheme.outline.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(BuildContext context, OnboardingPageData pageData, int index) {
    return AnimatedBuilder(
      animation: _animationController.contentFade,
      builder: (context, child) {
        return FadeTransition(
          opacity: _animationController.contentFade,
          child: SlideTransition(
            position: _animationController.contentSlide,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: pageData.color.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: pageData.color.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      pageData.icon,
                      size: 60,
                      color: pageData.color,
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Title
                  Text(
                    pageData.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: pageData.color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Subtitle
                  Text(
                    pageData.subtitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Description
                  Text(
                    pageData.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Features list
                  ...pageData.features.asMap().entries.map((entry) {
                    final featureIndex = entry.key;
                    final feature = entry.value;
                    
                    return AnimatedBuilder(
                      animation: _animationController.contentFade,
                      builder: (context, child) {
                        // Staggered animation for features
                        final delay = featureIndex * 100;
                        final animationValue = (_animationController.contentFade.value * 1000 - delay)
                            .clamp(0.0, 300.0) / 300.0;
                        
                        return Transform.translate(
                          offset: Offset(0, (1 - animationValue) * 20),
                          child: Opacity(
                            opacity: animationValue,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: pageData.color,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      feature,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavigationControls(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          // Previous button
          if (!_animationController.isFirstPage)
            TextButton.icon(
              onPressed: _animationController.isAnimating ? null : _handlePreviousPage,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous'),
            )
          else
            const SizedBox(width: 100),
          
          const Spacer(),
          
          // Skip button (only on first pages)
          if (!_animationController.isLastPage)
            TextButton(
              onPressed: widget.onComplete,
              child: Text(
                'Skip',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          
          const SizedBox(width: 16),
          
          // Next/Get Started button
          ElevatedButton.icon(
            onPressed: _animationController.isAnimating ? null : _handleNextPage,
            icon: Icon(
              _animationController.isLastPage ? Icons.rocket_launch : Icons.arrow_forward,
            ),
            label: Text(
              _animationController.isLastPage ? 'Get Started' : 'Next',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _pages[_animationController.currentPage].color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Data class for onboarding page content
@immutable
class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
    required this.features,
  });

  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> features;

  @override
  bool operator ==(Object other) =>
    identical(this, other) ||
    other is OnboardingPageData &&
    runtimeType == other.runtimeType &&
    title == other.title &&
    subtitle == other.subtitle &&
    description == other.description &&
    icon == other.icon &&
    color == other.color &&
    _listEquals(features, other.features);

  bool _listEquals<T>(List<T>? a, List<T>? b) {
    if (a == null) return b == null;
    if (b == null || a.length != b.length) return false;
    for (int index = 0; index < a.length; index += 1) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    title,
    subtitle,
    description,
    icon,
    color,
    Object.hashAll(features),
  );

  @override
  String toString() => 'OnboardingPageData('
    'title: $title, '
    'subtitle: $subtitle'
    ')';
}