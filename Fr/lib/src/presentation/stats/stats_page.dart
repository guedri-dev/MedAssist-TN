import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/stats/stats_providers.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final meStatsAsync = ref.watch(statsMeProvider);
    final adminStatsAsync = ref.watch(statsAdminProvider);

    final isAdmin = profileAsync.maybeWhen(
      data: (u) => (u?.role ?? 'USER').toUpperCase() == 'ADMIN',
      orElse: () => false,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFECFEFF), Color(0xFFF0FDFA)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              const SizedBox(height: 8),
              const Text(
                'Statistiques',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isAdmin
                    ? 'Vue admin + vos statistiques.'
                    : 'Vos statistiques personnelles.',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Mes statistiques',
                icon: Icons.person,
                child: meStatsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, st) => Text('Erreur: $e'),
                  data: (s) {
                    return _StatsGrid(
                      items: [
                        _StatsItem(
                          label: 'Médicaments',
                          value: s.medicationsCount.toString(),
                          icon: Icons.medication,
                          color: const Color(0xFF2563EB),
                          bg: const Color(0xFFDBEAFE),
                        ),
                        _StatsItem(
                          label: 'Rendez-vous',
                          value: s.appointmentsCount.toString(),
                          icon: Icons.calendar_month,
                          color: const Color(0xFF16A34A),
                          bg: const Color(0xFFDCFCE7),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (isAdmin) ...[
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Statistiques globales',
                  icon: Icons.admin_panel_settings,
                  child: adminStatsAsync.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, st) => Text('Erreur: $e'),
                    data: (s) {
                      return _StatsGrid(
                        items: [
                          _StatsItem(
                            label: 'Utilisateurs',
                            value: s.usersCount.toString(),
                            icon: Icons.group,
                            color: const Color(0xFF111827),
                            bg: const Color(0xFFF3F4F6),
                          ),
                          _StatsItem(
                            label: 'Admins',
                            value: s.adminsCount.toString(),
                            icon: Icons.shield,
                            color: const Color(0xFF111827),
                            bg: const Color(0xFFF3F4F6),
                          ),
                          _StatsItem(
                            label: 'Médicaments',
                            value: s.medicationsCount.toString(),
                            icon: Icons.medication,
                            color: const Color(0xFF2563EB),
                            bg: const Color(0xFFDBEAFE),
                          ),
                          _StatsItem(
                            label: 'Rendez-vous',
                            value: s.appointmentsCount.toString(),
                            icon: Icons.calendar_month,
                            color: const Color(0xFF16A34A),
                            bg: const Color(0xFFDCFCE7),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(
      {required this.title, required this.icon, required this.child});

  final String title;
  final IconData icon;
  final Widget child;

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
            Row(
              children: [
                Icon(icon, color: const Color(0xFF2563EB)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatsItem {
  const _StatsItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bg,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.items});

  final List<_StatsItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        final crossAxisCount = isWide ? 4 : 2;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            for (final item in items)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [item.bg, Colors.white],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: item.bg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(item.icon, color: item.color),
                    ),
                    const Spacer(),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item.value,
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
