import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../data/disease_database.dart';
import '../data/disease_l10n.dart';
import '../services/language_provider.dart';
import '../services/translations.dart';
import 'result_screen.dart';


class OfflineScreen extends StatefulWidget {
  /// Image to attach when a disease card opens the result screen.
  /// Null when the guide is opened directly (browse mode, not after a scan).
  final Uint8List? imageBytes;
  final String lang;

  const OfflineScreen({
    super.key,
    this.imageBytes,
    required this.lang,
  });

  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

/// Icon + accent colour + translation key for each disease-database crop.
/// Keyed by the English crop name used in DiseaseDatabase.
const Map<String, (IconData, Color, String)> _cropMeta = {
  'Rice': (Icons.grass, Color(0xFFFBBF24), 'crop_rice'),
  'Wheat': (Icons.grass, Color(0xFFFDE68A), 'crop_wheat'),
  'Tomato': (Icons.eco, Color(0xFFF87171), 'crop_tomato'),
  'Cotton': (Icons.eco, Color(0xFFE2E8F0), 'crop_cotton'),
  'Sugarcane': (Icons.grass, Color(0xFF86EFAC), 'crop_sugarcane'),
  'Maize': (Icons.grass, Color(0xFFF97316), 'crop_maize'),
  'Potato': (Icons.eco, Color(0xFF9CA3AF), 'crop_potato'),
  'Onion': (Icons.eco, Color(0xFFC084FC), 'crop_onion'),
  'Chilli': (Icons.local_fire_department, Color(0xFFEF4444), 'crop_chilli'),
  'Groundnut': (Icons.spa, Color(0xFFA16207), 'crop_groundnut'),
  'Soybean': (Icons.spa, Color(0xFFFB923C), 'crop_soybean'),
  'Mustard': (Icons.local_florist, Color(0xFFFBBF24), 'crop_mustard'),
  'Banana': (Icons.eco, Color(0xFFFEF08A), 'crop_banana'),
  'Mango': (Icons.eco, Color(0xFFFB923C), 'crop_mango'),
  'Chickpea': (Icons.spa, Color(0xFFFDE68A), 'crop_chickpea'),
  'Brinjal': (Icons.eco, Color(0xFF7C3AED), 'crop_brinjal'),
  'Okra': (Icons.eco, Color(0xFF34D399), 'crop_okra'),
  'Turmeric': (Icons.local_florist, Color(0xFFFDE047), 'crop_turmeric'),
  'Garlic': (Icons.eco, Color(0xFFE0E0E0), 'crop_garlic'),
};

class _OfflineScreenState extends State<OfflineScreen> {
  String? _selectedCrop;

  // Browse mode = opened directly from home, not after a network failure.
  bool get _browseMode => widget.imageBytes == null;

  /// Localised display name for an English crop name from the database.
  String _cropName(String englishName) {
    final key = _cropMeta[englishName]?.$3;
    return key != null ? _t(key) : englishName;
  }

  String _t(String key) => AppTranslations.get(appLang.value, key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10211A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        title: Text(_browseMode ? _t('diseaseGuide') : _t('offlineGuide'),
            style: const TextStyle(color: Color(0xFFB7E4C7))),
        iconTheme: const IconThemeData(color: Color(0xFFB7E4C7)),
        leading: _selectedCrop != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _selectedCrop = null),
              )
            : null,
      ),
      body: SafeArea(
        top: false,
        child: _selectedCrop == null ? _buildCropGrid() : _buildDiseaseList(),
      ),
    );
  }

  Widget _buildCropGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            _t('selectCrop'),
            style: const TextStyle(
              color: Color(0xFF74C69D),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
            ),
            itemCount: DiseaseDatabase.crops.length,
            itemBuilder: (_, i) {
              final name = DiseaseDatabase.crops[i];
              final meta = _cropMeta[name];
              final icon = meta?.$1 ?? Icons.eco;
              final color = meta?.$2 ?? const Color(0xFF74C69D);
              return GestureDetector(
                onTap: () => setState(() => _selectedCrop = name),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF16241C).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF2D6A4F)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: color.withValues(alpha: 0.4)),
                        ),
                        child: Icon(icon, color: color, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _cropName(name),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFB7E4C7),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDiseaseList() {
    final diseases = DiseaseDatabase.forCrop(_selectedCrop!);
    final meta = _cropMeta[_selectedCrop!];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Row(
            children: [
              Icon(meta?.$1 ?? Icons.eco,
                  color: meta?.$2 ?? const Color(0xFF74C69D), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${_cropName(_selectedCrop!)} — ${_t('commonDiseases')}',
                  style: const TextStyle(
                    color: Color(0xFF74C69D),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            _t('tapDisease'),
            style: const TextStyle(color: Color(0xFF40916C), fontSize: 12),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: diseases.length,
            itemBuilder: (_, i) => _buildDiseaseCard(diseases[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildDiseaseCard(LocalDisease rawDisease) {
    final disease = DiseaseL10n.localize(appLang.value, rawDisease);
    final severityColor = _severityColor(disease.severity);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              result: disease.toResult(),
              imageBytes: widget.imageBytes,
              lang: widget.lang,
              isDemo: true,
              skipSave: true,
              demoReason: _browseMode ? _t('diseaseGuideMsg') : _t('offlineDemoMsg'),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16241C).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2D6A4F)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    disease.diseaseName,
                    style: const TextStyle(
                      color: Color(0xFFB7E4C7),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    disease.symptoms,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF74C69D),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: severityColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: severityColor.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '${_t('severity')}: ${disease.severity}',
                      style: TextStyle(color: severityColor, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Color(0xFF40916C), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    if (_browseMode) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: const Color(0xFF1B4332).withValues(alpha: 0.5),
        child: Row(
          children: [
            const Icon(Icons.menu_book, color: Color(0xFF74C69D), size: 14),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _t('diseaseGuideMsg'),
                style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFF78350F).withValues(alpha: 0.3),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded,
              color: Color(0xFFFCD34D), size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _t('noConnection'),
              style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Color _severityColor(String severity) {
    final s = severity.toLowerCase();
    if (s == 'low') return const Color(0xFF4ADE80);
    if (s == 'medium') return const Color(0xFFFACC15);
    if (s == 'high') return const Color(0xFFF87171);
    return const Color(0xFF74C69D);
  }
}
