import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/presentation/admin/admin_navbar.dart';
import 'package:medassist_tn/src/presentation/admin/admin_providers.dart';
import 'package:medassist_tn/src/presentation/admin/export_providers.dart';
import 'package:medassist_tn/src/presentation/stats/stats_providers.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsAdminProvider);
    final usersAsync = ref.watch(adminUsersProvider);
    final exportState = ref.watch(exportControllerProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF5F3FF),
              Color(0xFFFDF2F8),
              Color(0xFFFFF1F2),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const AdminNavbar(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                  children: [
                    _Header(
                      isExporting: exportState.isLoading,
                      onExportPdf: () async {
                        final err = await ref
                            .read(exportControllerProvider.notifier)
                            .exportAdminStatsPdf();
                        if (!context.mounted) return;
                        if (err != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(err)),
                          );
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Export PDF généré.')),
                        );
                      },
                      onExportExcel: () async {
                        final err = await ref
                            .read(exportControllerProvider.notifier)
                            .exportAdminStatsExcel();
                        if (!context.mounted) return;
                        if (err != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(err)),
                          );
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Export Excel généré.')),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    statsAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (e, st) => Text('Erreur: $e'),
                      data: (s) {
                        final avg = s.usersCount > 0
                            ? (s.medicationsCount / s.usersCount).round()
                            : 0;

                        return _StatsGrid(
                          items: [
                            _StatsTile(
                              title: 'Total Utilisateurs',
                              value: s.usersCount.toString(),
                              subtitle: 'Au total',
                              icon: Icons.group,
                              gradient: const [
                                Color(0xFF3B82F6),
                                Color(0xFF2563EB)
                              ],
                            ),
                            _StatsTile(
                              title: 'Médicaments',
                              value: s.medicationsCount.toString(),
                              subtitle: 'Au total',
                              icon: Icons.medication,
                              gradient: const [
                                Color(0xFF8B5CF6),
                                Color(0xFF7C3AED)
                              ],
                            ),
                            _StatsTile(
                              title: 'Rendez-vous',
                              value: s.appointmentsCount.toString(),
                              subtitle: 'Au total',
                              icon: Icons.calendar_month,
                              gradient: const [
                                Color(0xFFEC4899),
                                Color(0xFFDB2777)
                              ],
                            ),
                            _StatsTile(
                              title: 'Administrateurs',
                              value: s.adminsCount.toString(),
                              subtitle: 'Actifs',
                              icon: Icons.admin_panel_settings,
                              gradient: const [
                                Color(0xFFF97316),
                                Color(0xFFEA580C)
                              ],
                            ),
                            _StatsTile(
                              title: 'Moyenne',
                              value: avg.toString(),
                              subtitle: 'Médicaments/utilisateur',
                              icon: Icons.trending_up,
                              gradient: const [
                                Color(0xFF06B6D4),
                                Color(0xFF0891B2)
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    usersAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (e, st) => Text('Erreur: $e'),
                      data: (users) {
                        final recent = [...users]
                          ..removeWhere((u) => u.role.toUpperCase() == 'ADMIN')
                          ..sort((a, b) => b.id.compareTo(a.id));

                        final last5 = recent.take(5).toList();

                        return _RecentUsersCard(users: last5);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.isExporting,
      required this.onExportPdf,
      required this.onExportExcel});

  final bool isExporting;
  final VoidCallback onExportPdf;
  final VoidCallback onExportExcel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 22,
                offset: const Offset(0, 12),
              )
            ],
          ),
          child:
              const Icon(Icons.manage_accounts, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tableau de bord Administrateur',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              const Text(
                'Vue d\'ensemble de la plateforme MedAssist TN',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  SizedBox(
                    height: 40,
                    child: FilledButton.icon(
                      onPressed: isExporting ? null : onExportPdf,
                      icon: isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.picture_as_pdf, size: 18),
                      label: const Text('Exporter PDF'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 40,
                    child: FilledButton.icon(
                      onPressed: isExporting ? null : onExportExcel,
                      icon: isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.table_chart, size: 18),
                      label: const Text('Exporter Excel'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsTile {
  const _StatsTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.items});

  final List<_StatsTile> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final crossAxisCount = c.maxWidth >= 900
            ? 3
            : c.maxWidth >= 600
                ? 2
                : 1;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.25,
          children: [
            for (final it in items)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: it.gradient,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 12),
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              it.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              it.value,
                              style: const TextStyle(
                                fontSize: 30,
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              it.subtitle,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(it.icon, color: Colors.white, size: 28),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RecentUsersCard extends StatelessWidget {
  const _RecentUsersCard({required this.users});

  final List<dynamic> users;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 22,
            offset: const Offset(0, 12),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Utilisateurs récents',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            const Text(
              'Les 5 derniers utilisateurs inscrits',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            if (users.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 22),
                child: Center(child: Text('Aucun utilisateur pour le moment')),
              )
            else
              for (final u in users) ...[
                _RecentUserTile(
                  name: u.name.toString(),
                  email: u.email.toString(),
                  age: u.age,
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _RecentUserTile extends StatelessWidget {
  const _RecentUserTile({required this.name, required this.email, this.age});

  final String name;
  final String email;
  final int? age;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF5F3FF), Color(0xFFFDF2F8)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9D5FF)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            age == null ? 'Âge: -' : 'Âge: $age',
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
