import 'package:flutter/material.dart';
import '../services/calendar_l10n.dart';
import '../services/language_provider.dart';
import '../services/translations.dart';

class _CropSeason {
  final IconData icon;
  final Color iconColor;
  final String nameKey; // translation key e.g. 'crop_rice'
  final String seasonKey; // 'kharif' | 'rabi' | 'yearRound'
  final String? sowMonths;
  final String? harvestMonths;
  final List<String> alerts;

  const _CropSeason({
    required this.icon,
    required this.iconColor,
    required this.nameKey,
    required this.seasonKey,
    this.sowMonths,
    this.harvestMonths,
    required this.alerts,
  });
}

const List<_CropSeason> _seasons = [
  // ── Kharif ──────────────────────────────────────────────────────────────
  _CropSeason(
    icon: Icons.grass, iconColor: Color(0xFFFBBF24),
    nameKey: 'crop_rice', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Oct–Nov',
    alerts: [
      'Jul–Aug: Blast risk — spray Tricyclazole if rains persist',
      'Aug–Sep: Bacterial Blight after flooding — improve drainage',
      'Sep: Brown Planthopper peak — monitor weekly',
    ],
  ),
  _CropSeason(
    icon: Icons.grass, iconColor: Color(0xFFF97316),
    nameKey: 'crop_maize', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Sep–Oct',
    alerts: [
      'Jun–Jul: Downy Mildew in seedlings — apply metalaxyl',
      'Aug–Sep: Northern Leaf Blight during tasseling — spray mancozeb',
      'Oct: Stalk Rot near harvest — harvest early if lodging observed',
    ],
  ),
  _CropSeason(
    icon: Icons.grass, iconColor: Color(0xFFD4A96A),
    nameKey: 'crop_jowar', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Sep–Oct',
    alerts: [
      'Jul: Downy Mildew at seedling stage — apply metalaxyl at sowing',
      'Aug: Grain Mold during heading — spray propiconazole',
      'Sep: Shoot Fly in late-sown crop — seed treatment with imidacloprid',
    ],
  ),
  _CropSeason(
    icon: Icons.grass, iconColor: Color(0xFFB8977E),
    nameKey: 'crop_bajra', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Sep–Oct',
    alerts: [
      'Jun–Jul: Downy Mildew — use resistant varieties, treat seed with metalaxyl',
      'Aug: Ergot on panicles — rogue infected panicles before spray harvest',
      'Aug–Sep: Blast in humid conditions — spray mancozeb',
    ],
  ),
  _CropSeason(
    icon: Icons.spa, iconColor: Color(0xFF86EFAC),
    nameKey: 'crop_arhar', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Jan–Feb',
    alerts: [
      'Aug: Fusarium Wilt — use disease-free seed, apply Trichoderma at sowing',
      'Sep–Oct: Sterility Mosaic — control mite vectors early',
      'Nov–Dec: Pod Borer at flowering — spray B.t. or quinalphos',
    ],
  ),
  _CropSeason(
    icon: Icons.spa, iconColor: Color(0xFF4ADE80),
    nameKey: 'crop_moong', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Aug–Sep',
    alerts: [
      'Jul: Yellow Mosaic Virus via whitefly — spray imidacloprid immediately',
      'Jul–Aug: Cercospora Leaf Spot — spray carbendazim at 30 DAS',
      'Aug: Powdery Mildew — apply wettable sulfur',
    ],
  ),
  _CropSeason(
    icon: Icons.spa, iconColor: Color(0xFFCBD5E1),
    nameKey: 'crop_urad', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Sep–Oct',
    alerts: [
      'Jul: Yellow Mosaic Virus — same as Moong, control whitefly immediately',
      'Aug: Leaf Crinkle Virus — rogue infected plants early',
      'Sep: Anthracnose on pods — spray mancozeb at pod formation',
    ],
  ),
  _CropSeason(
    icon: Icons.spa, iconColor: Color(0xFFFB923C),
    nameKey: 'crop_soybean', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Oct–Nov',
    alerts: [
      'Jun–Jul: Stem Fly at seedling stage — spray dimethoate',
      'Jul: Yellow Mosaic Virus via whitefly — control early, remove infected plants',
      'Aug–Sep: Pod Borer at flowering — spray quinalphos',
    ],
  ),
  _CropSeason(
    icon: Icons.spa, iconColor: Color(0xFFA16207),
    nameKey: 'crop_groundnut', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul', harvestMonths: 'Sep–Oct',
    alerts: [
      'Jul: Tikka Leaf Spot — spray chlorothalonil at 45 DAS',
      'Aug: Stem Rot if soil waterlogged — apply Trichoderma',
      'Aug–Sep: Rust before 60 DAS — spray mancozeb',
    ],
  ),
  _CropSeason(
    icon: Icons.local_fire_department, iconColor: Color(0xFFEF4444),
    nameKey: 'crop_chilli', seasonKey: 'kharif',
    sowMonths: 'Jun–Jul / Nov–Dec', harvestMonths: '3–4 months after flowering',
    alerts: [
      'Jun: Damping off in nursery — use treated seed',
      'Jul–Aug: Leaf Curl via whitefly — install sticky traps',
      'Sep–Oct: Anthracnose on ripe fruits — spray copper oxychloride',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFFE2E8F0),
    nameKey: 'crop_cotton', seasonKey: 'kharif',
    sowMonths: 'Apr–Jun', harvestMonths: 'Nov–Jan',
    alerts: [
      'Jun–Jul: Leaf Curl Virus via whitefly — install pheromone traps',
      'Aug: Pink Bollworm — spray spinosad',
      'Jul–Aug: Root Rot if waterlogged — improve drainage',
    ],
  ),
  // ── Rabi ─────────────────────────────────────────────────────────────────
  _CropSeason(
    icon: Icons.grass, iconColor: Color(0xFFFDE68A),
    nameKey: 'crop_wheat', seasonKey: 'rabi',
    sowMonths: 'Oct–Nov', harvestMonths: 'Mar–Apr',
    alerts: [
      'Dec–Jan: Yellow Rust in cool weather — spray propiconazole',
      'Jan–Feb: Powdery Mildew during flowering — apply sulfur',
      'Feb–Mar: Aphids on ears — spray imidacloprid',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFF9CA3AF),
    nameKey: 'crop_potato', seasonKey: 'rabi',
    sowMonths: 'Oct–Nov', harvestMonths: 'Jan–Feb',
    alerts: [
      'Oct: Black Scurf on seed tubers — treat with carbendazim before planting',
      'Nov–Jan: Late Blight in cool wet weather — spray mancozeb every 7–10 days',
      'Dec–Jan: Early Blight on older leaves — apply chlorothalonil',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFFC084FC),
    nameKey: 'crop_onion', seasonKey: 'rabi',
    sowMonths: 'Oct–Nov', harvestMonths: 'Mar–May',
    alerts: [
      'Oct: Damping off in nursery — drench with Trichoderma',
      'Nov–Jan: Purple Blotch in cool wet spells — spray mancozeb',
      'Jan–Feb: Thrips peak during bulbing — spray spinosad',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFFE0E0E0),
    nameKey: 'crop_garlic', seasonKey: 'rabi',
    sowMonths: 'Oct–Nov', harvestMonths: 'Feb–Apr',
    alerts: [
      'Nov–Dec: Purple Blotch — spray mancozeb at early signs',
      'Dec–Jan: Thrips on leaves — spray spinosad or dimethoate',
      'Feb: Basal Rot in wet soils — avoid waterlogging, apply carbendazim',
    ],
  ),
  _CropSeason(
    icon: Icons.spa, iconColor: Color(0xFFFDE68A),
    nameKey: 'crop_chickpea', seasonKey: 'rabi',
    sowMonths: 'Oct–Nov', harvestMonths: 'Feb–Mar',
    alerts: [
      'Nov: Collar Rot at seedling — apply Trichoderma at sowing',
      'Dec–Jan: Ascochyta Blight in humid conditions — spray mancozeb',
      'Jan–Feb: Pod Borer peak — spray B.t. or indoxacarb at 10% flowering',
    ],
  ),
  _CropSeason(
    icon: Icons.spa, iconColor: Color(0xFFFF6B6B),
    nameKey: 'crop_lentil', seasonKey: 'rabi',
    sowMonths: 'Oct–Nov', harvestMonths: 'Feb–Mar',
    alerts: [
      'Nov–Dec: Rust in cool weather — spray mancozeb at first sign',
      'Dec–Jan: Stemphylium Blight in fog — apply carbendazim + mancozeb',
      'Jan: Aphids on tips — spray imidacloprid',
    ],
  ),
  _CropSeason(
    icon: Icons.local_florist, iconColor: Color(0xFFFBBF24),
    nameKey: 'crop_mustard', seasonKey: 'rabi',
    sowMonths: 'Oct–Nov', harvestMonths: 'Feb–Mar',
    alerts: [
      'Nov–Dec: White Rust / Alternaria at first sign — spray metalaxyl',
      'Dec–Jan: Aphid colonies on shoot tips — spray dimethoate',
      'Jan–Feb: Alternaria Blight on pods — apply mancozeb',
    ],
  ),
  // ── Year-round ────────────────────────────────────────────────────────────
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFFF87171),
    nameKey: 'crop_tomato', seasonKey: 'yearRound',
    sowMonths: 'Jun–Jul / Oct–Nov', harvestMonths: '2–3 months after sowing',
    alerts: [
      'Jun–Sep: Late Blight in humid conditions — spray mancozeb',
      'Oct–Feb: Powdery Mildew in cool spells — apply sulfur',
      'Year-round: Leaf Curl via whitefly — install sticky traps',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFF7C3AED),
    nameKey: 'crop_brinjal', seasonKey: 'yearRound',
    sowMonths: 'Jun–Jul / Nov–Dec', harvestMonths: '3–4 months after transplanting',
    alerts: [
      'Jun–Sep: Shoot & Fruit Borer — spray spinosad, install pheromone traps',
      'Oct–Feb: Phomopsis Blight — spray copper oxychloride',
      'Year-round: Little Leaf (Phytoplasma) — control leafhopper immediately',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFF34D399),
    nameKey: 'crop_okra', seasonKey: 'yearRound',
    sowMonths: 'Feb–Mar / Jun–Jul', harvestMonths: '50–60 days after sowing',
    alerts: [
      'Jun–Aug: Yellow Vein Mosaic via whitefly — spray imidacloprid',
      'Jul–Sep: Powdery Mildew — apply wettable sulfur',
      'Aug: Fruit Borer — spray B.t. or quinalphos',
    ],
  ),
  _CropSeason(
    icon: Icons.local_florist, iconColor: Color(0xFFFDE047),
    nameKey: 'crop_turmeric', seasonKey: 'yearRound',
    sowMonths: 'Apr–May', harvestMonths: 'Jan–Mar',
    alerts: [
      'Jun–Aug: Rhizome Rot in waterlogged soils — improve drainage, apply Trichoderma',
      'Jul–Sep: Leaf Blotch — spray mancozeb at 45 DAS',
      'Aug–Oct: Shoot Borer — spray dimethoate monthly',
    ],
  ),
  _CropSeason(
    icon: Icons.local_florist, iconColor: Color(0xFFD4A96A),
    nameKey: 'crop_ginger', seasonKey: 'yearRound',
    sowMonths: 'Apr–May', harvestMonths: 'Nov–Jan',
    alerts: [
      'Jun–Aug: Soft Rot (Pythium) in rains — apply metalaxyl, ensure drainage',
      'Jul–Sep: Leaf Spot — spray mancozeb + carbendazim',
      'Sep–Oct: Bacterial Wilt — rogue infected clumps, drench with copper sulfate',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFFFEF08A),
    nameKey: 'crop_banana', seasonKey: 'yearRound',
    alerts: [
      'Jun–Aug: Sigatoka Leaf Spot — remove old leaves every 6 weeks',
      'Mar–May: Panama Wilt — inspect plant bases monthly, remove infected plants',
      'Year-round: Bunchy Top Virus via aphids — control aphids immediately',
    ],
  ),
  _CropSeason(
    icon: Icons.eco, iconColor: Color(0xFFFB923C),
    nameKey: 'crop_mango', seasonKey: 'yearRound',
    alerts: [
      'Jan–Mar: Powdery Mildew at bud burst — spray sulfur before flowering',
      'Mar–Apr: Anthracnose at fruit set — apply carbendazim',
      'Feb: Malformation — prune infected panicles before they open',
    ],
  ),
  _CropSeason(
    icon: Icons.grass, iconColor: Color(0xFF86EFAC),
    nameKey: 'crop_sugarcane', seasonKey: 'yearRound',
    sowMonths: 'Feb–Mar / Oct', harvestMonths: '10–12 months after planting',
    alerts: [
      'Jul–Sep: Red Rot on waterlogged ratoons — rogue infected clumps',
      'Year-round: Smut — use disease-free setts',
      'After rain: Wilt — improve field drainage immediately',
    ],
  ),
];

class CalendarScreen extends StatelessWidget {
  final String lang;
  const CalendarScreen({super.key, required this.lang});

  String _t(String key) => AppTranslations.get(appLang.value, key);

  Color _seasonColor(String key) {
    if (key == 'kharif') return const Color(0xFF4ADE80);
    if (key == 'rabi') return const Color(0xFF60A5FA);
    return const Color(0xFFFBBF24);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10211A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        title: Text(
          _t('cropCalendar'),
          style: const TextStyle(color: Color(0xFFB7E4C7)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFB7E4C7)),
      ),
      body: SafeArea(
        top: false,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: _seasons.length,
          itemBuilder: (_, i) => _buildCropTile(_seasons[i]),
        ),
      ),
    );
  }

  Widget _buildCropTile(_CropSeason crop) {
    final seasonColor = _seasonColor(crop.seasonKey);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF16241C).withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D6A4F)),
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: crop.iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: crop.iconColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Icon(crop.icon, color: crop.iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _t(crop.nameKey),
                  style: const TextStyle(
                    color: Color(0xFFB7E4C7),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: seasonColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: seasonColor.withValues(alpha: 0.5)),
                ),
                child: Text(
                  _t(crop.seasonKey),
                  style: TextStyle(color: seasonColor, fontSize: 10),
                ),
              ),
            ],
          ),
          children: [
            if (crop.sowMonths != null) ...[
              _buildRow(Icons.eco, const Color(0xFF4ADE80),
                  _t('sowingTime'),
                  CalendarL10n.months(appLang.value, crop.sowMonths!)),
              const SizedBox(height: 4),
            ],
            if (crop.harvestMonths != null) ...[
              _buildRow(Icons.agriculture, const Color(0xFFFBBF24),
                  _t('harvestTime'),
                  CalendarL10n.months(appLang.value, crop.harvestMonths!)),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Color(0xFFFBBF24), size: 14),
                const SizedBox(width: 6),
                Text(
                  _t('diseaseAlerts'),
                  style: const TextStyle(
                    color: Color(0xFFFBBF24),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...CalendarL10n.alerts(appLang.value, crop.nameKey, crop.alerts).map(
              (alert) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  ', style: TextStyle(color: Color(0xFF40916C))),
                    Expanded(
                      child: Text(
                        alert,
                        style: const TextStyle(
                          color: Color(0xFF74C69D),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(IconData icon, Color color, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(color: Color(0xFF40916C), fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF74C69D),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
