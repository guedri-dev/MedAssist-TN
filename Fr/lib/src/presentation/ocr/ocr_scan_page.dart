import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';
import 'package:image_picker/image_picker.dart';
import 'package:medassist_tn/src/presentation/widgets/app_bottom_nav.dart';

class OcrScanPage extends StatefulWidget {
  const OcrScanPage({super.key});

  @override
  State<OcrScanPage> createState() => _OcrScanPageState();
}

class _OcrScanPageState extends State<OcrScanPage> {
  String _scannedText = '';
  List<String> _medSuggestions = const [];
  XFile? _image;
  bool _loading = false;
  String? _error;

  Future<void> _pickAndExtract(ImageSource source) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final picker = ImagePicker();
      final img = await picker.pickImage(
        source: source,
        imageQuality: 90,
      );

      if (!mounted) return;

      if (img == null) {
        setState(() {
          _loading = false;
        });
        return;
      }

      setState(() {
        _image = img;
      });

      final text = await FlutterTesseractOcr.extractText(
        img.path,
        language: 'fra+eng',
        args: const {
          'psm': '4',
          'preserve_interword_spaces': '1',
        },
      );

      if (!mounted) return;
      setState(() {
        _scannedText = text;
        _medSuggestions = _extractMedicines(text);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Erreur OCR: $e';
        _loading = false;
      });
    }
  }

  List<String> _extractMedicines(String text) {
    // Heuristique simple (à améliorer ensuite):
    // - prend les lignes contenant un dosage (mg, g, ml, mcg, UI)
    // - ou des patterns de prise (1x, 2x, matin/soir)
    final lines = text
        .split(RegExp(r'[\n\r]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final dose = RegExp(r'\b(\d+(?:[\.,]\d+)?)\s?(mg|g|ml|mcg|µg|ui)\b',
        caseSensitive: false);
    final intake = RegExp(
      r'\b(\d\s?x\s?\/\s?jour|\d\s?x\s?par\s?jour|matin|midi|soir|coucher)\b',
      caseSensitive: false,
    );

    final candidates = <String>{};
    for (final l in lines) {
      if (dose.hasMatch(l) || intake.hasMatch(l)) {
        candidates.add(l);
      }
    }

    return candidates.take(8).toList();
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
              const Text(
                'Scanner ordonnance',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Prenez une photo de l’ordonnance puis lancez l’OCR (Tesseract).',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 14),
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
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Image',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (_loading)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_image == null)
                      Container(
                        height: 220,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: const Text(
                          'Aucune image sélectionnée.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      )
                    else
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          File(_image!.path),
                          height: 220,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return Container(
                              height: 220,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: const Color(0xFFE5E7EB)),
                              ),
                              child: const Text(
                                'Image sélectionnée.',
                                style: TextStyle(color: Colors.black54),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: _loading
                              ? null
                              : () => _pickAndExtract(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera),
                          label: const Text('Caméra'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _loading
                              ? null
                              : () => _pickAndExtract(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Galerie'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _loading
                              ? null
                              : () {
                                  setState(() {
                                    _image = null;
                                    _scannedText = '';
                                    _medSuggestions = const [];
                                    _error = null;
                                  });
                                },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Effacer'),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: const TextStyle(color: Color(0xFFB91C1C)),
                      ),
                    ]
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _InfoCard(
                title: 'Texte détecté',
                child: SelectableText(
                  _scannedText.isEmpty
                      ? 'Aucun texte pour le moment.'
                      : _scannedText,
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
              const SizedBox(height: 12),
              _InfoCard(
                title: 'Médicaments (suggestion)',
                subtitle:
                    'Extraction automatique basique. Vérifie toujours l’ordonnance.',
                child: _medSuggestions.isEmpty
                    ? const Text(
                        'Aucune suggestion.',
                        style: TextStyle(color: Colors.black54),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final m in _medSuggestions)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: const Color(0xFFE5E7EB)),
                                ),
                                child: Text(
                                  m,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF111827)),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              const _InfoCard(
                title: 'Conseils',
                child: Text(
                  '1) Bonne lumière et pas de reflet.\n'
                  '2) Évite le flou (pose le téléphone).\n'
                  '3) Prends la photo de près pour que les caractères soient nets.\n\n'
                  'Note: Tesseract peut être plus lent que ML Kit.\n'
                  'Astuce: on pourra améliorer la détection en filtrant les lignes, et en comparant avec ta liste de médicaments.',
                  style: TextStyle(color: Colors.black54),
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

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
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
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: const TextStyle(color: Colors.black54)),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
