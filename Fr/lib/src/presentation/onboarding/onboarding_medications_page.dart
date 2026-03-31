import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/notifications/notification_providers.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';

class OnboardingMedicationsPage extends ConsumerStatefulWidget {
  const OnboardingMedicationsPage({super.key});

  @override
  ConsumerState<OnboardingMedicationsPage> createState() =>
      _OnboardingMedicationsPageState();
}

class _OnboardingMedicationsPageState
    extends ConsumerState<OnboardingMedicationsPage> {
  final _name = TextEditingController();
  final _dose = TextEditingController();
  final _time = TextEditingController();
  String _frequency = '1 fois/jour';

  bool _saving = false;

  final List<Map<String, dynamic>> _medications = [];

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    _time.dispose();
    super.dispose();
  }

  void _add() {
    if (_name.text.trim().isEmpty ||
        _dose.text.trim().isEmpty ||
        _time.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez remplir tous les champs')));
      return;
    }

    setState(() {
      _medications.add({
        'name': _name.text.trim(),
        'dose': _dose.text.trim(),
        'time': _time.text.trim(),
        'frequency': _frequency,
      });
      _name.clear();
      _dose.clear();
      _time.clear();
      _frequency = '1 fois/jour';
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Médicament ajouté')));
  }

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

  Future<void> _continue() async {
    setState(() => _saving = true);
    try {
      final token = await ref.read(authRepositoryProvider).getToken();
      if (token == null || token.isEmpty) return;

      for (final med in _medications) {
        final res = await ref
            .read(medicationApiProvider)
            .create(token: token, payload: med);
        if (res.isSuccess && res.data != null) {
          final parsed = _parseTime(res.data!.time);
          if (parsed != null) {
            await ref.read(notificationServiceProvider).scheduleMedicationDaily(
                  id: _notificationIdFromMedicationId(res.data!.id),
                  title: 'Rappel médicament',
                  body: '${res.data!.name} • ${res.data!.dose}',
                  hour: parsed.hour,
                  minute: parsed.minute,
                );
          }
        }
      }

      ref.invalidate(medicationsProvider);

      if (mounted) {
        if (_medications.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:
                  Text('${_medications.length} médicament(s) enregistré(s)')));
        }
        context.go('/onboarding/appointments');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ListView(
                  children: [
                    const _OnboardingHeader(
                      colorA: Color(0xFF2563EB),
                      colorB: Color(0xFF06B6D4),
                      icon: Icons.medication,
                      title: 'Vos médicaments 💊',
                      subtitle:
                          'Ajoutez les médicaments que vous prenez actuellement',
                    ),
                    const SizedBox(height: 18),
                    const _ProgressIndicatorRow(step: 2),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final twoCols = constraints.maxWidth >= 900;
                        final form = _MedicationForm(
                          name: _name,
                          dose: _dose,
                          time: _time,
                          frequency: _frequency,
                          onFrequencyChanged: (v) =>
                              setState(() => _frequency = v),
                          onAdd: _saving ? null : _add,
                        );

                        final list = _MedicationList(
                          items: _medications,
                          onRemove: _saving
                              ? null
                              : (index) {
                                  setState(() {
                                    _medications.removeAt(index);
                                  });
                                },
                        );

                        if (!twoCols) {
                          return Column(
                            children: [
                              form,
                              const SizedBox(height: 12),
                              list,
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: form),
                            const SizedBox(width: 12),
                            Expanded(child: list),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _saving
                              ? null
                              : () => context.go('/onboarding/profile'),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Retour'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () => context.go('/onboarding/appointments'),
                          child: const Text('Passer cette étape'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _saving ? null : _continue,
                            icon: _saving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.arrow_forward),
                            label: const Text('Continuer'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MedicationForm extends StatelessWidget {
  const _MedicationForm({
    required this.name,
    required this.dose,
    required this.time,
    required this.frequency,
    required this.onFrequencyChanged,
    required this.onAdd,
  });

  final TextEditingController name;
  final TextEditingController dose;
  final TextEditingController time;
  final String frequency;
  final ValueChanged<String> onFrequencyChanged;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Ajouter un médicament',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Remplissez les informations ci-dessous',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            TextField(
              controller: name,
              decoration: const InputDecoration(
                  labelText: 'Nom du médicament',
                  prefixIcon: Icon(Icons.medication)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dose,
              decoration: const InputDecoration(
                  labelText: 'Dosage', prefixIcon: Icon(Icons.science)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: time,
              decoration: const InputDecoration(
                  labelText: 'Heure de prise (HH:mm)',
                  prefixIcon: Icon(Icons.access_time)),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: frequency,
              decoration: const InputDecoration(
                  labelText: 'Fréquence', prefixIcon: Icon(Icons.repeat)),
              items: const [
                DropdownMenuItem(
                    value: '1 fois/jour', child: Text('1 fois par jour')),
                DropdownMenuItem(
                    value: '2 fois/jour', child: Text('2 fois par jour')),
                DropdownMenuItem(
                    value: '3 fois/jour', child: Text('3 fois par jour')),
                DropdownMenuItem(
                    value: 'Chaque semaine', child: Text('Chaque semaine')),
                DropdownMenuItem(value: 'Au besoin', child: Text('Au besoin')),
              ],
              onChanged: onAdd == null
                  ? null
                  : (v) => onFrequencyChanged(v ?? '1 fois/jour'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter ce médicament'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicationList extends StatelessWidget {
  const _MedicationList({required this.items, required this.onRemove});

  final List<Map<String, dynamic>> items;
  final void Function(int index)? onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Médicaments ajoutés (${items.length})',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              items.isEmpty
                  ? 'Aucun médicament ajouté pour le moment'
                  : 'Vous pouvez toujours en ajouter plus tard',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Column(
                  children: [
                    Icon(Icons.medication, size: 48, color: Color(0xFF2563EB)),
                    SizedBox(height: 10),
                    Text('Ajoutez votre premier médicament',
                        style: TextStyle(color: Colors.black54)),
                  ],
                ),
              )
            else
              SizedBox(
                height: 360,
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final med = items[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: const Color(0xFFEFF6FF),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(med['name']?.toString() ?? '',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text('${med['dose']} - ${med['time']}',
                                    style:
                                        const TextStyle(color: Colors.black54)),
                                const SizedBox(height: 2),
                                Text(med['frequency']?.toString() ?? '',
                                    style: const TextStyle(
                                        color: Colors.black45, fontSize: 12)),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: onRemove == null
                                ? null
                                : () => onRemove!(index),
                            icon: const Icon(Icons.delete, color: Colors.red),
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({
    required this.colorA,
    required this.colorB,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final Color colorA;
  final Color colorB;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [colorA, colorB]),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 10)),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 12),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, fontSize: 16)),
      ],
    );
  }
}

class _ProgressIndicatorRow extends StatelessWidget {
  const _ProgressIndicatorRow({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    Widget circle(
        {required String text, required Color bg, required Color fg}) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bg,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 12,
                offset: const Offset(0, 8))
          ],
        ),
        alignment: Alignment.center,
        child: Text(text,
            style: TextStyle(color: fg, fontWeight: FontWeight.bold)),
      );
    }

    Widget bar(Color color) {
      return Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(99)));
    }

    return Center(
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          Row(children: [
            circle(text: '✓', bg: const Color(0xFF22C55E), fg: Colors.white),
            const SizedBox(width: 8),
            const Text('Profil',
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: Color(0xFF16A34A)))
          ]),
          bar(const Color(0xFF3B82F6)),
          Row(children: [
            circle(text: '2', bg: const Color(0xFF2563EB), fg: Colors.white),
            const SizedBox(width: 8),
            const Text('Médicaments',
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: Color(0xFF2563EB)))
          ]),
          bar(const Color(0xFFD1D5DB)),
          Row(children: [
            circle(text: '3', bg: const Color(0xFFD1D5DB), fg: Colors.black54),
            const SizedBox(width: 8),
            const Text('Rendez-vous', style: TextStyle(color: Colors.black45))
          ]),
        ],
      ),
    );
  }
}
