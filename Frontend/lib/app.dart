import 'package:flutter/material.dart';

import 'screens/gallery_screen.dart';
import 'screens/home_screen.dart';
import 'screens/style_screen.dart';
import 'screens/tasks_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/frosted_bottom_nav.dart';

class SelfMarkApp extends StatelessWidget {
  const SelfMarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SelfMark',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _navItems = [
    FrostedBottomNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
    ),
    FrostedBottomNavItem(
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune,
    ),
    FrostedBottomNavItem(
      icon: Icons.list_alt_outlined,
      activeIcon: Icons.list_alt,
    ),
    FrostedBottomNavItem(
      icon: Icons.photo_library_outlined,
      activeIcon: Icons.photo_library,
    ),
  ];

  static const _screens = [
    HomeScreen(),
    StyleScreen(),
    TasksScreen(),
    GalleryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(
              bottom: FrostedBottomNav.reservedHeight,
            ),
            child: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
          ),
          FrostedBottomNav(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            items: _navItems,
          ),
        ],
      ),
    );
  }
}
