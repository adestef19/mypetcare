import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../state/pet_store.dart';
import 'calendar_screen.dart';
import 'gallery_screen.dart';
import 'home_screen.dart';
import 'reminders_screen.dart';
import 'vet_map_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final PetStore _store = PetStore();
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final screens = [
          HomeScreen(
              store: _store,
              onNavigateTab: (i) => setState(() => _tabIndex = i)),
          RemindersScreen(store: _store),
          CalendarScreen(store: _store),
          const VetMapScreen(),
          GalleryScreen(store: _store),
        ];

        return Scaffold(
          body: SafeArea(child: screens[_tabIndex]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            backgroundColor: AppColors.background,
            indicatorColor: AppColors.primarySoft,
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_rounded), label: 'Beranda'),
              NavigationDestination(
                  icon: Icon(Icons.notifications_rounded), label: 'Pengingat'),
              NavigationDestination(
                  icon: Icon(Icons.calendar_month_rounded), label: 'Kalender'),
              NavigationDestination(
                  icon: Icon(Icons.location_on_rounded), label: 'Vet Map'),
              NavigationDestination(
                  icon: Icon(Icons.photo_library_rounded), label: 'Galeri'),
            ],
          ),
        );
      },
    );
  }
}
