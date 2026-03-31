import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medassist_tn/src/domain/models/admin_user.dart';
import 'package:medassist_tn/src/presentation/admin/admin_navbar.dart';
import 'package:medassist_tn/src/presentation/admin/admin_providers.dart';

class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersProvider);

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
          child: Column(
            children: [
              const AdminNavbar(),
              Expanded(
                child: usersAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(child: Text('Erreur: $e')),
                  data: (users) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(adminUsersProvider);
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: users.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          if (i == 0) {
                            return _HeaderCard(totalUsers: users.length);
                          }

                          final u = users[i - 1];
                          return _UserTile(user: u);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.totalUsers});

  final int totalUsers;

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
              'Gestion des comptes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Consultez les utilisateurs et modifiez leurs rôles.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.group, color: Color(0xFF2563EB)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Utilisateurs',
                          style: TextStyle(color: Colors.black54)),
                      const SizedBox(height: 2),
                      Text(
                        totalUsers.toString(),
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.verified_user, color: Color(0xFF111827)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UserTile extends ConsumerWidget {
  const _UserTile({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = user.role.toUpperCase();
    final isAdmin = role == 'ADMIN';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isAdmin
                      ? const [Color(0xFF111827), Color(0xFF374151)]
                      : const [Color(0xFF2563EB), Color(0xFF06B6D4)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isAdmin ? Icons.admin_panel_settings : Icons.person,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.name.isNotEmpty ? user.name : user.email,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      _RoleChip(role: role),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user.email,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  if (user.age != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Âge: ${user.age}',
                      style: const TextStyle(color: Colors.black45),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () async {
                final action = await showModalBottomSheet<String>(
                  context: context,
                  showDragHandle: true,
                  builder: (ctx) {
                    return SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.manage_accounts),
                            title: const Text('Modifier infos'),
                            onTap: () => Navigator.of(ctx).pop('edit'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.security),
                            title: const Text('Changer rôle'),
                            onTap: () => Navigator.of(ctx).pop('role'),
                          ),
                          ListTile(
                            leading:
                                const Icon(Icons.delete, color: Colors.red),
                            title: const Text('Supprimer',
                                style: TextStyle(color: Colors.red)),
                            onTap: () => Navigator.of(ctx).pop('delete'),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ),
                    );
                  },
                );

                if (action == null) return;

                if (action == 'role') {
                  final newRole = await showDialog<String>(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        title: const Text('Changer le rôle'),
                        content: Text('Utilisateur: ${user.email}'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(null),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop('USER'),
                            child: const Text('USER'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop('ADMIN'),
                            child: const Text('ADMIN'),
                          ),
                        ],
                      );
                    },
                  );

                  if (newRole == null) return;
                  final res = await ref
                      .read(adminControllerProvider.notifier)
                      .updateRole(userId: user.id, role: newRole);

                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          res == null ? 'Rôle mis à jour' : 'Erreur: $res'),
                    ),
                  );
                  ref.invalidate(adminUsersProvider);
                  return;
                }

                if (action == 'edit') {
                  final nameCtrl =
                      TextEditingController(text: user.name.toString());
                  final emailCtrl =
                      TextEditingController(text: user.email.toString());
                  final ageCtrl = TextEditingController(
                      text: user.age == null ? '' : user.age.toString());

                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        title: const Text('Modifier utilisateur'),
                        content: SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(
                                  controller: nameCtrl,
                                  decoration:
                                      const InputDecoration(labelText: 'Nom'),
                                ),
                                TextField(
                                  controller: emailCtrl,
                                  decoration:
                                      const InputDecoration(labelText: 'Email'),
                                ),
                                TextField(
                                  controller: ageCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                      labelText: 'Âge (optionnel)'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Enregistrer'),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmed != true) return;

                  final ageStr = ageCtrl.text.trim();
                  final age = ageStr.isEmpty ? null : int.tryParse(ageStr);
                  final res = await ref
                      .read(adminControllerProvider.notifier)
                      .updateUser(
                        userId: user.id,
                        name: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        age: age,
                      );

                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res == null
                          ? 'Utilisateur mis à jour'
                          : 'Erreur: $res'),
                    ),
                  );
                  ref.invalidate(adminUsersProvider);
                  return;
                }

                if (action == 'delete') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) {
                      return AlertDialog(
                        title: const Text('Supprimer utilisateur'),
                        content:
                            Text('Confirmer la suppression de ${user.email} ?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmed != true) return;
                  final res = await ref
                      .read(adminControllerProvider.notifier)
                      .deleteUser(userId: user.id);

                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res == null
                          ? 'Utilisateur supprimé'
                          : 'Erreur: $res'),
                    ),
                  );
                  ref.invalidate(adminUsersProvider);
                  return;
                }
              },
              tooltip: 'Actions',
              icon: const Icon(Icons.more_vert, color: Color(0xFF2563EB)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.role});

  final String role;

  @override
  Widget build(BuildContext context) {
    final isAdmin = role.toUpperCase() == 'ADMIN';
    final bg = isAdmin ? const Color(0xFF111827) : const Color(0xFF2563EB);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.shield : Icons.person,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            role,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
