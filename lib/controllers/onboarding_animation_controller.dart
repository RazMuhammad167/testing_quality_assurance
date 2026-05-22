import 'package:flutter/material.dart';
import '../models/models.dart';

/// Controller for managing onboarding screen animations and transitions
class OnboardingAnimationController extends ChangeNotifier {
  OnboardingAnimationController({
    required TickerProvider vsync,
    this.pageCount = 3,
    this.animationDuration = const Duration(milliseconds: 300),
  }) : _vsync = vsync {
    _initializeControllers();
  }

  final TickerProvider _vsync;
  final int pageCount;
  final Duration animationDuration;

  late AnimationController _pageController;
  late AnimationController _contentController;
  late AnimationController _progressController;
  
  late Animation<double> _pageTransition;
  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;
  late Animation<double> _progressAnimation;

  int _currentPage = 0;
  bool _isAnimating = false;
  bool _isCompleted = false;

  // Getters
  int get currentPage => _currentPage;
  bool get isAnimating => _isAnimating;
  bool get isCompleted => _isCompleted;
  bool get isFirstPage => _currentPage == 0;
  bool get isLastPage => _currentPage == pageCount - 1;
  double get progress => (_currentPage + 1) / pageCount;

  // Animation getters
  Animation<double> get pageTransition => _pageTransition;
  Animation<double> get contentFade => _contentFade;
  Animation<Offset> get contentSlide => _contentSlide;
  Animation<double> get progressAnimation => _progressAnimation;

  void _initializeControllers() {
    // Page transition controller
    _pageController = AnimationController(
      duration: animationDuration,
      vsync: _vsync,
    );

    // Content animation controller
    _contentController = AnimationController(
      duration: Duration(milliseconds: (animationDuration.inMilliseconds * 0.8).round()),
      vsync: _vsync,
    );

    // Progress animation controller
    _progressController = AnimationController(
      duration: Duration(milliseconds: (animationDuration.inMilliseconds * 0.6).round()),
      vsync: _vsync,
    );

    // Initialize animations
    _pageTransition = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pageController,
      curve: Curves.easeInOutCubic,
    ));

    _contentFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeIn,
    ));

    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeOutCubic,
    ));

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    // Add listeners
    _pageController.addStatusListener(_onPageAnimationStatus);
    _contentController.addStatusListener(_onContentAnimationStatus);

    // Start initial animations
    _startInitialAnimations();
  }

  void _startInitialAnimations() {
    Future.delayed(const Duration(milliseconds: 100), () {
      _contentController.forward();
      _progressController.forward();
    });
  }

  void _onPageAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _isAnimating = false;
      notifyListeners();
      
      // Start content animation for the new page
      _contentController.reset();
      _contentController.forward();
    }
  }

  void _onContentAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && isLastPage) {
      _isCompleted = true;
      notifyListeners();
    }
  }

  /// Animates to the next page
  Future<void> animateToNextPage() async {
    if (_isAnimating || isLastPage) return;

    _isAnimating = true;
    notifyListeners();

    // Fade out current content
    await _contentController.reverse();

    // Update page index
    _currentPage++;
    
    // Animate page transition
    await _pageController.forward();
    
    // Update progress
    _progressController.animateTo(progress);
    
    // Reset page controller for next transition
    _pageController.reset();
  }

  /// Animates to the previous page
  Future<void> animateToPreviousPage() async {
    if (_isAnimating || isFirstPage) return;

    _isAnimating = true;
    notifyListeners();

    // Fade out current content
    await _contentController.reverse();

    // Update page index
    _currentPage--;
    
    // Animate page transition
    await _pageController.forward();
    
    // Update progress
    _progressController.animateTo(progress);
    
    // Reset page controller for next transition
    _pageController.reset();
  }

  /// Animates to a specific page
  Future<void> animateToPage(int pageIndex) async {
    if (_isAnimating || pageIndex < 0 || pageIndex >= pageCount || pageIndex == _currentPage) {
      return;
    }

    _isAnimating = true;
    notifyListeners();

    // Fade out current content
    await _contentController.reverse();

    // Update page index
    _currentPage = pageIndex;
    
    // Animate page transition
    await _pageController.forward();
    
    // Update progress
    _progressController.animateTo(progress);
    
    // Reset page controller for next transition
    _pageController.reset();
  }

  /// Animates content for the current page
  Future<void> animateContent() async {
    if (_isAnimating) return;

    await _contentController.reverse();
    await _contentController.forward();
  }

  /// Completes the onboarding flow
  void completeOnboarding() {
    _isCompleted = true;
    _currentPage = pageCount - 1;
    notifyListeners();
  }

  /// Resets the onboarding to the first page
  void reset() {
    _currentPage = 0;
    _isAnimating = false;
    _isCompleted = false;
    
    _pageController.reset();
    _contentController.reset();
    _progressController.reset();
    
    notifyListeners();
    
    // Restart initial animations
    _startInitialAnimations();
  }

  /// Creates an animation config for the current page
  AnimationConfig createPageAnimationConfig() {
    return AnimationConfig(
      type: AnimationType.slide,
      duration: animationDuration,
      curve: Curves.easeInOutCubic,
      slideDirection: SlideDirection.left,
    );
  }

  /// Creates a staggered animation for content elements
  Animation<double> createStaggeredAnimation(
    AnimationController controller,
    int index,
    int totalItems,
  ) {
    final interval = 1.0 / totalItems;
    final start = index * interval * 0.5;
    final end = start + interval;

    return Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOut),
    ));
  }

  /// Creates a micro-animation for interactive elements
  Animation<double> createMicroAnimation(
    AnimationController controller, {
    double begin = 0.95,
    double end = 1.0,
    Curve curve = Curves.elasticOut,
  }) {
    return Tween<double>(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _contentController.dispose();
    _progressController.dispose();
    super.dispose();
  }
}

/// Manages individual page animations within the onboarding flow
class OnboardingPageAnimator {
  OnboardingPageAnimator({
    required TickerProvider vsync,
    this.staggerDelay = const Duration(milliseconds: 100),
  }) : _vsync = vsync;

  final TickerProvider _vsync;
  final Duration staggerDelay;

  late AnimationController _controller;
  final List<Animation<double>> _staggeredAnimations = [];
  bool _isInitialized = false;

  AnimationController get controller => _controller;
  List<Animation<double>> get staggeredAnimations => _staggeredAnimations;
  bool get isInitialized => _isInitialized;

  /// Initializes the page animator with the specified number of elements
  void initialize(int elementCount) {
    if (_isInitialized) return;

    _controller = AnimationController(
      duration: Duration(milliseconds: 600 + (elementCount * staggerDelay.inMilliseconds)),
      vsync: _vsync,
    );

    // Create staggered animations for each element
    for (int i = 0; i < elementCount; i++) {
      final interval = 1.0 / elementCount;
      final start = i * interval * 0.3;
      final end = start + interval;

      final animation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Interval(
          start,
          end.clamp(0.0, 1.0),
          curve: Curves.easeOutBack,
        ),
      ));

      _staggeredAnimations.add(animation);
    }

    _isInitialized = true;
  }

  /// Starts the page animation
  Future<void> animate() async {
    if (!_isInitialized) return;
    await _controller.forward();
  }

  /// Reverses the page animation
  Future<void> reverse() async {
    if (!_isInitialized) return;
    await _controller.reverse();
  }

  /// Resets the page animation
  void reset() {
    if (!_isInitialized) return;
    _controller.reset();
  }

  /// Disposes of the animator resources
  void dispose() {
    if (_isInitialized) {
      _controller.dispose();
    }
  }
}