import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:medassist_tn/src/domain/models/appointment.dart';
import 'package:medassist_tn/src/domain/models/medication.dart';
import 'package:medassist_tn/src/domain/models/user_profile.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfileAsync = ref.watch(userProfileProvider);
    final medicationsAsync = ref.watch(medicationsProvider);
    final appointmentsAsync = ref.watch(appointmentsProvider);

    final medications = medicationsAsync.maybeWhen(
      data: (v) => v,
      orElse: () => <Medication>[],
    );
    final appointments = appointmentsAsync.maybeWhen(
      data: (v) => v,
      orElse: () => <Appointment>[],
    );

    final now = DateTime.now();
    final currentTime = DateFormat('HH:mm').format(now);

    final todayMedications = medications
        .where((m) => m.time.compareTo(currentTime) >= 0)
        .take(3)
        .toList();

    final upcomingAppointments = appointments
        .where((a) =>
            _parseDate(a.date).isAfter(_startOfDay(now)) ||
            _isSameDay(_parseDate(a.date), now))
        .toList()
      ..sort((a, b) => _parseDate(a.date).compareTo(_parseDate(b.date)));

    final upcomingAppointmentsTop = upcomingAppointments.take(3).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFE6FFFB), Color(0xFFECFDF5)],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: const Text('MedAssist TN'),
                actions: [
                  TextButton(
                    onPressed: () async {
                      await ref.read(authControllerProvider.notifier).logout();
                      ref.invalidate(userProfileProvider);
                      ref.invalidate(medicationsProvider);
                      ref.invalidate(appointmentsProvider);
                      if (context.mounted) context.go('/auth');
                    },
                    child: const Text('Logout'),
                  )
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      _WelcomeHeader(
                          now: now, userProfileAsync: userProfileAsync),
                      const SizedBox(height: 16),
                      _QuickStats(
                        medicationsCount: medications.length,
                        appointmentsCount: appointments.length,
                        todayRemainingCount: todayMedications.length,
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 900;
                          if (!isWide) {
                            return Column(
                              children: [
                                _UpcomingMedicationsCard(
                                  todayMedications: todayMedications,
                                  onSeeAll: () => context.go('/medications'),
                                ),
                                const SizedBox(height: 16),
                                _UpcomingAppointmentsCard(
                                  upcomingAppointments: upcomingAppointmentsTop,
                                  onSeeAll: () => context.go('/appointments'),
                                ),
                              ],
                            );
                          }

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _UpcomingMedicationsCard(
                                  todayMedications: todayMedications,
                                  onSeeAll: () => context.go('/medications'),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _UpcomingAppointmentsCard(
                                  upcomingAppointments: upcomingAppointmentsTop,
                                  onSeeAll: () => context.go('/appointments'),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _QuickActions(
                        onMedications: () => context.go('/medications'),
                        onAppointments: () => context.go('/appointments'),
                        onProfile: () => context.go('/profile'),
                        onStats: () => context.go('/stats'),
                        onHeartBpm: () => context.go('/heart-bpm'),
                        onPedometer: () => context.go('/pedometer'),
                        onOcr: () => context.go('/ocr'),
                        onChat: () => context.go('/chat'),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.now, required this.userProfileAsync});

  final DateTime now;
  final AsyncValue<UserProfile?> userProfileAsync;

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat("EEEE d MMMM yyyy", 'fr').format(now);

    final greetingName = userProfileAsync.maybeWhen(
      data: (user) => (user == null || user.name.trim().isEmpty)
          ? 'Utilisateur'
          : user.name,
      orElse: () => 'Utilisateur',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bonjour, $greetingName',
          style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827)),
        ),
        const SizedBox(height: 6),
        Text(
          dateLabel,
          style: const TextStyle(fontSize: 16, color: Colors.black54),
        ),
      ],
    );
  }
}

class _QuickStats extends StatelessWidget {
  const _QuickStats({
    required this.medicationsCount,
    required this.appointmentsCount,
    required this.todayRemainingCount,
  });

  final int medicationsCount;
  final int appointmentsCount;
  final int todayRemainingCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 700;
        final children = [
          _StatCard(
            title: 'Total Médicaments',
            value: medicationsCount.toString(),
            subtitle: 'médicaments actifs',
            gradient: const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)]),
            icon: Icons.medication,
          ),
          _StatCard(
            title: 'Rendez-vous',
            value: appointmentsCount.toString(),
            subtitle: 'consultations prévues',
            gradient: const LinearGradient(
                colors: [Color(0xFF16A34A), Color(0xFF047857)]),
            icon: Icons.calendar_month,
          ),
          _StatCard(
            title: "Aujourd'hui",
            value: todayRemainingCount.toString(),
            subtitle: 'prises restantes',
            gradient: const LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)]),
            icon: Icons.notifications,
          ),
        ];

        if (!isWide) {
          return Column(
            children: [
              for (final c in children) ...[
                c,
                const SizedBox(height: 12),
              ]
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: children[0]),
            const SizedBox(width: 12),
            Expanded(child: children[1]),
            const SizedBox(width: 12),
            Expanded(child: children[2]),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.gradient,
    required this.icon,
  });

  final String title;
  final String value;
  final String subtitle;
  final Gradient gradient;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: Colors.white, size: 34),
          ),
        ],
      ),
    );
  }
}

class _UpcomingMedicationsCard extends StatelessWidget {
  const _UpcomingMedicationsCard(
      {required this.todayMedications, required this.onSeeAll});

  final List<Medication> todayMedications;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return _Card(
      headerIcon: Icons.medication,
      headerIconBg: const Color(0xFFDBEAFE),
      headerIconColor: const Color(0xFF2563EB),
      title: 'Prochains médicaments',
      description: "Vos médicaments à prendre aujourd'hui",
      onSeeAll: onSeeAll,
      seeAllLabel: 'Voir tout',
      child: todayMedications.isEmpty
          ? _EmptyState(
              icon: Icons.medication,
              message: 'Aucun médicament prévu',
              buttonLabel: 'Ajouter un médicament',
              onPressed: onSeeAll,
              buttonGradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF06B6D4)]),
            )
          : Column(
              children: [
                for (final med in todayMedications) ...[
                  _MedicationRow(med: med),
                  const SizedBox(height: 10),
                ]
              ],
            ),
    );
  }
}

class _MedicationRow extends StatelessWidget {
  const _MedicationRow({required this.med});

  final Medication med;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFEFF6FF), Color(0xFFECFEFF)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF06B6D4)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    const Icon(Icons.medication, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(med.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(med.dose,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time,
                      size: 16, color: Color(0xFF2563EB)),
                  const SizedBox(width: 4),
                  Text(med.time,
                      style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 2),
              Text(med.frequency,
                  style: const TextStyle(color: Colors.black45, fontSize: 11)),
            ],
          )
        ],
      ),
    );
  }
}

class _UpcomingAppointmentsCard extends StatelessWidget {
  const _UpcomingAppointmentsCard(
      {required this.upcomingAppointments, required this.onSeeAll});

  final List<Appointment> upcomingAppointments;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return _Card(
      headerIcon: Icons.calendar_month,
      headerIconBg: const Color(0xFFDCFCE7),
      headerIconColor: const Color(0xFF16A34A),
      title: 'Prochains rendez-vous',
      description: 'Vos consultations à venir',
      onSeeAll: onSeeAll,
      seeAllLabel: 'Voir tout',
      child: upcomingAppointments.isEmpty
          ? _EmptyState(
              icon: Icons.calendar_month,
              message: 'Aucun rendez-vous prévu',
              buttonLabel: 'Ajouter un rendez-vous',
              onPressed: onSeeAll,
              buttonGradient: const LinearGradient(
                  colors: [Color(0xFF16A34A), Color(0xFF059669)]),
            )
          : Column(
              children: [
                for (final appt in upcomingAppointments) ...[
                  _AppointmentRow(appt: appt),
                  const SizedBox(height: 10),
                ]
              ],
            ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({required this.appt});

  final Appointment appt;

  @override
  Widget build(BuildContext context) {
    final dateLabel = _getDateLabel(appt.date);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFF0FDF4), Color(0xFFECFDF5)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCFCE7)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF16A34A), Color(0xFF059669)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(appt.doctorName,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                      appt.specialty.isNotEmpty
                          ? appt.specialty
                          : appt.location,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(dateLabel,
                  style: const TextStyle(
                      color: Color(0xFF16A34A), fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(appt.time,
                  style: const TextStyle(color: Colors.black45, fontSize: 11)),
            ],
          )
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onMedications,
    required this.onAppointments,
    required this.onProfile,
    required this.onStats,
    required this.onHeartBpm,
    required this.onPedometer,
    required this.onOcr,
    required this.onChat,
  });

  final VoidCallback onMedications;
  final VoidCallback onAppointments;
  final VoidCallback onProfile;
  final VoidCallback onStats;
  final VoidCallback onHeartBpm;
  final VoidCallback onPedometer;
  final VoidCallback onOcr;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return _CardPlain(
      title: 'Actions rapides',
      description: 'Accédez rapidement à vos fonctionnalités',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          final crossAxisCount = isWide ? 4 : 2;

          return GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.1,
            children: [
              _ActionTile(
                label: 'Médicaments',
                icon: Icons.medication,
                iconBg: const Color(0xFFDBEAFE),
                iconColor: const Color(0xFF2563EB),
                onPressed: onMedications,
              ),
              _ActionTile(
                label: 'Rendez-vous',
                icon: Icons.calendar_month,
                iconBg: const Color(0xFFDCFCE7),
                iconColor: const Color(0xFF16A34A),
                onPressed: onAppointments,
              ),
              _ActionTile(
                label: 'BPM',
                icon: Icons.favorite_rounded,
                iconBg: const Color(0xFFFEE2E2),
                iconColor: const Color(0xFFEF4444),
                onPressed: onHeartBpm,
              ),
              _ActionTile(
                label: 'Pas',
                icon: Icons.directions_walk,
                iconBg: const Color(0xFFE0F2FE),
                iconColor: const Color(0xFF0284C7),
                onPressed: onPedometer,
              ),
              _ActionTile(
                label: 'Scanner',
                icon: Icons.document_scanner,
                iconBg: const Color(0xFFFEF3C7),
                iconColor: const Color(0xFFD97706),
                onPressed: onOcr,
              ),
              _ActionTile(
                label: 'Chat',
                icon: Icons.chat_bubble_outline,
                iconBg: const Color(0xFFE0E7FF),
                iconColor: const Color(0xFF4338CA),
                onPressed: onChat,
              ),
              _ActionTile(
                label: 'Profil',
                icon: Icons.person,
                iconBg: const Color(0xFFEDE9FE),
                iconColor: const Color(0xFF7C3AED),
                onPressed: onProfile,
              ),
              _ActionTile(
                label: 'Statistiques',
                icon: Icons.trending_up,
                iconBg: const Color(0xFFFFEDD5),
                iconColor: const Color(0xFFEA580C),
                onPressed: onStats,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.all(14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: iconBg, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.headerIcon,
    required this.headerIconBg,
    required this.headerIconColor,
    required this.title,
    required this.description,
    required this.onSeeAll,
    required this.seeAllLabel,
    required this.child,
  });

  final IconData headerIcon;
  final Color headerIconBg;
  final Color headerIconColor;
  final String title;
  final String description;
  final VoidCallback onSeeAll;
  final String seeAllLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: headerIconBg,
                              borderRadius: BorderRadius.circular(12)),
                          child: Icon(headerIcon,
                              size: 18, color: headerIconColor),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(description,
                        style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: onSeeAll,
                child: Text(seeAllLabel),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _CardPlain extends StatelessWidget {
  const _CardPlain(
      {required this.title, required this.description, required this.child});

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(description, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
    required this.buttonGradient,
  });

  final IconData icon;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;
  final Gradient buttonGradient;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6), shape: BoxShape.circle),
            child: Icon(icon, size: 34, color: Colors.black26),
          ),
          const SizedBox(height: 10),
          Text(message, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          DecoratedBox(
            decoration: BoxDecoration(
                gradient: buttonGradient,
                borderRadius: BorderRadius.circular(12)),
            child: FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 18),
                  const SizedBox(width: 6),
                  Text(buttonLabel),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

DateTime _parseDate(String isoDate) {
  return DateTime.parse(isoDate);
}

DateTime _startOfDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _getDateLabel(String dateString) {
  final date = _parseDate(dateString);
  final now = DateTime.now();
  if (_isSameDay(date, now)) return "Aujourd'hui";
  if (_isSameDay(date, now.add(const Duration(days: 1)))) return 'Demain';
  return DateFormat('dd MMM yyyy', 'fr').format(date);
}
