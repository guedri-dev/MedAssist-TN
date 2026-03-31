import 'package:flutter/material.dart';
import 'package:heart_bpm/heart_bpm.dart';
import 'package:intl/intl.dart';
import 'package:medassist_tn/src/data/local/heart_bpm_storage.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

class HeartBpmPage extends StatefulWidget {
  const HeartBpmPage({super.key});

  @override
  State<HeartBpmPage> createState() => _HeartBpmPageState();
}

class _HeartBpmPageState extends State<HeartBpmPage> {
  bool _enabled = false;
  final List<SensorValue> _data = [];
  int? _bpm;
  double _alpha = 0.3;
  final _storage = HeartBpmStorage();
  List<HeartBpmMeasurement> _history = const [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final list = await _storage.load();
    if (!mounted) return;
    setState(() {
      _history = list;
    });
  }

  String _statusLabel(int bpm) {
    if (bpm < 60) return 'Bas';
    if (bpm <= 100) return 'Normal';
    return 'Élevé';
  }

  Color _statusColor(int bpm) {
    if (bpm < 60) return const Color(0xFF2563EB);
    if (bpm <= 100) return const Color(0xFF16A34A);
    return const Color(0xFFEF4444);
  }

  Future<void> _saveCurrentMeasurement() async {
    final bpm = _bpm;
    if (bpm == null) return;
    await _storage.add(
      HeartBpmMeasurement(bpm: bpm, measuredAt: DateTime.now()),
    );
    await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final bpm = _bpm;
    final status = bpm == null ? null : _statusLabel(bpm);
    final statusColor = bpm == null ? null : _statusColor(bpm);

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
              const Text(
                'Rythme cardiaque',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Mesurez votre BPM en couvrant la caméra avec votre doigt.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.7)),
                ),
                padding: const EdgeInsets.all(12),
                child: const Text(
                  'Note: Ceci est une estimation basée sur la caméra. Les résultats peuvent varier et ne remplacent pas un avis médical.',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ),
              const SizedBox(height: 18),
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
                      Row(
                        children: [
                          const Icon(Icons.favorite, color: Color(0xFFEF4444)),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Mesure',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _bpm == null ? '-- BPM' : '${_bpm!} BPM',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (bpm != null)
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: statusColor!.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color: statusColor.withOpacity(0.35)),
                              ),
                              child: Text(
                                status!,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Référence repos adulte: 60–100 BPM.',
                                style: TextStyle(
                                    color: Colors.black54, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 14),
                      if (_enabled)
                        HeartBPMDialog(
                          context: context,
                          alpha: _alpha,
                          onRawData: (value) {
                            setState(() {
                              if (_data.length == 100) _data.removeAt(0);
                              _data.add(value);
                            });
                          },
                          onBPM: (value) {
                            setState(() {
                              _bpm = value;
                            });
                          },
                        ),
                      if (!_enabled)
                        Container(
                          height: 220,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: const Text(
                            'Appuie sur “Démarrer” pour lancer la mesure.',
                            style: TextStyle(color: Colors.black54),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const SizedBox(height: 14),
                      const Text(
                        'Lissage (α)',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Slider(
                        value: _alpha,
                        min: 0.05,
                        max: 0.95,
                        divisions: 18,
                        label: _alpha.toStringAsFixed(2),
                        onChanged: (v) {
                          setState(() {
                            _alpha = v;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _enabled = !_enabled;
                            if (!_enabled) {
                              _data.clear();
                              _bpm = null;
                            }
                          });
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _enabled
                              ? const Color(0xFF111827)
                              : const Color(0xFF2563EB),
                        ),
                        icon: Icon(
                          _enabled
                              ? Icons.stop_circle_rounded
                              : Icons.favorite_rounded,
                        ),
                        label: Text(_enabled ? 'Arrêter' : 'Démarrer'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: bpm == null ? null : _saveCurrentMeasurement,
                        icon: const Icon(Icons.save),
                        label: const Text('Enregistrer cette mesure'),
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
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Comment ça fonctionne ?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '1) En couvrant la lentille avec le doigt, la caméra détecte de petites variations de couleur liées au flux sanguin.\n'
                        '2) Le signal est filtré et on repère des pics (battements).\n'
                        '3) Les intervalles entre pics donnent les battements par minute (BPM).\n\n'
                        'Le paramètre α (alpha) lisse la mesure: plus α est élevé, plus ça réagit vite mais c’est moins stable.',
                        style: TextStyle(color: Colors.black54),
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
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Conseils: active le flash si disponible, reste immobile, et couvre entièrement la caméra avec le doigt.',
                    style: TextStyle(color: Colors.black54),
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Historique',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _history.isEmpty
                                ? null
                                : () async {
                                    await _storage.clear();
                                    await _loadHistory();
                                  },
                            child: const Text('Vider'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_history.isEmpty)
                        const Text(
                          'Aucune mesure enregistrée.',
                          style: TextStyle(color: Colors.black54),
                        )
                      else
                        ..._history.take(8).map((m) {
                          final label = _statusLabel(m.bpm);
                          final c = _statusColor(m.bpm);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: c.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    '${m.bpm}',
                                    style: TextStyle(
                                      color: c,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${m.bpm} BPM',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        DateFormat('dd/MM/yyyy HH:mm')
                                            .format(m.measuredAt),
                                        style: const TextStyle(
                                            color: Colors.black45,
                                            fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: c.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      color: c,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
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
