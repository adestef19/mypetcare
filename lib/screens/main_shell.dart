import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../state/pet_store.dart';
import 'calendar_screen.dart';
import 'gallery_screen.dart';
import 'home_screen.dart';
import 'reminders_screen.dart';
import 'vet_map_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    this.parentName = 'Pet Parent',
    this.parentEmail = 'parent@mypetcare.id',
  });

  final String parentName;
  final String parentEmail;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final PetStore _store = PetStore(
    parentName: widget.parentName,
    parentEmail: widget.parentEmail,
  );
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            return IndexedStack(
              index: _tabIndex,
              children: [
                HomeScreen(
                  store: _store,
                  onNavigateTab: (i) => setState(() => _tabIndex = i),
                ),
                CalendarScreen(store: _store),
                RemindersScreen(store: _store),
                const VetMapScreen(),
                GalleryScreen(store: _store),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _PetBottomNavBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) {
          if (i != _tabIndex) {
            setState(() => _tabIndex = i);
          }
        },
      ),
    );
  }
}

class _PetBottomNavBar extends StatelessWidget {
  const _PetBottomNavBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const double _barHeight = 74;
  static const double _protrusion = 16;

  static const _items = [
    (icon: Icons.home_rounded, label: 'Beranda'),
    (icon: Icons.calendar_month_rounded, label: 'Kalender'),
    (icon: Icons.notifications_rounded, label: 'Pengingat'),
    (icon: Icons.location_on_rounded, label: 'Vet Map'),
    (icon: Icons.photo_library_rounded, label: 'Galeri'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: _barHeight + _protrusion + bottomPadding,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: _barHeight + bottomPadding,
            padding: EdgeInsets.only(bottom: bottomPadding),
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(
                top: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: Row(
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final isSelected = selectedIndex == index;

                if (index == 2) {
                  return Expanded(
                    child: _CenterNavLabel(
                      label: item.label,
                      isSelected: isSelected,
                      onTap: () => onDestinationSelected(index),
                    ),
                  );
                }

                return Expanded(
                  child: _StandardNavItem(
                    icon: item.icon,
                    label: item.label,
                    isSelected: isSelected,
                    onTap: () => onDestinationSelected(index),
                  ),
                );
              }),
            ),
          ),
          Positioned(
            top: 0,
            child: _CenterBellButton(
              isSelected: selectedIndex == 2,
              onTap: () => onDestinationSelected(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _StandardNavItem extends StatelessWidget {
  const _StandardNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF463B2C);
    const inactiveColor = Color(0xFF574D40);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primarySoft.withValues(alpha: 0.5),
        highlightColor: AppColors.primarySoft.withValues(alpha: 0.3),
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterNavLabel extends StatelessWidget {
  const _CenterNavLabel({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF463B2C);
    const inactiveColor = Color(0xFF574D40);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primarySoft.withValues(alpha: 0.5),
        highlightColor: AppColors.primarySoft.withValues(alpha: 0.3),
        child: SizedBox(
          height: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 36),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterBellButton extends StatelessWidget {
  const _CenterBellButton({
    required this.isSelected,
    required this.onTap,
  });

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const circleColor = Color(0xFF463B2C);

    return Material(
      color: circleColor,
      shape: CircleBorder(
        side: isSelected
            ? const BorderSide(color: AppColors.primary, width: 2.5)
            : BorderSide.none,
      ),
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        splashColor: Colors.white.withValues(alpha: 0.25),
        child: const SizedBox(
          width: 56,
          height: 56,
          child: Icon(
            Icons.notifications_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}
