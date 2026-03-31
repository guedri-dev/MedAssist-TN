import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/presentation/admin/admin_navbar.dart';
import 'package:medassist_tn/src/presentation/admin/admin_providers.dart';

class AdminDataPage extends ConsumerStatefulWidget {
  const AdminDataPage({super.key});

  @override
  ConsumerState<AdminDataPage> createState() => _AdminDataPageState();
}

class _AdminDataPageState extends ConsumerState<AdminDataPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final medsAsync = ref.watch(adminAllMedicationsProvider);
    final apptsAsync = ref.watch(adminAllAppointmentsProvider);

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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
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
                          const Icon(Icons.storage, color: Colors.white, size: 26),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Gestion des données',
                              style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w900)),
                          SizedBox(height: 2),
                          Text('Vue d\'ensemble des médicaments et rendez-vous',
                              style: TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.black87,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
                      ),
                    ),
                    tabs: const [
                      Tab(icon: Icon(Icons.medication), text: 'Médicaments'),
                      Tab(icon: Icon(Icons.calendar_month), text: 'Rendez-vous'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    medsAsync.when(
                      loading: () => const Center(
                          child: CircularProgressIndicator(strokeWidth: 3)),
                      error: (e, st) => Center(child: Text('Erreur: $e')),
                      data: (groups) {
                        final total = groups.fold<int>(
                            0, (acc, g) => acc + g.medications.length);

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                          children: [
                            _TotalCard(
                              title: 'Total Médicaments',
                              value: total.toString(),
                              subtitle: '${groups.length} utilisateur(s)',
                              icon: Icons.medication,
                              gradient: const [Color(0xFF3B82F6), Color(0xFF2563EB)],
                            ),
                            const SizedBox(height: 12),
                            for (final g in groups)
                              _UserGroupCard(
                                title: g.userName,
                                subtitle: '${g.medications.length} médicament(s)',
                                leadingText: g.userName,
                                children: [
                                  for (final m in g.medications)
                                    _ItemTile(
                                      title: m.name,
                                      subtitle:
                                          '${m.dose} • ${m.frequency}${m.time == null ? '' : ' • ${m.time}'}',
                                      icon: Icons.medication,
                                      color: const Color(0xFF2563EB),
                                      bg: const Color(0xFFDBEAFE),
                                    ),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                    apptsAsync.when(
                      loading: () => const Center(
                          child: CircularProgressIndicator(strokeWidth: 3)),
                      error: (e, st) => Center(child: Text('Erreur: $e')),
                      data: (groups) {
                        final total = groups.fold<int>(
                            0, (acc, g) => acc + g.appointments.length);

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                          children: [
                            _TotalCard(
                              title: 'Total Rendez-vous',
                              value: total.toString(),
                              subtitle: '${groups.length} utilisateur(s)',
                              icon: Icons.calendar_month,
                              gradient: const [Color(0xFF16A34A), Color(0xFF15803D)],
                            ),
                            const SizedBox(height: 12),
                            for (final g in groups)
                              _UserGroupCard(
                                title: g.userName,
                                subtitle: '${g.appointments.length} rendez-vous',
                                leadingText: g.userName,
                                children: [
                                  for (final a in g.appointments)
                                    _ItemTile(
                                      title: a.doctor,
                                      subtitle:
                                          '${a.specialty ?? ''}${a.date == null ? '' : ' • ${a.date}'}${a.time == null ? '' : ' • ${a.time}'} • ${a.location}',
                                      icon: Icons.calendar_month,
                                      color: const Color(0xFF16A34A),
                                      bg: const Color(0xFFDCFCE7),
                                    ),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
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
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(value,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(subtitle,
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserGroupCard extends StatelessWidget {
  const _UserGroupCard({
    required this.title,
    required this.subtitle,
    required this.leadingText,
    required this.children,
  });

  final String title;
  final String subtitle;
  final String leadingText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final initial =
        leadingText.isEmpty ? '?' : leadingText.characters.first.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ExpansionTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
            ),
            borderRadius: BorderRadius.circular(21),
          ),
          child: Center(
            child: Text(
              initial,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16),
            ),
          ),
        ),
        title: Text(title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle:
            Text(subtitle, style: const TextStyle(color: Colors.black54)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.bg,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bg, Colors.white],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
