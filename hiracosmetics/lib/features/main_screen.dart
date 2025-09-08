import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

class MainScreen extends HookWidget {
  const MainScreen({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;
  void onTabTapped(int index) {
    navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onTabTapped,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Colors.white),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.monetization_on_outlined),
            selectedIcon: Icon(Icons.monetization_on, color: Colors.white),
            label: 'Sales',
          ),
          // add product
          NavigationDestination(
            icon: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color.fromARGB(
                  255,
                  215,
                  209,
                  209,
                ).withOpacity(0.1), // transparent background
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                size: 28,
                // color: const Color.fromARGB(255, 225, 222, 222),
              ),
            ),
            selectedIcon: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(
                  0.2,
                ), // slightly stronger bg when selected
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, size: 32, color: Colors.white),
            ),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: Colors.white),
            label: 'Daily',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up_outlined),
            selectedIcon: Icon(Icons.trending_up, color: Colors.white),
            label: 'Monthly',
          ),
        ],
      ),
    );
  }
}
