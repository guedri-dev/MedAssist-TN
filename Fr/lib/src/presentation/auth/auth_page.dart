import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/presentation/auth/auth_providers.dart';
import 'package:medassist_tn/src/presentation/data/data_providers.dart';
import 'package:medassist_tn/src/presentation/onboarding/onboarding_providers.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage>
    with SingleTickerProviderStateMixin {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();

  final _registerName = TextEditingController();
  final _registerEmail = TextEditingController();
  final _registerPassword = TextEditingController();

  bool _showWelcome = true;
  bool _isLogin = true;
  bool _enableTransitions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _enableTransitions = true);
    });
  }

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();

    _registerName.dispose();
    _registerEmail.dispose();
    _registerPassword.dispose();

    super.dispose();
  }

  void _showSnack(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);

    final branding = _BrandingPane(
      compact: MediaQuery.of(context).size.width < 900,
      onGoBackToWelcome: () => setState(() => _showWelcome = true),
    );

    final forms = _AuthFormsPane(
      isLogin: _isLogin,
      onToggle: (v) => setState(() => _isLogin = v),
      showBackButton: MediaQuery.of(context).size.width < 900,
      onBack: () => setState(() => _showWelcome = true),
      loginForm: _LoginTab(
        formKey: _loginFormKey,
        emailController: _loginEmail,
        passwordController: _loginPassword,
        loading: state.isLoading,
        onSubmit: () async {
          if (!(_loginFormKey.currentState?.validate() ?? false)) return;
          final res = await ref.read(authControllerProvider.notifier).login(
              email: _loginEmail.text.trim(), password: _loginPassword.text);
          if (res.isSuccess && mounted) {
            ref.invalidate(userProfileProvider);
            ref.invalidate(medicationsProvider);
            ref.invalidate(appointmentsProvider);
            _showSnack('Connexion réussie!', success: true);
            final token = await ref.read(authRepositoryProvider).getToken();
            if (token != null && token.isNotEmpty) {
              final me = await ref.read(userApiProvider).me(token: token);
              final role = (me.data?.role ?? 'USER').toUpperCase();
              if (mounted) {
                context.go(role == 'ADMIN' ? '/admin' : '/dashboard');
              }
            } else {
              context.go('/dashboard');
            }
          } else if (mounted) {
            _showSnack(res.error ?? 'Email ou mot de passe incorrect');
          }
        },
      ),
      registerForm: _RegisterTab(
        formKey: _registerFormKey,
        nameController: _registerName,
        emailController: _registerEmail,
        passwordController: _registerPassword,
        loading: state.isLoading,
        onSubmit: () async {
          if (!(_registerFormKey.currentState?.validate() ?? false)) return;
          final res = await ref.read(authControllerProvider.notifier).register(
                name: _registerName.text.trim(),
                email: _registerEmail.text.trim(),
                password: _registerPassword.text,
              );
          if (res.isSuccess && mounted) {
            ref.invalidate(userProfileProvider);
            ref.invalidate(medicationsProvider);
            ref.invalidate(appointmentsProvider);
            await ref.read(onboardingStorageProvider).reset();
            ref.invalidate(onboardingCompletedProvider);
            _showSnack('Inscription réussie!', success: true);
            if (mounted) {
              context.go('/onboarding/profile');
            }
          } else if (mounted) {
            _showSnack(res.error ?? 'Cet email est déjà utilisé');
          }
        },
      ),
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2563EB), Color(0xFF06B6D4), Color(0xFF14B8A6)],
          ),
        ),
        child: AnimatedSwitcher(
          duration: _enableTransitions
              ? const Duration(milliseconds: 450)
              : Duration.zero,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) {
            final offsetTween = Tween<Offset>(
              begin:
                  _showWelcome ? const Offset(-0.06, 0) : const Offset(0.06, 0),
              end: Offset.zero,
            );
            return FadeTransition(
              opacity: anim,
              child: SlideTransition(
                  position: offsetTween.animate(anim), child: child),
            );
          },
          child: _showWelcome
              ? _WelcomeScreen(
                  key: const ValueKey('welcome'),
                  onContinue: () => setState(() => _showWelcome = false),
                )
              : _AuthScreen(
                  key: const ValueKey('auth'),
                  branding: branding,
                  forms: forms,
                ),
        ),
      ),
    );
  }
}

class _AuthScreen extends StatelessWidget {
  const _AuthScreen(
      {required super.key, required this.branding, required this.forms});

  final Widget branding;
  final Widget forms;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;

    return SafeArea(
      child: wide
          ? Row(
              children: [
                Expanded(child: branding),
                Expanded(child: forms),
              ],
            )
          : forms,
    );
  }
}

class _WelcomeScreen extends StatelessWidget {
  const _WelcomeScreen({required super.key, required this.onContinue});

  final VoidCallback onContinue;

  static const _features = <_FeatureItem>[
    _FeatureItem(
      icon: Icons.medication,
      title: 'Gestion des médicaments',
      description: 'Suivez vos médicaments et ne manquez jamais une prise',
      colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
    ),
    _FeatureItem(
      icon: Icons.calendar_month,
      title: 'Rendez-vous médicaux',
      description: 'Planifiez et gérez tous vos rendez-vous médicaux',
      colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
    ),
    _FeatureItem(
      icon: Icons.notifications_active,
      title: 'Rappels intelligents',
      description: 'Recevez des notifications pour vos prises et RDV',
      colors: [Color(0xFFF97316), Color(0xFFEF4444)],
    ),
    _FeatureItem(
      icon: Icons.security,
      title: 'Données sécurisées',
      description: 'Vos informations médicales sont protégées',
      colors: [Color(0xFF16A34A), Color(0xFF10B981)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF06B6D4), Color(0xFF14B8A6)],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final isCompact = maxW < 700;

            return Stack(
              children: [
                Positioned(
                  left: -maxW * 0.25,
                  top: -120,
                  child: _FloatingBlob(
                    size: maxW * 0.55,
                    opacity: 0.18,
                    duration: const Duration(seconds: 18),
                  ),
                ),
                Positioned(
                  right: -maxW * 0.30,
                  bottom: -160,
                  child: _FloatingBlob(
                    size: maxW * 0.65,
                    opacity: 0.14,
                    duration: const Duration(seconds: 22),
                    reverse: true,
                  ),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          _WelcomeLogo(isCompact: isCompact),
                          const SizedBox(height: 22),
                          Text(
                            'Gérez votre santé en toute simplicité',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isCompact ? 28 : 42,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Une solution complète pour suivre vos médicaments et rendez-vous médicaux',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isCompact ? 16 : 20,
                              color: Colors.white.withOpacity(0.92),
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 26),
                          GridView.count(
                            crossAxisCount: isCompact ? 1 : 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: isCompact ? 3.0 : 2.6,
                            children: [
                              for (final f in _features) _FeatureCard(item: f),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _WelcomeStats(isCompact: isCompact),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 58,
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: onContinue,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF2563EB),
                                textStyle: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: const Text('Commencer'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BrandingPane extends StatelessWidget {
  const _BrandingPane({required this.compact, required this.onGoBackToWelcome});

  final bool compact;
  final VoidCallback onGoBackToWelcome;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF06B6D4), Color(0xFF14B8A6)],
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            const Positioned(
              left: -140,
              top: -120,
              child: _FloatingBlob(
                  size: 320, opacity: 0.16, duration: Duration(seconds: 20)),
            ),
            const Positioned(
              right: -160,
              bottom: -160,
              child: _FloatingBlob(
                  size: 380,
                  opacity: 0.12,
                  duration: Duration(seconds: 24),
                  reverse: true),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: onGoBackToWelcome,
                    child: const _BrandingHeader(),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Gérez votre santé en toute simplicité',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Une solution complète pour suivre vos médicaments et rendez-vous médicaux',
                    style: TextStyle(
                      fontSize: compact ? 16 : 18,
                      color: Colors.white.withOpacity(0.92),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: const [
                        _MiniFeature(
                          icon: Icons.medication,
                          title: 'Gestion des médicaments',
                          description:
                              'Suivez vos médicaments et ne manquez jamais une prise',
                          colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
                        ),
                        SizedBox(height: 12),
                        _MiniFeature(
                          icon: Icons.calendar_month,
                          title: 'Rendez-vous médicaux',
                          description:
                              'Planifiez et gérez tous vos rendez-vous médicaux',
                          colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
                        ),
                        SizedBox(height: 12),
                        _MiniFeature(
                          icon: Icons.notifications_active,
                          title: 'Rappels intelligents',
                          description:
                              'Recevez des notifications pour vos prises et RDV',
                          colors: [Color(0xFFF97316), Color(0xFFEF4444)],
                        ),
                        SizedBox(height: 12),
                        _MiniFeature(
                          icon: Icons.shield,
                          title: 'Données sécurisées',
                          description:
                              'Vos informations médicales sont protégées',
                          colors: [Color(0xFF16A34A), Color(0xFF10B981)],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _BrandingStats(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthFormsPane extends StatelessWidget {
  const _AuthFormsPane({
    required this.isLogin,
    required this.onToggle,
    required this.showBackButton,
    required this.onBack,
    required this.loginForm,
    required this.registerForm,
  });

  final bool isLogin;
  final ValueChanged<bool> onToggle;
  final bool showBackButton;
  final VoidCallback onBack;
  final Widget loginForm;
  final Widget registerForm;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEFF6FF), Color(0xFFECFEFF), Color(0xFFF0FDFA)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showBackButton)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Retour'),
                    ),
                  ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.90),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      children: [
                        _AuthToggle(
                          isLogin: isLogin,
                          onToggle: onToggle,
                        ),
                        const SizedBox(height: 12),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, anim) {
                            return FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.05),
                                  end: Offset.zero,
                                ).animate(anim),
                                child: child,
                              ),
                            );
                          },
                          child: isLogin
                              ? SizedBox(
                                  key: const ValueKey('login'),
                                  child: loginForm)
                              : SizedBox(
                                  key: const ValueKey('register'),
                                  child: registerForm),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthToggle extends StatelessWidget {
  const _AuthToggle({required this.isLogin, required this.onToggle});

  final bool isLogin;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleButton(
              label: 'Connexion',
              selected: isLogin,
              onTap: () => onToggle(true),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ToggleButton(
              label: 'Inscription',
              selected: !isLogin,
              onTap: () => onToggle(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: selected
            ? const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
              )
            : null,
        color: selected ? null : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black54,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeLogo extends StatelessWidget {
  const _WelcomeLogo({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.75, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(isCompact ? 14 : 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: Icon(Icons.medication,
                color: Colors.white, size: isCompact ? 38 : 44),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MedAssist TN',
                style: TextStyle(
                  fontSize: isCompact ? 30 : 38,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    'Votre santé, notre priorité',
                    style: TextStyle(
                      fontSize: isCompact ? 14 : 16,
                      color: Colors.white.withOpacity(0.92),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.favorite, size: 16, color: Colors.redAccent),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WelcomeStats extends StatelessWidget {
  const _WelcomeStats({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatBlock(value: '100%', label: 'Gratuit', compact: isCompact),
          Container(
              width: 1, height: 40, color: Colors.white.withOpacity(0.25)),
          _StatBlock(value: '24/7', label: 'Disponible', compact: isCompact),
          Container(
              width: 1, height: 40, color: Colors.white.withOpacity(0.25)),
          _StatBlock(
              value: '',
              label: 'Sécurisé',
              icon: Icons.shield,
              compact: isCompact),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.value,
    required this.label,
    required this.compact,
    this.icon,
  });

  final String value;
  final String label;
  final bool compact;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(icon, color: Colors.white, size: compact ? 24 : 28)
        else
          Text(
            value,
            style: TextStyle(
              fontSize: compact ? 26 : 32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: compact ? 12 : 13,
            color: Colors.white.withOpacity(0.85),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FeatureItem {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Color> colors;
}

class _FeatureCard extends StatefulWidget {
  const _FeatureCard({required this.item});

  final _FeatureItem item;

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(_hover ? 0.20 : 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.16)),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: widget.item.colors),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(widget.item.icon, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.item.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.82),
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandingHeader extends StatelessWidget {
  const _BrandingHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.20),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.22)),
          ),
          child: const Icon(Icons.medication, color: Colors.white, size: 30),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MedAssist TN',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Votre santé, notre priorité',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniFeature extends StatelessWidget {
  const _MiniFeature({
    required this.icon,
    required this.title,
    required this.description,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String description;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.16)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withOpacity(0.82),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandingStats extends StatelessWidget {
  const _BrandingStats();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const _StatBlock(value: '100%', label: 'Gratuit', compact: true),
          Container(
              width: 1, height: 34, color: Colors.white.withOpacity(0.25)),
          const _StatBlock(value: '24/7', label: 'Disponible', compact: true),
          Container(
              width: 1, height: 34, color: Colors.white.withOpacity(0.25)),
          const _StatBlock(
              value: '',
              label: 'Sécurisé',
              icon: Icons.security,
              compact: true),
        ],
      ),
    );
  }
}

class _FloatingBlob extends StatefulWidget {
  const _FloatingBlob({
    required this.size,
    required this.opacity,
    required this.duration,
    this.reverse = false,
  });

  final double size;
  final double opacity;
  final Duration duration;
  final bool reverse;

  @override
  State<_FloatingBlob> createState() => _FloatingBlobState();
}

class _FloatingBlobState extends State<_FloatingBlob>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = widget.reverse ? (1 - _c.value) : _c.value;
        final scale = 1 + (0.15 * (0.5 - (t - 0.5)).abs() * 2);
        final rot = (t * 0.75);
        return Opacity(
          opacity: widget.opacity,
          child: Transform.rotate(
            angle: rot,
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoginTab extends StatelessWidget {
  const _LoginTab({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.loading,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool loading;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text('Connexion',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('Connectez-vous à votre compte',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            TextFormField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Adresse email',
                hintText: 'votre@email.com',
                hintStyle: TextStyle(color: Colors.black45),
                prefixIcon: _IconBadge(
                  icon: Icons.mail,
                  background: Color(0xFFDBEAFE),
                  foreground: Color(0xFF2563EB),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email requis';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _PasswordField(
              controller: passwordController,
              labelText: 'Mot de passe',
              validator: (v) {
                if (v == null || v.isEmpty) return 'Mot de passe requis';
                return null;
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go('/forgot-password'),
                child: const Text('Mot de passe oublié ?'),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: loading ? null : () => onSubmit(),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                child: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Se connecter'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _RegisterTab extends StatelessWidget {
  const _RegisterTab({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.loading,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool loading;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text('Inscription',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            const Text('Créez votre compte',
                style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nom complet',
                hintText: 'Votre nom',
                hintStyle: TextStyle(color: Colors.black45),
                prefixIcon: _IconBadge(
                  icon: Icons.person,
                  background: Color(0xFFEDE9FE),
                  foreground: Color(0xFF7C3AED),
                ),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Nom requis';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Adresse email',
                hintText: 'votre@email.com',
                hintStyle: TextStyle(color: Colors.black45),
                prefixIcon: _IconBadge(
                  icon: Icons.mail,
                  background: Color(0xFFDBEAFE),
                  foreground: Color(0xFF2563EB),
                ),
                prefixIconConstraints:
                    BoxConstraints(minWidth: 64, minHeight: 56),
                contentPadding:
                    EdgeInsets.symmetric(vertical: 18, horizontal: 12),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email requis';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _PasswordField(
              controller: passwordController,
              labelText: 'Mot de passe',
              validator: (v) {
                if (v == null || v.isEmpty) return 'Mot de passe requis';
                if (v.length < 4) return 'Mot de passe trop court';
                return null;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: loading ? null : () => onSubmit(),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                child: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text("S'inscrire"),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.labelText,
    required this.validator,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?) validator;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: '••••••••',
        hintStyle: const TextStyle(color: Colors.black45),
        prefixIcon: const _IconBadge(
          icon: Icons.lock,
          background: Color(0xFFEDE9FE),
          foreground: Color(0xFF7C3AED),
        ),
        suffixIcon: IconButton(
          tooltip:
              _obscure ? 'Afficher le mot de passe' : 'Masquer le mot de passe',
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(
            _obscure ? Icons.visibility : Icons.visibility_off,
            color: Colors.black54,
          ),
        ),
      ),
      obscureText: _obscure,
      validator: widget.validator,
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge(
      {required this.icon, required this.background, required this.foreground});

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 6),
      child: SizedBox(
        width: 44,
        height: 44,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: foreground, size: 20),
        ),
      ),
    );
  }
}
