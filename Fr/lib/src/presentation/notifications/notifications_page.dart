import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFECFEFF), Color(0xFFF0FDFA)],
          ),
        ),
        child: itemsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('Erreur: $e')),
          data: (items) {
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(notificationsProvider);
                ref.invalidate(unreadNotificationsCountProvider);
              },
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                itemCount: items.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SafeArea(
                          bottom: false,
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Notifications',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: items.isEmpty
                                    ? null
                                    : () async {
                                        final token = await ref
                                            .read(authRepositoryProvider)
                                            .getToken();
                                        if (token == null || token.isEmpty) {
                                          return;
                                        }

                                        final res = await ref
                                            .read(notificationApiProvider)
                                            .markAllRead(token: token);
                                        if (!context.mounted) return;
                                        if (!res.isSuccess) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    res.error ?? 'Erreur')),
                                          );
                                          return;
                                        }
                                        ref.invalidate(notificationsProvider);
                                        ref.invalidate(
                                            unreadNotificationsCountProvider);
                                      },
                                child: const Text('Tout lire'),
                              ),
                            ],
                          ),
                        ),
                        if (items.isEmpty) ...[
                          const SizedBox(height: 18),
                          const Text(
                            'Aucune notification',
                            style: TextStyle(color: Colors.black54),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    );
                  }

                  final item = items[i - 1];
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, child) {
                      return Opacity(
                        opacity: t,
                        child: Transform.translate(
                          offset: Offset(0, (1 - t) * 14),
                          child: child,
                        ),
                      );
                    },
                    child: _NotificationCard(
                      title: item.title,
                      body: item.body,
                      time: DateFormat('dd/MM HH:mm').format(item.createdAt),
                      unread: !item.read,
                      type: item.type,
                      onTap: item.read
                          ? null
                          : () async {
                              final token = await ref
                                  .read(authRepositoryProvider)
                                  .getToken();
                              if (token == null || token.isEmpty) return;
                              final res = await ref
                                  .read(notificationApiProvider)
                                  .markRead(token: token, id: item.id);
                              if (!res.isSuccess) return;
                              ref.invalidate(notificationsProvider);
                              ref.invalidate(unreadNotificationsCountProvider);
                            },
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
    required this.type,
    this.onTap,
  });

  final String title;
  final String body;
  final String time;
  final bool unread;
  final String type;
  final VoidCallback? onTap;

  ({Color bg, Color fg, IconData icon}) _style(String t) {
    switch (t.toUpperCase()) {
      case 'MEDICATION':
        return (
          bg: const Color(0xFFDBEAFE),
          fg: const Color(0xFF2563EB),
          icon: Icons.medication
        );
      case 'APPOINTMENT':
        return (
          bg: const Color(0xFFDCFCE7),
          fg: const Color(0xFF16A34A),
          icon: Icons.calendar_month
        );
      case 'SUCCESS':
        return (
          bg: const Color(0xFFFDE68A),
          fg: const Color(0xFFB45309),
          icon: Icons.check_circle
        );
      default:
        return (
          bg: const Color(0xFFE9D5FF),
          fg: const Color(0xFF7C3AED),
          icon: Icons.info
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _style(type);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.65)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: onTap,
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: s.bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(s.icon, color: s.fg),
            ),
            if (unread)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                  ),
                ),
              )
          ],
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(body),
        ),
        trailing: Text(
          time,
          style: const TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ),
    );
  }
}
