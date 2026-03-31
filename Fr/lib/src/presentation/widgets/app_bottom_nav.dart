import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';

class AppBottomNav extends ConsumerWidget {
  const AppBottomNav({super.key});

  static const _items = <_NavItem>[
    _NavItem(
        path: '/dashboard',
        label: 'Accueil',
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard),
    _NavItem(
        path: '/medications',
        label: 'Médicaments',
        icon: Icons.medication_outlined,
        activeIcon: Icons.medication),
    _NavItem(
        path: '/appointments',
        label: 'Rendez-vous',
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month),
    _NavItem(
        path: '/profile',
        label: 'Profil',
        icon: Icons.person_outline,
        activeIcon: Icons.person),
  ];

  int _indexFromLocation(String location) {
    final i = _items.indexWhere((e) => location.startsWith(e.path));
    return i >= 0 ? i : 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexFromLocation(location);

    final unreadAsync = ref.watch(unreadNotificationsCountProvider);
    final unreadCount = unreadAsync.maybeWhen(data: (v) => v, orElse: () => 0);

    final notificationsIcon = Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.notifications, size: 28, color: Colors.white),
        if (unreadCount > 0)
          Positioned(
            right: -10,
            top: -8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );

    final navItems = <Widget>[
      const Icon(Icons.dashboard, size: 28, color: Colors.white),
      const Icon(Icons.medication, size: 28, color: Colors.white),
      const Icon(Icons.calendar_month, size: 28, color: Colors.white),
      const Icon(Icons.person, size: 28, color: Colors.white),
      notificationsIcon,
    ];

    return CurvedNavigationBar(
      index: currentIndex,
      items: navItems,
      height: 70,
      backgroundColor: Colors.transparent,
      color: const Color(0xFF2563EB),
      buttonBackgroundColor: const Color(0xFF06B6D4),
      animationCurve: Curves.easeOutCubic,
      animationDuration: const Duration(milliseconds: 280),
      onTap: (index) {
        if (index < _items.length) {
          final target = _items[index].path;
          if (location.startsWith(target)) return;
          context.go(target);
        } else {
          if (location.startsWith('/notifications')) return;
          context.go('/notifications');
        }
      },
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String path;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}
