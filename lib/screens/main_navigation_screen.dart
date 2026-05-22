import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/theme_provider.dart';
import 'unit_testing_screen.dart';
import 'widget_testing_screen.dart';
import 'integration_testing_screen.dart';
import 'error_handling_screen.dart';

/// Main navigation screen with animated bottom navigation and custom animated drawer layout
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _navigationController;
  late Animation<double> _navigationAnimation;

  // Drawer Animation Controllers
  late AnimationController _drawerController;
  late Animation<double> _drawerScaleAnimation;
  late Animation<double> _drawerSlideAnimation;
  late Animation<double> _drawerRotateAnimation;
  bool _isDrawerOpen = false;

  final List<NavigationItem> _navigationItems = [
    NavigationItem.unitTesting,
    NavigationItem.widgetTesting,
    NavigationItem.integrationTesting,
    NavigationItem.errorHandling,
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    // Bottom nav entry animation
    _navigationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _navigationAnimation = CurvedAnimation(
      parent: _navigationController,
      curve: Curves.easeInOut,
    );
    _navigationController.forward();

    // Drawer animation controller (300ms duration for premium responsiveness)
    _drawerController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    
    _drawerScaleAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _drawerController, curve: Curves.easeInOutCubic),
    );
    _drawerSlideAnimation = Tween<double>(begin: 0.0, end: 240.0).animate(
      CurvedAnimation(parent: _drawerController, curve: Curves.easeInOutCubic),
    );
    _drawerRotateAnimation = Tween<double>(begin: 0.0, end: -0.07).animate(
      CurvedAnimation(parent: _drawerController, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _navigationController.dispose();
    _drawerController.dispose();
    super.dispose();
  }

  void _toggleDrawer() {
    setState(() {
      _isDrawerOpen = !_isDrawerOpen;
    });
    if (_isDrawerOpen) {
      _drawerController.forward();
    } else {
      _drawerController.reverse();
    }
  }

  void _onNavigationTap(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      if (_isDrawerOpen) {
        _toggleDrawer();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);

    // List of screens to display in PageView
    final List<Widget> screens = [
      UnitTestingScreen(onOpenDrawer: _toggleDrawer),
      WidgetTestingScreen(onOpenDrawer: _toggleDrawer),
      IntegrationTestingScreen(onOpenDrawer: _toggleDrawer),
      ErrorHandlingScreen(onOpenDrawer: _toggleDrawer),
    ];

    return Scaffold(
      backgroundColor: isDark ? Colors.blueGrey[950] : Colors.blueGrey[100],
      body: Stack(
        children: [
          // 1. Animated Drawer Menu in the Background
          _buildDrawerMenu(context, themeProvider, isDark),

          // 2. Main Page View Container with Slide & Scale and rotation effect
          AnimatedBuilder(
            animation: _drawerController,
            builder: (context, child) {
              return Transform(
                transform: Matrix4.identity()
                  ..translate(_drawerSlideAnimation.value)
                  ..scale(_drawerScaleAnimation.value)
                  ..rotateZ(_drawerRotateAnimation.value),
                alignment: Alignment.centerLeft,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_isDrawerOpen ? 24.0 : 0.0),
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        if (_isDrawerOpen)
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 24,
                            spreadRadius: 2,
                            offset: const Offset(-8, 8),
                          )
                      ],
                    ),
                    child: child,
                  ),
                ),
              );
            },
            child: GestureDetector(
              onTap: _isDrawerOpen ? _toggleDrawer : null,
              child: AbsorbPointer(
                absorbing: _isDrawerOpen,
                child: Scaffold(
                  body: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    children: screens,
                  ),
                  bottomNavigationBar: AnimatedBuilder(
                    animation: _navigationAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, (1 - _navigationAnimation.value) * 100),
                        child: BottomNavigationBar(
                          currentIndex: _currentIndex,
                          onTap: _onNavigationTap,
                          type: BottomNavigationBarType.fixed,
                          selectedItemColor: isDark ? Colors.tealAccent : Colors.teal[800],
                          unselectedItemColor: theme.colorScheme.onSurface.withOpacity(0.5),
                          backgroundColor: isDark ? Colors.grey[900] : Colors.white,
                          elevation: 8,
                          items: _navigationItems.map((item) {
                            return BottomNavigationBarItem(
                              icon: Icon(item.icon),
                              activeIcon: Icon(item.activeIcon),
                              label: item.label,
                              tooltip: item.tooltip,
                            );
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerMenu(
      BuildContext context, ThemeProvider themeProvider, bool isDark) {
    return Container(
      width: 250,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 48.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drawer Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user, color: Colors.tealAccent, size: 36),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Week 14 Task Suite",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "Quality & Testing",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 36),

          // Menu Navigation Title
          const Text(
            "CHOOSE TASK",
            style: TextStyle(
              color: Colors.tealAccent,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),

          // Drawer Links
          Expanded(
            child: ListView.builder(
              itemCount: _navigationItems.length,
              itemBuilder: (context, index) {
                final item = _navigationItems[index];
                final isSelected = index == _currentIndex;
                return InkWell(
                  onTap: () => _onNavigationTap(index),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.teal.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? Colors.tealAccent.withOpacity(0.3) : Colors.transparent,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          color: isSelected ? Colors.tealAccent : Colors.white70,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: isSelected ? Colors.tealAccent : Colors.white70,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(color: Colors.white24),

          // Drawer Bottom settings
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              color: Colors.white70,
            ),
            title: const Text(
              "Dark Mode",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            trailing: Switch(
              value: isDark,
              activeColor: Colors.tealAccent,
              onChanged: (value) {
                themeProvider.toggleTheme();
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Neuro App Internship v1.0",
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}