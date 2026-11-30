import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'screens/calendar_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/home_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/vet_map_screen.dart';
import 'state/pet_store.dart';

void main() {
  runApp(const MyPetCareApp());
}

class MyPetCareApp extends StatelessWidget {
  const MyPetCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyPetCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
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
