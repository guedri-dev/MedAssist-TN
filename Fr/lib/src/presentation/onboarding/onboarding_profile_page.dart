import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/profile/profile_providers.dart';

class OnboardingProfilePage extends ConsumerStatefulWidget {
  const OnboardingProfilePage({super.key});

  @override
  ConsumerState<OnboardingProfilePage> createState() => _OnboardingProfilePageState();
}

class _OnboardingProfilePageState extends ConsumerState<OnboardingProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _age = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _age.dispose();
    super.dispose();
  }

  void _fillIfEmpty({required String name, required String email, int? age}) {
    if (_name.text.isEmpty) _name.text = name;
    if (_email.text.isEmpty) _email.text = email;
    if (_age.text.isEmpty && age != null) _age.text = age.toString();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProfileProvider);
    final saving = ref.watch(profileControllerProvider).isSaving;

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
              constraints: const BoxConstraints(maxWidth: 820),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: userAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text('Erreur: $e')),
                  data: (user) {
                    _fillIfEmpty(
                      name: user?.name ?? '',
                      email: user?.email ?? '',
                      age: user?.age,
                    );

                    return ListView(
                      children: [
                        const SizedBox(height: 6),
                        const _OnboardingHeader(
                          colorA: Color(0xFF2563EB),
                          colorB: Color(0xFF06B6D4),
                          icon: Icons.medication,
                          title: 'Bienvenue sur MedAssist TN 👋',
                          subtitle: 'Commençons par compléter votre profil',
                        ),
                        const SizedBox(height: 18),
                        const _ProgressIndicatorRow(step: 1),
                        const SizedBox(height: 18),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Vos informations personnelles',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Ces informations nous aideront à personnaliser votre expérience',
                                    style: TextStyle(color: Colors.black54),
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _name,
                                    decoration: const InputDecoration(
                                      labelText: 'Nom complet',
                                      prefixIcon: Icon(Icons.person),
                                    ),
                                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _email,
                                    decoration: const InputDecoration(
                                      labelText: 'Adresse email',
                                      prefixIcon: Icon(Icons.mail),
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Email requis' : null,
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    controller: _age,
                                    decoration: const InputDecoration(
                                      labelText: 'Âge',
                                      prefixIcon: Icon(Icons.calendar_month),
                                    ),
                                    keyboardType: TextInputType.number,
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) return 'Âge requis';
                                      final n = int.tryParse(v.trim());
                                      if (n == null) return 'Âge invalide';
                                      if (n < 1 || n > 150) return 'Âge doit être entre 1 et 150';
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  FilledButton.icon(
                                    onPressed: saving
                                        ? null
                                        : () async {
                                            if (!(_formKey.currentState?.validate() ?? false)) return;
                                            final res = await ref.read(profileControllerProvider.notifier).update(
                                                  name: _name.text.trim(),
                                                  email: _email.text.trim(),
                                                  age: int.parse(_age.text.trim()),
                                                );
                                            if (!context.mounted) return;
                                            if (!res.isSuccess) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(res.error ?? 'Erreur')),
                                              );
                                              return;
                                            }
                                            context.go('/onboarding/medications');
                                          },
                                    icon: saving
                                        ? const SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                          )
                                        : const Icon(Icons.arrow_forward),
                                    label: const Text('Continuer'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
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
              BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 10)),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontSize: 16)),
      ],
    );
  }
}

class _ProgressIndicatorRow extends StatelessWidget {
  const _ProgressIndicatorRow({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    Color activeA = const Color(0xFF2563EB);
    Color activeB = const Color(0xFF06B6D4);

    Widget dot({required int n, required bool active, required bool done, required String label}) {
      final bg = done
          ? const Color(0xFF22C55E)
          : active
              ? null
              : const Color(0xFFD1D5DB);

      return Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bg,
              gradient: active ? LinearGradient(colors: [activeA, activeB]) : null,
              boxShadow: active || done
                  ? [BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 12, offset: const Offset(0, 8))]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(done ? '✓' : '$n', style: TextStyle(color: done || active ? Colors.white : Colors.black54, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: done
                  ? const Color(0xFF16A34A)
                  : active
                      ? const Color(0xFF2563EB)
                      : Colors.black45,
            ),
          ),
        ],
      );
    }

    Widget bar({required bool done}) {
      return Container(
        width: 60,
        height: 4,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          gradient: done ? LinearGradient(colors: [const Color(0xFF22C55E), activeA]) : null,
          color: done ? null : const Color(0xFFD1D5DB),
        ),
      );
    }

    final step1Done = step > 1;
    final step2Done = step > 2;

    return Center(
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          dot(n: 1, active: step == 1, done: step1Done, label: 'Profil'),
          bar(done: step1Done),
          dot(n: 2, active: step == 2, done: step2Done, label: 'Médicaments'),
          bar(done: step2Done),
          dot(n: 3, active: step == 3, done: false, label: 'Rendez-vous'),
        ],
      ),
    );
  }
}
