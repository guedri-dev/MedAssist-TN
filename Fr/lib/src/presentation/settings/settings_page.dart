import 'package:flutter/material.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

enum _SectionColor { blue, purple, green, orange }

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool medsReminders = true;
  bool apptReminders = true;
  bool emailNotifications = false;

  bool darkMode = false;
  bool animations = true;

  String language = 'FR';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFECFEFF), Color(0xFFF0FDFA)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SafeArea(
              bottom: false,
              child: Text(
                'Paramètres',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF111827),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Notifications',
              subtitle: 'Gérez vos rappels et alertes',
              color: _SectionColor.blue,
              icon: Icons.notifications_active,
              children: [
                _SwitchTile(
                  title: 'Rappels médicaments',
                  value: medsReminders,
                  onChanged: (v) => setState(() => medsReminders = v),
                ),
                _SwitchTile(
                  title: 'Rappels rendez-vous',
                  value: apptReminders,
                  onChanged: (v) => setState(() => apptReminders = v),
                ),
                _SwitchTile(
                  title: 'Notifications email',
                  value: emailNotifications,
                  onChanged: (v) => setState(() => emailNotifications = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Apparence',
              subtitle: 'Personnalisez l’affichage',
              color: _SectionColor.purple,
              icon: Icons.palette,
              children: [
                _SwitchTile(
                  title: 'Mode sombre',
                  value: darkMode,
                  onChanged: (v) => setState(() => darkMode = v),
                ),
                _SwitchTile(
                  title: 'Animations',
                  value: animations,
                  onChanged: (v) => setState(() => animations = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Langue et région',
              subtitle: 'Sélectionnez la langue',
              color: _SectionColor.green,
              icon: Icons.language,
              children: [
                ListTile(
                  title: const Text('Langue'),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: language,
                      items: const [
                        DropdownMenuItem(value: 'FR', child: Text('FR')),
                        DropdownMenuItem(value: 'EN', child: Text('EN')),
                        DropdownMenuItem(value: 'AR', child: Text('AR')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => language = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Confidentialité',
              subtitle: 'Sécurité du compte',
              color: _SectionColor.orange,
              icon: Icons.security,
              children: [
                ListTile(
                  title: const Text('Changer mot de passe'),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('À implémenter')),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Authentification 2FA'),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('À implémenter')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.children,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final _SectionColor color;
  final List<Widget> children;

  ({List<Color> gradient, Color chipBg, Color chipFg}) _colors(
      _SectionColor c) {
    switch (c) {
      case _SectionColor.blue:
        return (
          gradient: const [Color(0xFF2563EB), Color(0xFF06B6D4)],
          chipBg: const Color(0xFFDBEAFE),
          chipFg: const Color(0xFF2563EB)
        );
      case _SectionColor.purple:
        return (
          gradient: const [Color(0xFF7C3AED), Color(0xFFDB2777)],
          chipBg: const Color(0xFFE9D5FF),
          chipFg: const Color(0xFF7C3AED)
        );
      case _SectionColor.green:
        return (
          gradient: const [Color(0xFF16A34A), Color(0xFF10B981)],
          chipBg: const Color(0xFFDCFCE7),
          chipFg: const Color(0xFF16A34A)
        );
      case _SectionColor.orange:
        return (
          gradient: const [Color(0xFFF97316), Color(0xFFEF4444)],
          chipBg: const Color(0xFFFFEDD5),
          chipFg: const Color(0xFFC2410C)
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors(color);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.65)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: c.gradient),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      Text(subtitle,
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 12.5)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.chipBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('OK',
                      style: TextStyle(
                          color: c.chipFg,
                          fontWeight: FontWeight.w900,
                          fontSize: 12)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title),
      activeColor: const Color(0xFF2563EB),
    );
  }
}
