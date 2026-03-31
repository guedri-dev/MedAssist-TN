import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:medassist_tn/src/notifications/notification_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fade;

  late final AnimationController _bounceController;
  late final Animation<double> _bounce;

  late final AnimationController _pulseController;
  late final Animation<double> _pulse;

  Timer? _timer;
  Timer? _finishTimer;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await ref.read(notificationServiceProvider).init();
      await ref.read(notificationServiceProvider).requestPermissionIfNeeded();
      ref.invalidate(notificationPermissionProvider);
    });

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: 1,
    );
    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _bounce = Tween<double>(begin: 0, end: -16).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.92, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      _fadeController.reverse();
      _finishTimer = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        context.go('/auth');
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _finishTimer?.cancel();
    _fadeController.dispose();
    _bounceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fade,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2563EB), Color(0xFF06B6D4), Color(0xFF14B8A6)],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _bounce,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _bounce.value),
                      child: child,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 32),
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withOpacity(0.30), width: 4),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 30,
                            offset: const Offset(0, 18)),
                      ],
                    ),
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, child) {
                        return Transform.scale(
                            scale: _pulse.value, child: child);
                      },
                      child: const Icon(Icons.medication,
                          color: Colors.white, size: 64),
                    ),
                  ),
                ),
                const Text(
                  'MedAssist TN',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 46,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'Votre assistant médical personnel',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.90), fontSize: 18),
                ),
                const SizedBox(height: 28),
                const _LoadingDots(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        double scaleFor(int i) {
          final phase = (t * 3 - i).abs();
          final s = (1.2 - phase).clamp(0.8, 1.2);
          return s;
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++) ...[
              Transform.scale(
                scale: scaleFor(i),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                ),
              ),
              if (i != 2) const SizedBox(width: 10),
            ],
          ],
        );
      },
    );
  }
}
