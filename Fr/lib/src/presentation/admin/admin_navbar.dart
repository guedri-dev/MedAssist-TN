import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';

class AdminNavbar extends ConsumerWidget {
  const AdminNavbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final name = profileAsync.maybeWhen(
      data: (u) => u?.name,
      orElse: () => null,
    );

    final loc = GoRouterState.of(context).matchedLocation;

    bool isActive(String path) => loc == path;

    Widget navChip({
      required String path,
      required String label,
      required IconData icon,
    }) {
      final active = isActive(path);
      return InkWell(
        onTap: () => context.go(path),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: active
                ? const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
                  )
                : null,
            color: active ? null : Colors.white.withOpacity(0.65),
            border: Border.all(
              color: active ? Colors.transparent : const Color(0xFFE5E7EB),
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 18, color: active ? Colors.white : Colors.black87),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.80),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: const Icon(Icons.admin_panel_settings,
                      color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Admin Panel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        name == null || name.isEmpty ? 'MedAssist TN' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7C3AED),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Menu',
                  onSelected: (v) async {
                    if (v == 'back') {
                      context.go('/dashboard');
                      return;
                    }
                    if (v == 'logout') {
                      await ref.read(authControllerProvider.notifier).logout();
                      ref.invalidate(userProfileProvider);
                      ref.invalidate(medicationsProvider);
                      ref.invalidate(appointmentsProvider);
                      if (context.mounted) context.go('/auth');
                    }
                  },
                  itemBuilder: (ctx) => const [
                    PopupMenuItem(
                      value: 'back',
                      child: Row(
                        children: [
                          Icon(Icons.arrow_back, size: 18),
                          SizedBox(width: 10),
                          Text('Retour utilisateur'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, size: 18),
                          SizedBox(width: 10),
                          Text('Déconnexion'),
                        ],
                      ),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: const Icon(Icons.more_vert),
                  ),
                )
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              children: [
                navChip(
                  path: '/admin/dashboard',
                  label: 'Dashboard',
                  icon: Icons.dashboard,
                ),
                navChip(
                  path: '/admin/users',
                  label: 'Utilisateurs',
                  icon: Icons.group,
                ),
                navChip(
                  path: '/admin/data',
                  label: 'Données',
                  icon: Icons.storage,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
