import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pedometer/pedometer.dart';

import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

class PedometerPage extends StatefulWidget {
  const PedometerPage({super.key});

  @override
  State<PedometerPage> createState() => _PedometerPageState();
}

class _PedometerPageState extends State<PedometerPage> {
  StreamSubscription<StepCount>? _stepSub;
  StreamSubscription<PedestrianStatus>? _statusSub;

  int? _steps;
  DateTime? _stepsTs;

  String? _status;
  DateTime? _statusTs;

  String? _error;
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    _statusSub?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() {
      _error = null;
    });

    final ok = await _ensurePermission();
    if (!mounted) return;

    setState(() {
      _permissionGranted = ok;
    });

    if (!ok) {
      setState(() {
        _error =
            'Permission requise. Active “Activité physique” dans les paramètres pour compter les pas.';
      });
      return;
    }

    try {
      _statusSub = Pedometer.pedestrianStatusStream.listen(
        (event) {
          setState(() {
            _status = event.status;
            _statusTs = event.timeStamp;
          });
        },
        onError: (e) {
          setState(() {
            _status = 'unknown';
          });
        },
      );

      _stepSub = Pedometer.stepCountStream.listen(
        (event) {
          setState(() {
            _steps = event.steps;
            _stepsTs = event.timeStamp;
          });
        },
        onError: (e) {
          setState(() {
            _error =
                'Capteur de pas indisponible sur cet appareil. (Certains téléphones ne le supportent pas)';
          });
        },
      );
    } catch (e) {
      setState(() {
        _error =
            'Impossible d’initialiser le podomètre. Capteur indisponible ou permission manquante.';
      });
    }
  }

  Future<bool> _ensurePermission() async {
    // Android: ACTIVITY_RECOGNITION runtime permission (Android 10+)
    // iOS: permission gérée par le système via Info.plist (Motion)
    final status = await Permission.activityRecognition.status;
    if (status.isGranted) return true;

    final res = await Permission.activityRecognition.request();
    return res.isGranted;
  }

  String _prettyStatus(String? raw) {
    final v = (raw ?? 'unknown').toLowerCase();
    switch (v) {
      case 'walking':
        return 'En marche';
      case 'stopped':
        return 'Arrêté';
      default:
        return 'Inconnu';
    }
  }

  Color _statusColor(String? raw) {
    final v = (raw ?? 'unknown').toLowerCase();
    switch (v) {
      case 'walking':
        return const Color(0xFF16A34A);
      case 'stopped':
        return const Color(0xFF111827);
      default:
        return const Color(0xFF6B7280);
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
            colors: [Color(0xFFEFF6FF), Color(0xFFECFEFF), Color(0xFFF0FDFA)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pas & Statut',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _init,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Rafraîchir',
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Le nombre de pas vient du capteur du téléphone (depuis le dernier redémarrage).',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 18),
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _error!,
                        style: const TextStyle(color: Color(0xFF991B1B)),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () {
                          openAppSettings();
                        },
                        icon: const Icon(Icons.settings),
                        label: const Text('Ouvrir les paramètres'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              _Card(
                title: 'Pas',
                icon: Icons.directions_walk,
                iconBg: const Color(0xFFDBEAFE),
                iconColor: const Color(0xFF2563EB),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _steps == null ? '--' : '${_steps!}',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    if (_stepsTs != null)
                      Text(
                        '${_stepsTs!.hour.toString().padLeft(2, '0')}:${_stepsTs!.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                            color: Colors.black45, fontSize: 12),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Card(
                title: 'Statut piéton',
                icon: Icons.directions_run,
                iconBg: const Color(0xFFDCFCE7),
                iconColor: const Color(0xFF16A34A),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: _statusColor(_status).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: _statusColor(_status).withOpacity(0.35)),
                      ),
                      child: Text(
                        _prettyStatus(_status),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: _statusColor(_status),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (_statusTs != null)
                      Text(
                        '${_statusTs!.hour.toString().padLeft(2, '0')}:${_statusTs!.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                            color: Colors.black45, fontSize: 12),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Permissions',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _permissionGranted
                          ? 'Permission accordée.'
                          : 'Permission non accordée.',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _ensurePermission,
                      icon: const Icon(Icons.security),
                      label: const Text('Demander la permission'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Widget child;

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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
