import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/onboarding/onboarding_providers.dart';

class OnboardingAppointmentsPage extends ConsumerStatefulWidget {
  const OnboardingAppointmentsPage({super.key});

  @override
  ConsumerState<OnboardingAppointmentsPage> createState() =>
      _OnboardingAppointmentsPageState();
}

class _OnboardingAppointmentsPageState
    extends ConsumerState<OnboardingAppointmentsPage> {
  final _doctor = TextEditingController();
  final _specialty = TextEditingController();
  final _date = TextEditingController();
  final _time = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();

  bool _saving = false;

  final List<Map<String, dynamic>> _appointments = [];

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

  void _add() {
    if (_doctor.text.trim().isEmpty ||
        _specialty.text.trim().isEmpty ||
        _date.text.trim().isEmpty ||
        _time.text.trim().isEmpty ||
        _location.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Veuillez remplir tous les champs obligatoires')));
      return;
    }

    setState(() {
      _appointments.add({
        'doctor': _doctor.text.trim(),
        'specialty': _specialty.text.trim(),
        'date': _date.text.trim(),
        'time': _time.text.trim(),
        'location': _location.text.trim(),
        'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      });
      _doctor.clear();
      _specialty.clear();
      _date.clear();
      _time.clear();
      _location.clear();
      _notes.clear();
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Rendez-vous ajouté')));
  }

  Future<void> _finish({required bool skip}) async {
    setState(() => _saving = true);
    try {
      final token = await ref.read(authRepositoryProvider).getToken();
      if (token == null || token.isEmpty) return;

      if (!skip) {
        for (final appt in _appointments) {
          await ref
              .read(appointmentApiProvider)
              .create(token: token, payload: appt);
        }
      }

      ref.invalidate(appointmentsProvider);

      await ref.read(onboardingStorageProvider).setCompleted(true);
      ref.invalidate(onboardingCompletedProvider);

      if (mounted) {
        if (!skip && _appointments.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:
                  Text('${_appointments.length} rendez-vous enregistré(s)')));
        }
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Configuration terminée ! Bienvenue')));
        context.go('/dashboard');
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
                      colorA: Color(0xFF16A34A),
                      colorB: Color(0xFF059669),
                      icon: Icons.calendar_month,
                      title: 'Vos rendez-vous 📅',
                      subtitle:
                          'Planifiez vos prochaines consultations médicales',
                    ),
                    const SizedBox(height: 18),
                    const _ProgressIndicatorRow(step: 3),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final twoCols = constraints.maxWidth >= 900;
                        final form = _AppointmentForm(
                          doctor: _doctor,
                          specialty: _specialty,
                          date: _date,
                          time: _time,
                          location: _location,
                          notes: _notes,
                          onAdd: _saving ? null : _add,
                        );

                        final list = _AppointmentList(
                          items: _appointments,
                          onRemove: _saving
                              ? null
                              : (index) {
                                  setState(() {
                                    _appointments.removeAt(index);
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
                              : () => context.go('/onboarding/medications'),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Retour'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: _saving ? null : () => _finish(skip: true),
                          child: const Text('Passer cette étape'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed:
                                _saving ? null : () => _finish(skip: false),
                            icon: _saving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.check),
                            label: const Text('Terminer la configuration'),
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

class _AppointmentForm extends StatelessWidget {
  const _AppointmentForm({
    required this.doctor,
    required this.specialty,
    required this.date,
    required this.time,
    required this.location,
    required this.notes,
    required this.onAdd,
  });

  final TextEditingController doctor;
  final TextEditingController specialty;
  final TextEditingController date;
  final TextEditingController time;
  final TextEditingController location;
  final TextEditingController notes;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Ajouter un rendez-vous',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Remplissez les informations ci-dessous',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            TextField(
              controller: doctor,
              decoration: const InputDecoration(
                  labelText: 'Nom du médecin', prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: specialty,
              decoration: const InputDecoration(
                  labelText: 'Spécialité',
                  prefixIcon: Icon(Icons.local_hospital)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: date,
                    decoration: const InputDecoration(
                        labelText: 'Date (yyyy-MM-dd)',
                        prefixIcon: Icon(Icons.calendar_month)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: time,
                    decoration: const InputDecoration(
                        labelText: 'Heure (HH:mm)',
                        prefixIcon: Icon(Icons.access_time)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: location,
              decoration: const InputDecoration(
                  labelText: 'Lieu', prefixIcon: Icon(Icons.place)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notes,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                  labelText: 'Notes (optionnel)',
                  prefixIcon: Icon(Icons.description)),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter ce rendez-vous'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentList extends StatelessWidget {
  const _AppointmentList({required this.items, required this.onRemove});

  final List<Map<String, dynamic>> items;
  final void Function(int index)? onRemove;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('d MMM yyyy', 'fr');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Rendez-vous ajoutés (${items.length})',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              items.isEmpty
                  ? 'Aucun rendez-vous ajouté pour le moment'
                  : 'Vous pouvez toujours en ajouter plus tard',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Column(
                  children: [
                    Icon(Icons.calendar_month,
                        size: 48, color: Color(0xFF16A34A)),
                    SizedBox(height: 10),
                    Text('Ajoutez votre premier rendez-vous',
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
                    final appt = items[index];
                    final date =
                        DateTime.tryParse(appt['date']?.toString() ?? '');
                    final dateLabel = date == null
                        ? (appt['date']?.toString() ?? '')
                        : df.format(date);
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: const Color(0xFFECFDF5),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Row(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(right: 10),
                            child: Icon(Icons.medical_services,
                                color: Color(0xFF16A34A)),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(appt['doctor']?.toString() ?? '',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(appt['specialty']?.toString() ?? '',
                                    style:
                                        const TextStyle(color: Colors.black54)),
                                const SizedBox(height: 2),
                                Text('$dateLabel - ${appt['time']}',
                                    style: const TextStyle(
                                        color: Colors.black45, fontSize: 12)),
                                Text(appt['location']?.toString() ?? '',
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
          bar(const Color(0xFF22C55E)),
          Row(children: [
            circle(text: '✓', bg: const Color(0xFF22C55E), fg: Colors.white),
            const SizedBox(width: 8),
            const Text('Médicaments',
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: Color(0xFF16A34A)))
          ]),
          bar(const Color(0xFF10B981)),
          Row(children: [
            circle(text: '3', bg: const Color(0xFF16A34A), fg: Colors.white),
            const SizedBox(width: 8),
            const Text('Rendez-vous',
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: Color(0xFF16A34A)))
          ]),
        ],
      ),
    );
  }
}
