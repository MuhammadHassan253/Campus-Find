import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'browse_screen.dart';
import 'home_screen.dart';
import 'my_reports_screen.dart';
import 'profile_screen.dart';

/// Bottom navigation on phones, side navigation rail on tablets / wide screens.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final pages = [
      HomeScreen(onViewAll: () => setState(() => _index = 1)),
      const BrowseScreen(),
      const MyReportsScreen(),
      const ProfileScreen(),
    ];
    final stack = IndexedStack(index: _index, children: pages);

    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 800;

      if (wide) {
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                extended: constraints.maxWidth >= 1200,
                labelType: constraints.maxWidth >= 1200 ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                leading: Padding(padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                  child: constraints.maxWidth >= 1200
                    ? Row(mainAxisSize: MainAxisSize.min, children: [const BrandMark(), const SizedBox(width: 10),
                        Text('CampusFind', style: TextStyle(color: p.brand, fontWeight: FontWeight.w700))])
                    : const Icon(Icons.school_outlined, color: AppColors.blue, size: 30)),
                backgroundColor: p.card,
                indicatorColor: p.paleBtn,
                selectedIconTheme: IconThemeData(color: p.accent),
                unselectedIconTheme: IconThemeData(color: p.navIdle),
                selectedLabelTextStyle: TextStyle(
                  color: p.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelTextStyle:
                    TextStyle(color: p.navIdle, fontSize: 12),
                destinations: const [
                  NavigationRailDestination(
                      icon: Icon(Icons.home_outlined), label: Text('Home')),
                  NavigationRailDestination(
                      icon: Icon(Icons.search), label: Text('Explore')),
                  NavigationRailDestination(
                      icon: Icon(Icons.assignment_outlined),
                      label: Text('My Reports')),
                  NavigationRailDestination(
                      icon: Icon(Icons.person_outline), label: Text('Profile')),
                ],
              ),
              VerticalDivider(width: 1, color: p.divider),
              Expanded(child: stack),
            ],
          ),
        );
      }

      return Scaffold(
        body: stack,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: p.card,
          indicatorColor: p.paleBtn,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.search), label: 'Explore'),
            NavigationDestination(
                icon: Icon(Icons.assignment_outlined), label: 'My Reports'),
            NavigationDestination(
                icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      );
    });
  }
}
