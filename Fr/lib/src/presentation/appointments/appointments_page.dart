import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:medassist_tn/src/domain/models/appointment.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

class AppointmentsPage extends ConsumerWidget {
  const AppointmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apptsAsync = ref.watch(appointmentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mes Rendez-vous')),
      body: apptsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erreur: $e')),
        data: (appointments) {
          final sorted = [...appointments]
            ..sort((a, b) => _dateTime(a).compareTo(_dateTime(b)));
          final upcoming = sorted.where((a) => !_isPast(a)).toList();
          final past = sorted.where(_isPast).toList();

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(appointmentsProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Header(
                  total: sorted.length,
                  upcoming: upcoming.length,
                  past: past.length,
                  onAdd: () => _openDialog(context, ref),
                ),
                const SizedBox(height: 16),
                if (sorted.isEmpty)
                  _EmptyState(onAdd: () => _openDialog(context, ref))
                else ...[
                  if (upcoming.isNotEmpty) ...[
                    _SectionTitle(
                      title: 'Rendez-vous à venir',
                      count: upcoming.length,
                      color: const Color(0xFF16A34A),
                    ),
                    const SizedBox(height: 10),
                    for (final appt in upcoming) ...[
                      _AppointmentCard(
                        appt: appt,
                        badge: _badgeFor(appt),
                        onEdit: () => _openDialog(context, ref, editing: appt),
                        onDelete: () => _delete(context, ref, appt.id),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 18),
                  ],
                  if (past.isNotEmpty) ...[
                    _SectionTitle(
                      title: 'Historique',
                      count: past.length,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 10),
                    for (final appt in past) ...[
                      _PastAppointmentTile(
                        appt: appt,
                        onDelete: () => _delete(context, ref, appt.id),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ],
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  static DateTime _dateTime(Appointment a) {
    final date = DateTime.parse(a.date);
    final parts = a.time.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(date.year, date.month, date.day, h, m);
  }

  static bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  static bool _isTomorrow(DateTime d) {
    final t = DateTime.now().add(const Duration(days: 1));
    return d.year == t.year && d.month == t.month && d.day == t.day;
  }

  static bool _isPast(Appointment a) {
    final dt = _dateTime(a);
    if (_isToday(dt)) return false;
    return dt.isBefore(DateTime.now());
  }

  static _Badge _badgeFor(Appointment a) {
    final d = DateTime.parse(a.date);
    if (_isToday(d)) {
      return const _Badge(
          label: "Aujourd'hui", bg: Color(0xFFFEE2E2), fg: Color(0xFFB91C1C));
    }
    if (_isTomorrow(d)) {
      return const _Badge(
          label: 'Demain', bg: Color(0xFFFFEDD5), fg: Color(0xFFC2410C));
    }
    return const _Badge(
        label: 'À venir', bg: Color(0xFFDCFCE7), fg: Color(0xFF15803D));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer'),
        content:
            const Text('Êtes-vous sûr de vouloir supprimer ce rendez-vous?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Supprimer')),
        ],
      ),
    );

    if (confirm != true) return;

    final token = await ref.read(authRepositoryProvider).getToken();
    if (token == null || token.isEmpty) return;

    final res =
        await ref.read(appointmentApiProvider).deleteById(token: token, id: id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(res.isSuccess
                ? 'Rendez-vous supprimé'
                : (res.error ?? 'Erreur'))),
      );
    }
    ref.invalidate(appointmentsProvider);
  }

  Future<void> _openDialog(BuildContext context, WidgetRef ref,
      {Appointment? editing}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _AppointmentDialog(editing: editing),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.total,
      required this.upcoming,
      required this.past,
      required this.onAdd});

  final int total;
  final int upcoming;
  final int past;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mes Rendez-vous',
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Gérez vos consultations médicales',
                      style: TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter')),
          ],
        ),
        const SizedBox(height: 16),
        if (total > 0)
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 700;
              final tiles = [
                _StatTile(
                    title: 'Total',
                    value: total.toString(),
                    icon: Icons.calendar_month,
                    color: const Color(0xFF16A34A)),
                _StatTile(
                    title: 'À venir',
                    value: upcoming.toString(),
                    icon: Icons.check_circle,
                    color: const Color(0xFF2563EB)),
                _StatTile(
                    title: 'Passés',
                    value: past.toString(),
                    icon: Icons.medical_services,
                    color: const Color(0xFF7C3AED)),
              ];

              if (!isWide) {
                return Column(
                  children: [
                    for (final t in tiles) ...[
                      t,
                      const SizedBox(height: 10),
                    ]
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: tiles[0]),
                  const SizedBox(width: 12),
                  Expanded(child: tiles[1]),
                  const SizedBox(width: 12),
                  Expanded(child: tiles[2]),
                ],
              );
            },
          )
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(
      {required this.title,
      required this.value,
      required this.icon,
      required this.color});

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
            colors: [color.withOpacity(0.95), color.withOpacity(0.80)]),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 14,
              offset: const Offset(0, 8)),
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
                      fontSize: 26,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          Icon(icon, color: Colors.white.withOpacity(0.9), size: 34),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Icon(Icons.calendar_month,
                size: 64, color: Color(0xFF16A34A)),
            const SizedBox(height: 12),
            const Text('Aucun rendez-vous planifié',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              "Organisez vos consultations médicales pour un meilleur suivi de votre santé",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Planifier')),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(
      {required this.title, required this.count, required this.color});

  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            height: 4,
            width: 44,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99), color: color)),
        const SizedBox(width: 10),
        Text(title.toUpperCase(),
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black.withOpacity(0.75))),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(99)),
          child: Text(count.toString(),
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        )
      ],
    );
  }
}

class _Badge {
  const _Badge({required this.label, required this.bg, required this.fg});
  final String label;
  final Color bg;
  final Color fg;
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appt,
    required this.badge,
    required this.onEdit,
    required this.onDelete,
  });

  final Appointment appt;
  final _Badge badge;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(appt.date);
    final dateLabel = DateFormat('EEE d MMM yyyy', 'fr').format(date);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFF16A34A),
                  child: Icon(Icons.medical_services, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(appt.doctorName,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: badge.bg,
                                borderRadius: BorderRadius.circular(99)),
                            child: Text(badge.label,
                                style: TextStyle(
                                    color: badge.fg,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(appt.specialty,
                          style: const TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                IconButton(onPressed: onEdit, icon: const Icon(Icons.edit)),
                IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, color: Colors.red)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _InfoChip(
                    icon: Icons.calendar_month,
                    label: dateLabel,
                    color: const Color(0xFF2563EB)),
                _InfoChip(
                    icon: Icons.access_time,
                    label: appt.time,
                    color: const Color(0xFF7C3AED)),
                _InfoChip(
                    icon: Icons.place,
                    label: appt.location,
                    color: const Color(0xFFEA580C)),
              ],
            ),
            if (appt.notes != null && appt.notes!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.description,
                        size: 16, color: Colors.black54),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(appt.notes!,
                            style: const TextStyle(color: Colors.black54))),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(
      {required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: color.withOpacity(0.10),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _PastAppointmentTile extends StatelessWidget {
  const _PastAppointmentTile({required this.appt, required this.onDelete});
  final Appointment appt;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(appt.date);
    final dateLabel = DateFormat('d MMM yyyy', 'fr').format(date);
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE5E7EB),
          child: Icon(Icons.medical_services, color: Colors.black54),
        ),
        title: Text(appt.doctorName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${appt.specialty} • $dateLabel • ${appt.time}'),
        trailing: IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete, color: Colors.red)),
      ),
    );
  }
}

class _AppointmentDialog extends ConsumerStatefulWidget {
  const _AppointmentDialog({this.editing});

  final Appointment? editing;

  @override
  ConsumerState<_AppointmentDialog> createState() => _AppointmentDialogState();
}

class _AppointmentDialogState extends ConsumerState<_AppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _doctor;
  late final TextEditingController _specialty;
  late final TextEditingController _date;
  late final TextEditingController _time;
  late final TextEditingController _location;
  late final TextEditingController _notes;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _doctor = TextEditingController(text: widget.editing?.doctor ?? '');
    _specialty = TextEditingController(text: widget.editing?.specialty ?? '');
    _date = TextEditingController(text: widget.editing?.date ?? '');
    _time = TextEditingController(text: widget.editing?.time ?? '');
    _location = TextEditingController(text: widget.editing?.location ?? '');
    _notes = TextEditingController(text: widget.editing?.notes ?? '');
  }

  @override
  void dispose() {
    _doctor.dispose();
    _specialty.dispose();
    _date.dispose();
    _time.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.editing == null
          ? 'Nouveau rendez-vous'
          : 'Modifier le rendez-vous'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _doctor,
                  decoration:
                      const InputDecoration(labelText: 'Nom du médecin'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _specialty,
                  decoration: const InputDecoration(labelText: 'Spécialité'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _date,
                        decoration: const InputDecoration(
                            labelText: 'Date (yyyy-MM-dd)'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Champ requis'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _time,
                        decoration:
                            const InputDecoration(labelText: 'Heure (HH:mm)'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Champ requis'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(labelText: 'Lieu'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notes,
                  decoration:
                      const InputDecoration(labelText: 'Notes (optionnel)'),
                  minLines: 3,
                  maxLines: 6,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Annuler')),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  setState(() => _saving = true);
                  final token =
                      await ref.read(authRepositoryProvider).getToken();
                  if (token == null || token.isEmpty) {
                    if (context.mounted) Navigator.of(context).pop();
                    return;
                  }

                  final payload = {
                    'doctor': _doctor.text.trim(),
                    'specialty': _specialty.text.trim(),
                    'date': _date.text.trim(),
                    'time': _time.text.trim(),
                    'location': _location.text.trim(),
                    'notes':
                        _notes.text.trim().isEmpty ? null : _notes.text.trim(),
                  };

                  final api = ref.read(appointmentApiProvider);
                  final res = widget.editing == null
                      ? await api.create(token: token, payload: payload)
                      : await api.update(
                          token: token,
                          id: widget.editing!.id,
                          payload: payload);

                  ref.invalidate(appointmentsProvider);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(res.isSuccess
                              ? 'Enregistré avec succès'
                              : (res.error ?? 'Erreur'))),
                    );
                    Navigator.of(context).pop();
                  }
                },
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Text(widget.editing == null ? 'Ajouter' : 'Modifier'),
        )
      ],
    );
  }
}
