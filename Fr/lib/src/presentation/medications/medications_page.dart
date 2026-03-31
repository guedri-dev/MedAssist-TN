import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/domain/models/medication.dart';
import 'package:medassist_tn/src/notifications/notification_providers.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

class MedicationsPage extends ConsumerWidget {
  const MedicationsPage({super.key});

  static const _frequencyOrder = [
    '1 fois/jour',
    '2 fois/jour',
    '3 fois/jour',
    'Chaque semaine',
    'Au besoin',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medsAsync = ref.watch(medicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Médicaments'),
      ),
      body: medsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Erreur: $e')),
        data: (medications) {
          final grouped = <String, List<Medication>>{};
          for (final med in medications) {
            grouped.putIfAbsent(med.frequency, () => []).add(med);
          }

          final sortedFrequencies = grouped.keys.toList()
            ..sort((a, b) {
              final ia = _frequencyOrder.indexOf(a);
              final ib = _frequencyOrder.indexOf(b);
              if (ia == -1 && ib == -1) return a.compareTo(b);
              if (ia == -1) return 1;
              if (ib == -1) return -1;
              return ia.compareTo(ib);
            });

          final dailyCount =
              medications.where((m) => m.frequency.contains('jour')).length;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(medicationsProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Header(
                  total: medications.length,
                  daily: dailyCount,
                  frequencies: grouped.keys.length,
                  onAdd: () => _openMedicationDialog(context, ref),
                ),
                const SizedBox(height: 16),
                if (medications.isEmpty)
                  _EmptyState(
                    onAdd: () => _openMedicationDialog(context, ref),
                  )
                else
                  for (final frequency in sortedFrequencies) ...[
                    _FrequencySection(
                      frequency: frequency,
                      items: (grouped[frequency] ?? [])
                        ..sort((a, b) => a.time.compareTo(b.time)),
                      onEdit: (med) =>
                          _openMedicationDialog(context, ref, editing: med),
                      onDelete: (med) =>
                          _deleteMedication(context, ref, med.id),
                    ),
                    const SizedBox(height: 18),
                  ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openMedicationDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }

  Future<void> _deleteMedication(
      BuildContext context, WidgetRef ref, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer'),
        content:
            const Text('Êtes-vous sûr de vouloir supprimer ce médicament?'),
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
        await ref.read(medicationApiProvider).deleteById(token: token, id: id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(res.isSuccess
                ? 'Médicament supprimé'
                : (res.error ?? 'Erreur'))),
      );
    }

    ref.invalidate(medicationsProvider);
  }

  Future<void> _openMedicationDialog(BuildContext context, WidgetRef ref,
      {Medication? editing}) async {
    await showDialog<void>(
      context: context,
      builder: (context) => _MedicationDialog(editing: editing),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.total,
      required this.daily,
      required this.frequencies,
      required this.onAdd});

  final int total;
  final int daily;
  final int frequencies;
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
                  Text('Mes Médicaments',
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('Gérez vos traitements et rappels quotidiens',
                      style: TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
            )
          ],
        ),
        const SizedBox(height: 16),
        if (total > 0)
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 700;
              final children = [
                _StatTile(
                    title: 'Total',
                    value: total.toString(),
                    icon: Icons.medication,
                    color: const Color(0xFF2563EB)),
                _StatTile(
                    title: 'Quotidiens',
                    value: daily.toString(),
                    icon: Icons.calendar_month,
                    color: const Color(0xFF7C3AED)),
                _StatTile(
                    title: 'Fréquences',
                    value: frequencies.toString(),
                    icon: Icons.access_time,
                    color: const Color(0xFF06B6D4)),
              ];
              if (!isWide) {
                return Column(
                  children: [
                    for (final c in children) ...[
                      c,
                      const SizedBox(height: 10),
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
          ),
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
            const Icon(Icons.medication, size: 64, color: Color(0xFF2563EB)),
            const SizedBox(height: 12),
            const Text('Aucun médicament enregistré',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              "Commencez à suivre vos traitements pour ne jamais oublier une prise",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Ajouter')),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _FrequencySection extends StatelessWidget {
  const _FrequencySection(
      {required this.frequency,
      required this.items,
      required this.onEdit,
      required this.onDelete});

  final String frequency;
  final List<Medication> items;
  final ValueChanged<Medication> onEdit;
  final ValueChanged<Medication> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
                height: 4,
                width: 44,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    color: const Color(0xFF2563EB))),
            const SizedBox(width: 10),
            Text(frequency.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(99)),
              child: Text(items.length.toString(),
                  style: const TextStyle(
                      color: Color(0xFF1D4ED8), fontWeight: FontWeight.bold)),
            )
          ],
        ),
        const SizedBox(height: 10),
        for (final med in items) ...[
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                  backgroundColor: Color(0xFF2563EB),
                  child: Icon(Icons.medication, color: Colors.white)),
              title: Text(med.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${med.dose}  •  ${med.frequency}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: Color(0xFF2563EB)),
                      Text(med.time,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                      onPressed: () => onEdit(med),
                      icon: const Icon(Icons.edit)),
                  IconButton(
                      onPressed: () => onDelete(med),
                      icon: const Icon(Icons.delete, color: Colors.red)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MedicationDialog extends ConsumerStatefulWidget {
  const _MedicationDialog({this.editing});

  final Medication? editing;

  @override
  ConsumerState<_MedicationDialog> createState() => _MedicationDialogState();
}

class _MedicationDialogState extends ConsumerState<_MedicationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _dose;
  late final TextEditingController _time;
  String _frequency = '1 fois/jour';
  bool _saving = false;

  ({int hour, int minute})? _parseTime(String raw) {
    final v = raw.trim();
    final parts = v.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    if (h < 0 || h > 23) return null;
    if (m < 0 || m > 59) return null;
    return (hour: h, minute: m);
  }

  int _notificationIdFromMedicationId(String id) {
    return id.hashCode & 0x7fffffff;
  }

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.editing?.name ?? '');
    _dose = TextEditingController(text: widget.editing?.dose ?? '');
    _time = TextEditingController(text: widget.editing?.time ?? '');
    _frequency = widget.editing?.frequency ?? '1 fois/jour';
  }

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.editing == null
          ? 'Nouveau médicament'
          : 'Modifier le médicament'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration:
                    const InputDecoration(labelText: 'Nom du médicament'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dose,
                decoration: const InputDecoration(labelText: 'Dosage'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _time,
                decoration:
                    const InputDecoration(labelText: 'Heure de prise (HH:mm)'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _frequency,
                decoration: const InputDecoration(labelText: 'Fréquence'),
                items: const [
                  DropdownMenuItem(
                      value: '1 fois/jour', child: Text('1 fois par jour')),
                  DropdownMenuItem(
                      value: '2 fois/jour', child: Text('2 fois par jour')),
                  DropdownMenuItem(
                      value: '3 fois/jour', child: Text('3 fois par jour')),
                  DropdownMenuItem(
                      value: 'Chaque semaine', child: Text('Chaque semaine')),
                  DropdownMenuItem(
                      value: 'Au besoin', child: Text('Au besoin')),
                ],
                onChanged: (v) =>
                    setState(() => _frequency = v ?? '1 fois/jour'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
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
                    'name': _name.text.trim(),
                    'dose': _dose.text.trim(),
                    'time': _time.text.trim(),
                    'frequency': _frequency,
                  };

                  final api = ref.read(medicationApiProvider);
                  final res = widget.editing == null
                      ? await api.create(token: token, payload: payload)
                      : await api.update(
                          token: token,
                          id: widget.editing!.id,
                          payload: payload);

                  ref.invalidate(medicationsProvider);

                  if (res.isSuccess && res.data != null) {
                    final parsed = _parseTime(res.data!.time);
                    if (parsed != null) {
                      await ref
                          .read(notificationServiceProvider)
                          .scheduleMedicationDaily(
                            id: _notificationIdFromMedicationId(res.data!.id),
                            title: 'Rappel médicament',
                            body: '${res.data!.name} • ${res.data!.dose}',
                            hour: parsed.hour,
                            minute: parsed.minute,
                          );
                    }
                  }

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
