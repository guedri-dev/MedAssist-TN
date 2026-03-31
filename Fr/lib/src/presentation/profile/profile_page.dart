import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/config/api_base_url_providers.dart';
import 'package:medassist_tn/src/domain/models/user_profile.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/profile/profile_providers.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';
import 'package:medassist_tn/src/notifications/notification_providers.dart';
import 'package:medassist_tn/src/notifications/notification_service.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _AdminAccessCard extends StatelessWidget {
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
              'Espace Admin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Gérez les comptes utilisateurs et les rôles.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                context.go('/admin');
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF111827),
              ),
              icon: const Icon(Icons.admin_panel_settings),
              label: const Text('Ouvrir l’espace admin'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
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

  void _fillControllers(UserProfile user) {
    if (_name.text.isEmpty) _name.text = user.name;
    if (_email.text.isEmpty) _email.text = user.email;
    if (_age.text.isEmpty && user.age != null) _age.text = user.age.toString();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final state = ref.watch(profileControllerProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFECFEFF), Color(0xFFF0FDFA)],
          ),
        ),
        child: SafeArea(
          child: profileAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Erreur: $e')),
            data: (user) {
              if (user == null) {
                return const Center(child: Text('Non authentifié'));
              }

              _fillControllers(user);

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(userProfileProvider);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  children: [
                    const SafeArea(
                      bottom: false,
                      child: Text(
                        'Mon Profil',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Gérez vos informations personnelles',
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 18),
                    _ProfileHeaderCard(user: user),
                    const SizedBox(height: 16),
                    if (user.role.toUpperCase() == 'ADMIN') ...[
                      _AdminAccessCard(),
                      const SizedBox(height: 16),
                    ],
                    _ApiServerSettingsCard(),
                    const SizedBox(height: 16),
                    _NotificationsSettingsCard(),
                    const SizedBox(height: 16),
                    Container(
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
                              'Santé',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Mesurez votre rythme cardiaque (BPM) avec la caméra.',
                              style: TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () {
                                context.go('/heart-bpm');
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFEF4444),
                              ),
                              icon: const Icon(Icons.favorite_rounded),
                              label: const Text('Mesurer BPM'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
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
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Modifier le profil',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Mettez à jour vos informations personnelles',
                                style: TextStyle(color: Colors.black54),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _name,
                                decoration: const InputDecoration(
                                  labelText: 'Nom complet',
                                  prefixIcon: Icon(Icons.person),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Nom requis'
                                        : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _email,
                                decoration: const InputDecoration(
                                  labelText: 'Adresse email',
                                  prefixIcon: Icon(Icons.mail),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Email requis'
                                        : null,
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
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Âge requis';
                                  }
                                  final n = int.tryParse(v.trim());
                                  if (n == null) return 'Âge invalide';
                                  if (n < 1 || n > 150) {
                                    return 'Âge doit être entre 1 et 150';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 52,
                                child: FilledButton.icon(
                                  onPressed: state.isSaving
                                      ? null
                                      : () async {
                                          if (!(_formKey.currentState
                                                  ?.validate() ??
                                              false)) return;
                                          final res = await ref
                                              .read(profileControllerProvider
                                                  .notifier)
                                              .update(
                                                name: _name.text.trim(),
                                                email: _email.text.trim(),
                                                age:
                                                    int.parse(_age.text.trim()),
                                              );
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(res.isSuccess
                                                  ? 'Profil mis à jour avec succès'
                                                  : (res.error ?? 'Erreur')),
                                            ),
                                          );
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF2563EB),
                                    textStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  icon: state.isSaving
                                      ? const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white),
                                        )
                                      : const Icon(Icons.save),
                                  label: const Text(
                                      'Enregistrer les modifications'),
                                ),
                              ),
                              if (state.errorMessage != null) ...[
                                const SizedBox(height: 10),
                                Text(state.errorMessage!,
                                    style: const TextStyle(color: Colors.red)),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.shield, color: Color(0xFF2563EB)),
                                SizedBox(width: 8),
                                Text(
                                  'Informations du compte',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFE5E7EB)),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFFF9FAFB),
                                    Color(0xFFEFF6FF)
                                  ],
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('ID utilisateur',
                                          style:
                                              TextStyle(color: Colors.black54)),
                                      SizedBox(height: 4),
                                    ],
                                  ),
                                  Text(
                                    user.id.toString(),
                                    style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFBBF7D0)),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFFECFDF5),
                                    Color(0xFFD1FAE5)
                                  ],
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                        color: Color(0xFF16A34A),
                                        shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Actif',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF15803D)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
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
                              'Session',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 52,
                              child: FilledButton.icon(
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) {
                                      return AlertDialog(
                                        title: const Text('Se déconnecter ?'),
                                        content: const Text(
                                            'Vous allez être redirigé vers la page de connexion.'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(false),
                                            child: const Text('Annuler'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(true),
                                            child: const Text('Logout'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  if (confirmed != true) return;

                                  await ref
                                      .read(authControllerProvider.notifier)
                                      .logout();
                                  ref.invalidate(userProfileProvider);
                                  ref.invalidate(medicationsProvider);
                                  ref.invalidate(appointmentsProvider);
                                  if (!context.mounted) return;
                                  context.go('/auth');
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFDC2626),
                                  textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700),
                                ),
                                icon: const Icon(Icons.logout),
                                label: const Text('Logout'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}

class _ApiServerSettingsCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseUrlAsync = ref.watch(apiBaseUrlProvider);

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
              'Serveur API',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Modifiez l’URL du serveur (utile sur téléphone réel).',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            baseUrlAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, st) => Text('Erreur: $e'),
              data: (baseUrl) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.link, color: Color(0xFF2563EB)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        baseUrl,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final controller = TextEditingController(text: baseUrl);
                        final result = await showDialog<String>(
                          context: context,
                          builder: (ctx) {
                            return AlertDialog(
                              title: const Text('URL du serveur'),
                              content: TextField(
                                controller: controller,
                                decoration: const InputDecoration(
                                  hintText: 'http://192.168.1.106:8080',
                                ),
                                keyboardType: TextInputType.url,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(null),
                                  child: const Text('Annuler'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(ctx).pop(controller.text),
                                  child: const Text('Enregistrer'),
                                ),
                              ],
                            );
                          },
                        );

                        final v = result?.trim();
                        if (v == null || v.isEmpty) return;
                        await ref
                            .read(apiBaseUrlProvider.notifier)
                            .setBaseUrl(v);
                      },
                      child: const Text('Modifier'),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                await ref.read(apiBaseUrlProvider.notifier).resetToDefault();
              },
              child: const Text('Réinitialiser'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF06B6D4)]),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 18,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
              border:
                  Border.all(color: Colors.white.withOpacity(0.30), width: 3),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 42),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.mail, size: 16, color: Colors.white),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(user.email,
                          style:
                              TextStyle(color: Colors.white.withOpacity(0.92))),
                    ),
                  ],
                ),
                if (user.age != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.calendar_month,
                          size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        '${user.age} ans',
                        style: TextStyle(color: Colors.white.withOpacity(0.92)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _NotificationsSettingsCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permAsync = ref.watch(notificationPermissionProvider);
    final enabledAsync = ref.watch(notificationEnabledProvider);
    final exactAsync = ref.watch(exactAlarmsAllowedProvider);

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
              'Notifications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Activez les rappels (médicaments, rendez-vous) et gérez la permission.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            permAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, st) => Text('Erreur permission: $e'),
              data: (perm) {
                final label = switch (perm) {
                  NotificationPermissionState.granted =>
                    'Autorisation accordée',
                  NotificationPermissionState.denied => 'Autorisation refusée',
                  NotificationPermissionState.permanentlyDenied =>
                    'Refus permanent (ouvrir les paramètres)',
                  NotificationPermissionState.restricted =>
                    'Restriction système',
                  NotificationPermissionState.notSupported =>
                    'Non supporté sur cette plateforme',
                };

                return Row(
                  children: [
                    const Icon(Icons.notifications, color: Color(0xFF2563EB)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                    if (perm == NotificationPermissionState.denied ||
                        perm == NotificationPermissionState.permanentlyDenied)
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(notificationServiceProvider)
                              .openSystemSettings();
                        },
                        child: const Text('Paramètres'),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            enabledAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, st) => Text('Erreur: $e'),
              data: (enabled) {
                return SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: enabled,
                  onChanged: (v) async {
                    if (v) {
                      await ref
                          .read(notificationServiceProvider)
                          .requestPermissionIfNeeded();
                      ref.invalidate(notificationPermissionProvider);
                    }
                    await ref
                        .read(notificationServiceProvider)
                        .setUserEnabled(v);
                    ref.invalidate(notificationEnabledProvider);
                  },
                  title: const Text('Activer les notifications'),
                  subtitle: const Text(
                    'Désactiver annule tous les rappels programmés.',
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            exactAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, st) => Text('Erreur: $e'),
              data: (allowed) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    color: const Color(0xFFF9FAFB),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.alarm, color: Color(0xFF2563EB)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          allowed
                              ? 'Alarmes & rappels: autorisé'
                              : 'Alarmes & rappels: non autorisé (peut bloquer les rappels)',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                      if (!allowed)
                        TextButton(
                          onPressed: () async {
                            await ref
                                .read(notificationServiceProvider)
                                .requestExactAlarmsPermission();
                            ref.invalidate(exactAlarmsAllowedProvider);
                          },
                          child: const Text('Autoriser'),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(notificationServiceProvider)
                    .showTestNotification();
                ref.invalidate(notificationPermissionProvider);
                ref.invalidate(exactAlarmsAllowedProvider);
              },
              child: const Text('Tester une notification'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await ref
                    .read(notificationServiceProvider)
                    .scheduleTestNotification();
                ref.invalidate(notificationPermissionProvider);
                ref.invalidate(exactAlarmsAllowedProvider);
              },
              child: const Text('Tester une notification programmée (10s)'),
            ),
          ],
        ),
      ),
    );
  }
}
