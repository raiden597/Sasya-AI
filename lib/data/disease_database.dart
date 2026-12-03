import '../models/crop_result.dart';

class LocalDisease {
  final String crop;
  final String diseaseName;
  final String severity;
  final String symptoms;
  final List<String> treatment;
  final List<String> prevention;
  final String pesticide;

  const LocalDisease({
    required this.crop,
    required this.diseaseName,
    required this.severity,
    required this.symptoms,
    required this.treatment,
    required this.prevention,
    required this.pesticide,
  });

  CropAnalysisResult toResult() => CropAnalysisResult(
        cropName: crop,
        diseaseName: diseaseName,
        isHealthy: false,
        severity: severity,
        confidence: 'Reference',
        symptoms: symptoms,
        treatment: treatment,
        prevention: prevention,
        pesticide: pesticide,
      );
}

class DiseaseDatabase {
  /// Crop names (English keys). Display icons come from the screen's icon map;
  /// localized names from the translation keys.
  static const List<String> crops = [
    'Rice', 'Wheat', 'Tomato', 'Cotton', 'Sugarcane', 'Maize', 'Potato',
    'Onion', 'Chilli', 'Groundnut', 'Soybean', 'Mustard', 'Banana', 'Mango',
    'Chickpea', 'Brinjal', 'Okra', 'Turmeric', 'Garlic',
  ];

  static List<LocalDisease> forCrop(String crop) =>
      _diseases.where((d) => d.crop == crop).toList();

  static const List<LocalDisease> _diseases = [
    // ── RICE ──────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Rice',
      diseaseName: 'Rice Blast',
      severity: 'High',
      symptoms:
          'Diamond-shaped grey lesions with brown borders on leaves; neck rot causing white/empty heads',
      treatment: [
        'Remove and destroy infected plant material immediately',
        'Spray Tricyclazole 75% WP at 0.6g/L water',
        'Drain field water to reduce humidity',
      ],
      prevention: [
        'Use blast-resistant varieties (IR-64, Pusa Basmati)',
        'Avoid excess nitrogen fertilizer',
        'Maintain field sanitation — remove stubble after harvest',
      ],
      pesticide: 'Tricyclazole 75% WP (BEAM) — 0.6g/L water, 2 sprays 10 days apart',
    ),
    LocalDisease(
      crop: 'Rice',
      diseaseName: 'Bacterial Leaf Blight',
      severity: 'Medium',
      symptoms:
          'Water-soaked lesions at leaf margins turning yellow then white; milky bacterial ooze when stem is cut',
      treatment: [
        'Drain standing water from field',
        'Spray Copper Oxychloride 3g/L + Streptocycline 0.5g/L',
        'Reduce nitrogen application immediately',
      ],
      prevention: [
        'Use disease-free certified seed',
        'Avoid flood irrigation during tillering',
        'Plant resistant varieties (Pusa 44, Swarna Sub-1)',
      ],
      pesticide: 'Copper Oxychloride 50% WP — 3g/L + Streptocycline 0.5g/L water',
    ),
    LocalDisease(
      crop: 'Rice',
      diseaseName: 'Brown Plant Hopper',
      severity: 'High',
      symptoms:
          'Plants turn yellow then brown from base (hopper burn); small brown insects visible at stem base',
      treatment: [
        'Drain field for 3–5 days to expose insects',
        'Spray Buprofezin 25% SC at 1mL/L water',
        'Avoid excess nitrogen which attracts hoppers',
      ],
      prevention: [
        'Use resistant varieties (IR-36, Samba Mahsuri)',
        'Set up light traps for monitoring',
        'Avoid dense planting — maintain proper spacing',
      ],
      pesticide: 'Buprofezin 25% SC (Applaud) — 1mL/L water; or Imidacloprid 17.8% SL — 0.5mL/L',
    ),
    LocalDisease(
      crop: 'Rice',
      diseaseName: 'Sheath Blight',
      severity: 'Medium',
      symptoms:
          'Oval lesions with grey centers and brown borders on leaf sheath; lesions merge causing blight',
      treatment: [
        'Spray Hexaconazole 5% EC at 2mL/L water',
        'Reduce plant density if too dense',
        'Drain excess field water',
      ],
      prevention: [
        'Avoid very dense planting',
        'Balanced NPK fertilization — avoid excess nitrogen',
        'Remove crop debris after harvest',
      ],
      pesticide: 'Hexaconazole 5% EC (Contaf) — 2mL/L water, 2 sprays',
    ),

    // ── WHEAT ─────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Wheat',
      diseaseName: 'Yellow Rust (Stripe Rust)',
      severity: 'High',
      symptoms:
          'Bright yellow/orange pustules arranged in stripes along leaf veins; heavy yellowing of leaves',
      treatment: [
        'Spray Propiconazole 25% EC at 1mL/L water at first sign',
        'Apply Tebuconazole 25.9% EC at 1mL/L as alternative',
        'Remove severely infected plants from edges',
      ],
      prevention: [
        'Use resistant varieties (HD-2967, PBW-550)',
        'Early sowing (October–November)',
        'Monitor during cool wet weather (10–15°C)',
      ],
      pesticide: 'Propiconazole 25% EC (Tilt) — 1mL/L water; 2 sprays 15 days apart',
    ),
    LocalDisease(
      crop: 'Wheat',
      diseaseName: 'Powdery Mildew',
      severity: 'Medium',
      symptoms:
          'White powdery fungal growth on leaves, stem and spikes; yellowing and drying of affected parts',
      treatment: [
        'Spray Wettable Sulfur 80% WP at 3g/L water',
        'Apply Carbendazim 50% WP at 1g/L as alternative',
        'Remove heavily infected plant parts',
      ],
      prevention: [
        'Avoid overly dense planting',
        'Use resistant varieties',
        'Ensure good air circulation through proper spacing',
      ],
      pesticide: 'Wettable Sulfur 80% WP — 3g/L water; or Carbendazim 50% WP — 1g/L',
    ),
    LocalDisease(
      crop: 'Wheat',
      diseaseName: 'Loose Smut',
      severity: 'Medium',
      symptoms:
          'Entire ear head replaced by black powdery mass (spores); infected heads appear before healthy ones',
      treatment: [
        'Remove and burn infected heads before spores spread',
        'No in-season cure — plan seed treatment for next crop',
        'Use only certified seed next season',
      ],
      prevention: [
        'Hot water seed treatment: soak at 52°C for 10 minutes, then dry',
        'Treat seed with Carboxin + Thiram (Vitavax) at 2g/kg seed',
        'Use smut-resistant varieties',
      ],
      pesticide: 'Carboxin 37.5% + Thiram 37.5% DS (Vitavax Power) — 2g/kg seed treatment',
    ),

    // ── TOMATO ────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Tomato',
      diseaseName: 'Early Blight',
      severity: 'Medium',
      symptoms:
          'Brown spots with concentric rings (target-board pattern) on lower/older leaves; yellow halo around spots',
      treatment: [
        'Remove and destroy infected leaves immediately',
        'Spray Mancozeb 75% WP at 2g/L water',
        'Avoid overhead/sprinkler irrigation',
      ],
      prevention: [
        'Crop rotation — avoid tomato family crops in same plot',
        'Stake or cage plants to improve air circulation',
        'Mulch soil to reduce soil splash',
      ],
      pesticide: 'Mancozeb 75% WP (Indofil M-45) — 2g/L water, spray every 7–10 days',
    ),
    LocalDisease(
      crop: 'Tomato',
      diseaseName: 'Late Blight',
      severity: 'High',
      symptoms:
          'Large irregular dark brown water-soaked patches on leaves; white mold on leaf underside in humid conditions; fruit turns brown and rots',
      treatment: [
        'Spray Metalaxyl 8% + Mancozeb 64% WP at 2.5g/L immediately',
        'Remove and destroy infected plant parts',
        'Avoid working in field when wet to prevent spread',
      ],
      prevention: [
        'Use resistant varieties (Abhilash, Naveen)',
        'Avoid overhead irrigation',
        'Apply preventive fungicide sprays during cool wet spells',
      ],
      pesticide: 'Metalaxyl 8% + Mancozeb 64% WP (Ridomil Gold MZ) — 2.5g/L water',
    ),
    LocalDisease(
      crop: 'Tomato',
      diseaseName: 'Leaf Curl Virus',
      severity: 'High',
      symptoms:
          'Upward curling and yellowing of leaves; stunted growth; thick brittle leaves; flower and fruit drop',
      treatment: [
        'Uproot and destroy infected plants — no chemical cure for virus',
        'Control whitefly vector: spray Imidacloprid 0.5mL/L',
        'Remove nearby weed hosts',
      ],
      prevention: [
        'Use virus-resistant tomato varieties',
        'Install yellow sticky traps to monitor and catch whiteflies',
        'Use insect-proof nursery nets for raising seedlings',
      ],
      pesticide: 'Imidacloprid 17.8% SL (Confidor) — 0.5mL/L for whitefly vector control',
    ),
    LocalDisease(
      crop: 'Tomato',
      diseaseName: 'Fusarium Wilt',
      severity: 'High',
      symptoms:
          'Yellowing of lower leaves; wilting despite adequate watering; brown ring visible in cross-section of stem',
      treatment: [
        'Uproot and destroy infected plants — do not compost',
        'Drench soil with Carbendazim 1g/L around nearby plants',
        'Improve soil drainage',
      ],
      prevention: [
        'Crop rotation — at least 3 years before tomato again',
        'Soil solarization during summer (cover with plastic for 4–6 weeks)',
        'Use grafted seedlings on wilt-resistant rootstock',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L soil drench around plant base',
    ),

    // ── COTTON ────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Cotton',
      diseaseName: 'Leaf Curl Virus',
      severity: 'High',
      symptoms:
          'Upward or downward curling of leaves; thickened veins; leaf-like outgrowths (enations) on underside',
      treatment: [
        'Remove and destroy infected plants promptly',
        'Spray Thiamethoxam 0.4g/L to control whitefly vector',
        'No direct chemical cure for the virus',
      ],
      prevention: [
        'Use CLCuV-tolerant Bt cotton varieties',
        'Avoid late planting (sow before June 15)',
        'Install yellow sticky traps; remove weed hosts',
      ],
      pesticide: 'Thiamethoxam 25% WG (Actara) — 0.4g/L water for whitefly control',
    ),
    LocalDisease(
      crop: 'Cotton',
      diseaseName: 'Pink Bollworm',
      severity: 'High',
      symptoms:
          'Pink larvae inside bolls; "rosette" (failed) flowers; small holes in bolls; premature boll shedding',
      treatment: [
        'Spray Emamectin Benzoate 5% SG at 0.5g/L water',
        'Set up pheromone traps (8 traps/acre)',
        'Collect and destroy fallen bolls and squares',
      ],
      prevention: [
        'Early sowing before June 15',
        'Use Bt cotton varieties',
        'Destroy crop residue — do not leave standing stalks after harvest',
      ],
      pesticide: 'Emamectin Benzoate 5% SG (Proclaim) — 0.5g/L water; or Spinosad 45% SC — 0.3mL/L',
    ),
    LocalDisease(
      crop: 'Cotton',
      diseaseName: 'Root Rot',
      severity: 'High',
      symptoms:
          'Sudden wilting; reddish-brown discoloration of roots and stem base; plant collapses',
      treatment: [
        'Uproot and remove infected plants',
        'Drench soil with Copper Oxychloride 3g/L around nearby plants',
        'Improve field drainage urgently',
      ],
      prevention: [
        'Crop rotation with non-host crops (cereals)',
        'Avoid waterlogged conditions',
        'Seed treatment with Trichoderma viride 4g/kg seed',
      ],
      pesticide: 'Copper Oxychloride 50% WP — 3g/L soil drench; Trichoderma-based biocontrol',
    ),

    // ── SUGARCANE ─────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Sugarcane',
      diseaseName: 'Red Rot',
      severity: 'High',
      symptoms:
          'Red discoloration with white patches inside stalk; sour/alcoholic smell; withering of top leaves',
      treatment: [
        'Uproot and burn all infected stools immediately',
        'Do not use infected setts for planting',
        'Treat planting setts with Carbendazim 1g/L water soak',
      ],
      prevention: [
        'Use disease-free healthy setts from certified sources',
        'Hot water treatment of setts at 50°C for 2 hours',
        'Plant resistant varieties (Co-0238, CoJ-88)',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L water, soak setts for 30 minutes before planting',
    ),
    LocalDisease(
      crop: 'Sugarcane',
      diseaseName: 'Smut',
      severity: 'Medium',
      symptoms:
          'Black whip-like structure (sorus) emerging from the growing tip; plant is stunted with many thin tillers',
      treatment: [
        'Uproot and destroy infected clumps entirely',
        'Do not allow whip to release spores — bag it before removal',
        'Disinfect tools used near infected plants',
      ],
      prevention: [
        'Hot water treatment of setts at 52°C for 30 minutes',
        'Use smut-resistant varieties (Co-0238)',
        'Use certified disease-free planting material',
      ],
      pesticide: 'Carbendazim 50% WP + hot water (50°C) sett treatment before planting',
    ),
    LocalDisease(
      crop: 'Sugarcane',
      diseaseName: 'Wilt (Fusarium)',
      severity: 'Medium',
      symptoms:
          'Yellowing and drying of leaves from top; purple discoloration at nodes; hollow stalk with foul smell',
      treatment: [
        'Remove and destroy infected plants',
        'Improve field drainage',
        'Drench soil with Carbendazim 2g/L around affected area',
      ],
      prevention: [
        'Crop rotation — avoid continuous sugarcane',
        'Good field drainage to prevent waterlogging',
        'Use healthy certified setts; avoid mechanical injury',
      ],
      pesticide: 'Carbendazim 50% WP — 2g/L sett treatment soak for 30 minutes',
    ),

    // ── MAIZE ─────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Maize',
      diseaseName: 'Downy Mildew',
      severity: 'High',
      symptoms:
          'Pale green/yellow stripes on leaves; white downy fungal growth on leaf underside; excessive sterile tillering',
      treatment: [
        'Remove and destroy infected plants immediately',
        'Spray Metalaxyl 8% + Mancozeb 64% WP at 2.5g/L water',
        'Do not use infected fields for next maize crop',
      ],
      prevention: [
        'Treat seed with Metalaxyl 35% WS at 6g/kg seed',
        'Use resistant hybrids (HQPM-1, Pioneer varieties)',
        'Crop rotation with non-host crops',
      ],
      pesticide: 'Metalaxyl 8% + Mancozeb 64% WP — 2.5g/L water foliar spray',
    ),
    LocalDisease(
      crop: 'Maize',
      diseaseName: 'Northern Leaf Blight',
      severity: 'Medium',
      symptoms:
          'Long cigar-shaped grey-green to tan lesions (5–15cm) running with leaf veins; severe lesions merge',
      treatment: [
        'Spray Propiconazole 25% EC at 1mL/L water',
        'Remove lower infected leaves to reduce inoculum',
        'Apply at early tasseling stage for best results',
      ],
      prevention: [
        'Use resistant hybrids',
        'Crop rotation with non-grass crops',
        'Balanced NPK — avoid excess nitrogen',
      ],
      pesticide: 'Propiconazole 25% EC (Tilt) — 1mL/L water; or Mancozeb 75% WP — 2g/L',
    ),
    LocalDisease(
      crop: 'Maize',
      diseaseName: 'Stalk Rot',
      severity: 'High',
      symptoms:
          'Lower stalk becomes soft and spongy; plant lodges; pith turns grey-pink inside; premature ripening',
      treatment: [
        'Harvest early if stalk rot detected — do not wait for full maturity',
        'Remove and destroy infected plant material',
        'No effective in-season chemical treatment',
      ],
      prevention: [
        'Balanced NPK fertilization — potassium reduces stalk rot',
        'Avoid waterlogging; ensure good drainage',
        'Use tolerant hybrids; proper plant population',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L preventive soil drench at base; Trichoderma as biocontrol',
    ),

    // ── POTATO ────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Potato',
      diseaseName: 'Late Blight',
      severity: 'High',
      symptoms:
          'Brown/black water-soaked patches on leaves with pale green border; white mold on underside in humid weather; tubers turn brown and rot',
      treatment: [
        'Spray Metalaxyl 8% + Mancozeb 64% WP at 2.5g/L immediately',
        'Remove and destroy infected haulm (tops)',
        'Avoid overhead irrigation; improve air circulation',
      ],
      prevention: [
        'Use certified disease-free seed tubers',
        'Apply preventive fungicide sprays every 7 days in cool wet weather',
        'Ensure good drainage; avoid dense planting',
      ],
      pesticide: 'Metalaxyl 8% + Mancozeb 64% WP (Ridomil Gold) — 2.5g/L water',
    ),
    LocalDisease(
      crop: 'Potato',
      diseaseName: 'Early Blight',
      severity: 'Medium',
      symptoms:
          'Dark brown spots with concentric rings on older lower leaves; yellow halo; severe defoliation',
      treatment: [
        'Remove infected lower leaves',
        'Spray Mancozeb 75% WP at 2g/L water',
        'Avoid overhead irrigation',
      ],
      prevention: [
        'Crop rotation with non-solanaceous crops',
        'Balanced fertilization — adequate potassium',
        'Remove crop debris after harvest',
      ],
      pesticide: 'Mancozeb 75% WP (Indofil M-45) — 2g/L water; or Chlorothalonil 75% WP — 2g/L',
    ),
    LocalDisease(
      crop: 'Potato',
      diseaseName: 'Black Scurf (Rhizoctonia)',
      severity: 'Low',
      symptoms:
          'Black crusty patches (sclerotia) on tuber surface; stem canker at base; aerial tubers; stunted plants',
      treatment: [
        'Treat seed tubers with Carbendazim 2g/L soak before planting',
        'Avoid planting in cold wet soils',
        'Hill up soil around plants to reduce stem exposure',
      ],
      prevention: [
        'Use certified disease-free seed tubers',
        'Crop rotation — 3 years before potato again in same plot',
        'Plant at correct depth in well-drained soil',
      ],
      pesticide: 'Carbendazim 50% WP — 2g/L water, soak seed pieces for 30 minutes',
    ),

    // ── ONION ─────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Onion',
      diseaseName: 'Purple Blotch',
      severity: 'Medium',
      symptoms:
          'Small white sunken spots on leaves turning purple with yellow margin; severe tip dieback and leaf collapse',
      treatment: [
        'Spray Iprodione 50% WP at 2g/L water',
        'Apply Mancozeb 75% WP at 2g/L as alternative',
        'Remove severely infected leaves and destroy',
      ],
      prevention: [
        'Avoid overhead irrigation — use drip if possible',
        'Crop rotation with non-allium crops',
        'Balanced nutrition — avoid potassium deficiency',
      ],
      pesticide: 'Iprodione 50% WP (Rovral) — 2g/L water; or Mancozeb 75% WP — 2g/L',
    ),
    LocalDisease(
      crop: 'Onion',
      diseaseName: 'Thrips',
      severity: 'Medium',
      symptoms:
          'Silver-white streaks and distorted/curled leaves; tiny yellowish insects visible in leaf folds; stunted bulbs',
      treatment: [
        'Spray Imidacloprid 17.8% SL at 0.5mL/L water',
        'Install blue sticky traps (4–5 per acre)',
        'Apply Spinosad 45% SC at 0.3mL/L as alternative',
      ],
      prevention: [
        'Overhead irrigation helps wash thrips off plants',
        'Intercrop with coriander to attract natural predators',
        'Remove weed hosts around field boundaries',
      ],
      pesticide: 'Imidacloprid 17.8% SL (Confidor) — 0.5mL/L water; or Spinosad 45% SC — 0.3mL/L',
    ),
    LocalDisease(
      crop: 'Onion',
      diseaseName: 'Basal Rot',
      severity: 'High',
      symptoms:
          'Yellowing and dieback of outer leaves; pink/red discoloration at bulb base; roots rot; plant easily pulled out',
      treatment: [
        'Remove and destroy infected plants immediately',
        'Drench soil with Carbendazim 1g/L around nearby plants',
        'Improve field drainage',
      ],
      prevention: [
        'Crop rotation — avoid onion/garlic/leek family for 3 years',
        'Avoid waterlogging; raised bed planting',
        'Treat transplants with Carbendazim 1g/L dip before planting',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L soil drench or transplant dip',
    ),

    // ── CHILLI ────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Chilli',
      diseaseName: 'Anthracnose (Fruit Rot)',
      severity: 'High',
      symptoms:
          'Circular sunken tan-brown spots on ripe fruits; orange/salmon-coloured spore masses in centre; fruit rots and shrivels',
      treatment: [
        'Remove and destroy infected fruits immediately — do not leave on plant',
        'Spray Carbendazim 12% + Mancozeb 63% WP at 2g/L water',
        'Avoid wetting fruits during irrigation',
      ],
      prevention: [
        'Use disease-free certified seed',
        'Crop rotation — avoid chilli after tomato or potato',
        'Handle fruits carefully — avoid physical injury during harvest',
      ],
      pesticide: 'Carbendazim 12% + Mancozeb 63% WP (Companion) — 2g/L water, spray every 10 days',
    ),
    LocalDisease(
      crop: 'Chilli',
      diseaseName: 'Leaf Curl Virus',
      severity: 'High',
      symptoms:
          'Upward curling and yellowing of leaves; stunted plant; thick brittle leaves; severe flower and fruit drop',
      treatment: [
        'Uproot and destroy severely infected plants',
        'Spray Thiamethoxam 0.4g/L to control whitefly vector',
        'No chemical cure for the virus itself',
      ],
      prevention: [
        'Raise seedlings under insect-proof net',
        'Install yellow sticky traps (4–5/acre)',
        'Use virus-tolerant varieties if available',
      ],
      pesticide: 'Thiamethoxam 25% WG (Actara) — 0.4g/L for whitefly control; rotate with Imidacloprid',
    ),
    LocalDisease(
      crop: 'Chilli',
      diseaseName: 'Powdery Mildew',
      severity: 'Low',
      symptoms:
          'White powdery fungal patches on upper leaf surface; yellowing; premature leaf drop in severe cases',
      treatment: [
        'Spray Wettable Sulfur 80% WP at 3g/L water',
        'Apply Hexaconazole 5% EC at 2mL/L as alternative',
        'Improve air circulation by pruning dense growth',
      ],
      prevention: [
        'Avoid overly dense planting',
        'Do not over-irrigate — avoid high humidity',
        'Remove and destroy infected plant debris',
      ],
      pesticide: 'Wettable Sulfur 80% WP — 3g/L water; or Hexaconazole 5% EC — 2mL/L',
    ),

    // ── GROUNDNUT ─────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Groundnut',
      diseaseName: 'Tikka / Leaf Spot',
      severity: 'Medium',
      symptoms:
          'Circular brown spots on upper leaf surface with yellow halo; dark spots on leaf underside; premature defoliation',
      treatment: [
        'Spray Chlorothalonil 75% WP at 2g/L water',
        'Apply Carbendazim 50% WP at 1g/L as alternative',
        'Remove severely infected leaves',
      ],
      prevention: [
        'Crop rotation — avoid groundnut in same field continuously',
        'Balanced nitrogen and calcium nutrition',
        'Remove and destroy crop debris after harvest',
      ],
      pesticide: 'Chlorothalonil 75% WP (Kavach) — 2g/L water, spray every 10–14 days',
    ),
    LocalDisease(
      crop: 'Groundnut',
      diseaseName: 'Stem Rot (White Mold)',
      severity: 'High',
      symptoms:
          'White cottony fungal mat at stem base; small mustard-seed-sized brown sclerotia; rapid wilting and plant death',
      treatment: [
        'Remove and destroy infected plants including roots and soil around them',
        'Drench soil with Carbendazim 1g/L around nearby plants',
        'Improve drainage; avoid waterlogging',
      ],
      prevention: [
        'Deep plowing before planting to bury sclerotia',
        'Soil solarization during summer',
        'Apply Trichoderma harzianum as soil treatment at 2.5kg/acre',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L soil drench; Trichoderma harzianum biological control',
    ),
    LocalDisease(
      crop: 'Groundnut',
      diseaseName: 'Rust',
      severity: 'Medium',
      symptoms:
          'Small orange-brown pustules on leaf underside; yellow pustule ring visible from top; severe defoliation in late season',
      treatment: [
        'Spray Propiconazole 25% EC at 1mL/L water at first sign',
        'Apply Mancozeb 75% WP at 2g/L as protectant spray',
        'Start sprays before 60 days after sowing in rust-prone areas',
      ],
      prevention: [
        'Early planting to escape late-season rust pressure',
        'Crop rotation with non-legume crops',
        'Remove volunteer groundnut plants from field edges',
      ],
      pesticide: 'Propiconazole 25% EC (Tilt) — 1mL/L water; 2–3 sprays at 15-day intervals',
    ),

    // ── SOYBEAN ───────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Soybean',
      diseaseName: 'Yellow Mosaic Virus',
      severity: 'High',
      symptoms:
          'Bright yellow patches alternating with green on leaves; mosaic pattern; stunted growth; shrivelled pods',
      treatment: [
        'Uproot and destroy infected plants immediately',
        'Spray Thiamethoxam 0.4g/L to control whitefly vector',
        'No chemical cure for the virus itself',
      ],
      prevention: [
        'Use resistant varieties (JS-335, NRC-37)',
        'Treat seed with Imidacloprid 70% WS at 5g/kg seed',
        'Install yellow sticky traps; remove weed hosts',
      ],
      pesticide: 'Thiamethoxam 25% WG (Actara) — 0.4g/L for whitefly control',
    ),
    LocalDisease(
      crop: 'Soybean',
      diseaseName: 'Stem Fly',
      severity: 'Medium',
      symptoms:
          'Wilting of seedlings; yellowing of cotyledonary leaves; maggots visible inside stem; dead heart symptom',
      treatment: [
        'Spray Dimethoate 30% EC at 2mL/L water at seedling stage',
        'Apply Triazophos 40% EC at 2mL/L as alternative',
        'Remove and destroy wilted seedlings',
      ],
      prevention: [
        'Treat seed with Thiamethoxam 70% WS at 3g/kg seed',
        'Early sowing (June 15–July 15) to avoid peak fly population',
        'Avoid dense planting',
      ],
      pesticide: 'Dimethoate 30% EC — 2mL/L water; or Thiamethoxam 70% WS — 3g/kg seed treatment',
    ),
    LocalDisease(
      crop: 'Soybean',
      diseaseName: 'Pod Borer (Legume Pod Borer)',
      severity: 'High',
      symptoms:
          'Circular holes on pods; caterpillars inside pods feeding on seeds; webbing on pods; shrivelled seeds',
      treatment: [
        'Spray Emamectin Benzoate 5% SG at 0.5g/L water at pod formation',
        'Apply Chlorantraniliprole 18.5% SC at 0.4mL/L as alternative',
        'Set up pheromone traps for monitoring',
      ],
      prevention: [
        'Install pheromone traps (5/acre) from flowering stage',
        'Intercrop with sorghum or maize as trap crop',
        'Spray NSKE (Neem Seed Kernel Extract) 5% as early deterrent',
      ],
      pesticide: 'Emamectin Benzoate 5% SG (Proclaim) — 0.5g/L; or Chlorantraniliprole 18.5% SC — 0.4mL/L',
    ),

    // ── MUSTARD ───────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Mustard',
      diseaseName: 'White Rust (Alternaria)',
      severity: 'High',
      symptoms:
          'White blister-like pustules on leaves, stem and pods; distortion of pods; chalky white growth on infected parts',
      treatment: [
        'Spray Metalaxyl 8% + Mancozeb 64% WP at 2.5g/L water',
        'Apply Ridomil Gold MZ at first sign of disease',
        'Remove severely infected plant parts',
      ],
      prevention: [
        'Use resistant varieties (Pusa Bold, Varuna)',
        'Avoid dense sowing; maintain proper row spacing',
        'Crop rotation with non-crucifer crops',
      ],
      pesticide: 'Metalaxyl 8% + Mancozeb 64% WP (Ridomil Gold MZ) — 2.5g/L water',
    ),
    LocalDisease(
      crop: 'Mustard',
      diseaseName: 'Alternaria Blight',
      severity: 'Medium',
      symptoms:
          'Dark brown circular spots with concentric rings on leaves; spots on pods cause shrivelling; severe defoliation',
      treatment: [
        'Spray Mancozeb 75% WP at 2g/L water at first sign',
        'Apply Iprodione 50% WP at 2g/L as alternative',
        'Remove infected crop debris',
      ],
      prevention: [
        'Seed treatment with Thiram 75% WP at 3g/kg seed',
        'Crop rotation; avoid mustard after mustard',
        'Balanced nutrition — avoid excess nitrogen',
      ],
      pesticide: 'Mancozeb 75% WP (Indofil M-45) — 2g/L water; spray every 10 days',
    ),
    LocalDisease(
      crop: 'Mustard',
      diseaseName: 'Aphids (Mustard Aphid)',
      severity: 'High',
      symptoms:
          'Dense colonies of small greenish insects on growing tips, flowers and pods; honeydew and sooty mold; stunted growth',
      treatment: [
        'Spray Dimethoate 30% EC at 1.5mL/L water',
        'Apply Imidacloprid 17.8% SL at 0.5mL/L as alternative',
        'Spray during early morning when aphids are active',
      ],
      prevention: [
        'Early sowing (October) to escape peak aphid season',
        'Install yellow sticky traps for monitoring',
        'Conserve natural enemies like ladybird beetles',
      ],
      pesticide: 'Dimethoate 30% EC — 1.5mL/L water; or Imidacloprid 17.8% SL — 0.5mL/L',
    ),

    // ── BANANA ────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Banana',
      diseaseName: 'Panama Wilt (Fusarium Wilt)',
      severity: 'High',
      symptoms:
          'Yellowing of older outer leaves from margins inward; leaves collapse at petiole; brown discoloration inside pseudostem',
      treatment: [
        'Uproot and destroy infected plants — do not compost',
        'Drench soil with Carbendazim 2g/L around nearby plants',
        'No effective chemical cure — focus on prevention',
      ],
      prevention: [
        'Use Fusarium-resistant varieties (Grand Naine, Robusta)',
        'Use tissue culture planting material',
        'Soil solarization before planting; avoid waterlogging',
      ],
      pesticide: 'Carbendazim 50% WP — 2g/L soil drench; Trichoderma viride 2.5kg/acre soil application',
    ),
    LocalDisease(
      crop: 'Banana',
      diseaseName: 'Sigatoka Leaf Spot',
      severity: 'Medium',
      symptoms:
          'Pale yellow streaks on leaves turning brown with grey center and yellow halo; severe leaf death reduces yield',
      treatment: [
        'Spray Propiconazole 25% EC at 1mL/L water',
        'Apply Mancozeb 75% WP at 2g/L as protectant spray',
        'Remove and destroy severely infected leaves',
      ],
      prevention: [
        'Remove old/dead leaves regularly',
        'Ensure proper plant spacing for air circulation',
        'Avoid overhead irrigation',
      ],
      pesticide: 'Propiconazole 25% EC (Tilt) — 1mL/L water; or Mancozeb 75% WP — 2g/L',
    ),
    LocalDisease(
      crop: 'Banana',
      diseaseName: 'Banana Bunchy Top Virus',
      severity: 'High',
      symptoms:
          'Stunted new leaves; dark green streaks on leaf margins and midrib; leaves bunched at top; no fruit production',
      treatment: [
        'Uproot and destroy infected plants immediately',
        'Apply kerosene into pseudostem before uprooting to kill the plant',
        'Control aphid vector with Dimethoate 1.5mL/L spray',
      ],
      prevention: [
        'Use virus-free tissue culture planting material only',
        'Control banana aphid (Pentalonia nigronervosa) regularly',
        'Remove and destroy infected suckers',
      ],
      pesticide: 'Dimethoate 30% EC — 1.5mL/L water for aphid vector control',
    ),

    // ── MANGO ─────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Mango',
      diseaseName: 'Anthracnose',
      severity: 'High',
      symptoms:
          'Black irregular spots on leaves, flowers and fruits; flower and fruit drop; dark sunken lesions on ripe fruit',
      treatment: [
        'Spray Carbendazim 50% WP at 1g/L water at pre-flowering',
        'Apply Copper Oxychloride 50% WP at 3g/L as alternative',
        'Remove and destroy infected flowers and fruits',
      ],
      prevention: [
        'Spray preventively before flowering and fruit set',
        'Prune tree canopy for good air circulation',
        'Collect and destroy fallen infected fruits',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L water; or Copper Oxychloride 50% WP — 3g/L; 3 sprays',
    ),
    LocalDisease(
      crop: 'Mango',
      diseaseName: 'Powdery Mildew',
      severity: 'Medium',
      symptoms:
          'White powdery growth on young leaves, flowers and small fruits; flower drop; fruit set failure',
      treatment: [
        'Spray Wettable Sulfur 80% WP at 3g/L water at bud burst',
        'Apply Hexaconazole 5% EC at 2mL/L as alternative',
        'Repeat spray at 15-day intervals during flowering',
      ],
      prevention: [
        'Prune dense canopy to improve air circulation',
        'Apply preventive sulfur sprays before flowering',
        'Avoid over-irrigation during flowering',
      ],
      pesticide: 'Wettable Sulfur 80% WP — 3g/L water; or Hexaconazole 5% EC — 2mL/L',
    ),
    LocalDisease(
      crop: 'Mango',
      diseaseName: 'Mango Malformation',
      severity: 'Medium',
      symptoms:
          'Bunchy, vegetative shoots instead of normal flower panicles; small, tightly packed flowers; no fruit set',
      treatment: [
        'Prune and destroy malformed vegetative/floral shoots 15–30cm below infected part',
        'Spray NAA (Naphthalene Acetic Acid) 200ppm after pruning',
        'No complete cure — reduce inoculum by pruning',
      ],
      prevention: [
        'Use certified disease-free grafted planting material',
        'Spray Carbendazim 0.1% at bud break stage',
        'Disinfect pruning tools with 1% sodium hypochlorite',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L water spray at bud break; NAA 200ppm post-pruning',
    ),

    // ── CHICKPEA ──────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Chickpea',
      diseaseName: 'Fusarium Wilt',
      severity: 'High',
      symptoms:
          'Sudden drooping and yellowing of the whole plant; roots show dark internal discoloration when split; patches of dead plants in the field',
      treatment: [
        'Uproot and destroy wilted plants — do not compost',
        'Drench soil with Carbendazim 1g/L around nearby plants',
        'No in-season cure — plan resistant seed and rotation for next crop',
      ],
      prevention: [
        'Use wilt-resistant varieties (JG-62, Avrodhi)',
        'Treat seed with Trichoderma viride 4g/kg before sowing',
        'Long crop rotation — avoid chickpea in the same field for 3 years',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L soil drench; Trichoderma viride seed treatment 4g/kg',
    ),
    LocalDisease(
      crop: 'Chickpea',
      diseaseName: 'Ascochyta Blight',
      severity: 'High',
      symptoms:
          'Brown sunken spots with dark concentric rings on leaves, stems and pods; stems girdle and break; spreads fast in cool humid weather',
      treatment: [
        'Spray Chlorothalonil 75% WP at 2g/L water at first sign',
        'Apply Mancozeb 75% WP at 2.5g/L as alternative',
        'Remove and destroy severely infected debris',
      ],
      prevention: [
        'Use disease-free certified seed',
        'Seed treatment with Thiram + Carbendazim at 2g/kg',
        'Avoid dense sowing; ensure good air movement',
      ],
      pesticide: 'Chlorothalonil 75% WP — 2g/L water; or Mancozeb 75% WP — 2.5g/L, 2–3 sprays',
    ),
    LocalDisease(
      crop: 'Chickpea',
      diseaseName: 'Pod Borer (Helicoverpa)',
      severity: 'High',
      symptoms:
          'Round holes bored into pods; caterpillar inside eating developing seeds; flowers and small pods drop',
      treatment: [
        'Spray Emamectin Benzoate 5% SG at 0.4g/L at pod formation',
        'Apply Indoxacarb 14.5% SC at 0.5mL/L as alternative',
        'Install pheromone traps (5/acre) and bird perches',
      ],
      prevention: [
        'Spray NSKE (Neem Seed Kernel Extract) 5% at flowering',
        'Intercrop with coriander/mustard to attract natural enemies',
        'Deep summer ploughing to expose resting pupae',
      ],
      pesticide: 'Emamectin Benzoate 5% SG — 0.4g/L water; or Indoxacarb 14.5% SC — 0.5mL/L',
    ),

    // ── BRINJAL ───────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Brinjal',
      diseaseName: 'Shoot & Fruit Borer',
      severity: 'High',
      symptoms:
          'Wilting/drooping of young shoots ("dead hearts"); bored holes in fruits filled with excreta; fruits unfit to eat',
      treatment: [
        'Clip and destroy bored shoots and fruits twice a week',
        'Spray Emamectin Benzoate 5% SG at 0.4g/L water',
        'Install pheromone traps to mass-trap male moths',
      ],
      prevention: [
        'Use resistant/tolerant varieties',
        'Remove and destroy crop residue after harvest',
        'Avoid carbofuran; rotate insecticide groups to prevent resistance',
      ],
      pesticide: 'Emamectin Benzoate 5% SG — 0.4g/L; or Spinosad 45% SC — 0.3mL/L water',
    ),
    LocalDisease(
      crop: 'Brinjal',
      diseaseName: 'Phomopsis Blight',
      severity: 'Medium',
      symptoms:
          'Grey-brown spots with dark margins on leaves; soft sunken rotting spots on fruits; seedling blight in nursery',
      treatment: [
        'Remove and destroy infected fruits and leaves',
        'Spray Mancozeb 75% WP at 2g/L water',
        'Avoid overhead irrigation that wets foliage',
      ],
      prevention: [
        'Use disease-free certified seed; treat with Thiram 3g/kg',
        'Crop rotation with non-solanaceous crops',
        'Stake plants for air circulation; avoid water splash',
      ],
      pesticide: 'Mancozeb 75% WP — 2g/L water; or Carbendazim 50% WP — 1g/L',
    ),
    LocalDisease(
      crop: 'Brinjal',
      diseaseName: 'Little Leaf',
      severity: 'High',
      symptoms:
          'Leaves become very small, soft and pale; excessive bushy shoots; flowers turn leafy and no fruit forms',
      treatment: [
        'Uproot and destroy affected plants immediately — no cure',
        'Control leafhopper vector: spray Imidacloprid 0.5mL/L',
        'Remove weed hosts around the field',
      ],
      prevention: [
        'Use healthy seedlings raised under insect-proof net',
        'Control leafhoppers early with yellow sticky traps',
        'Keep field and bunds free of weeds',
      ],
      pesticide: 'Imidacloprid 17.8% SL (Confidor) — 0.5mL/L for leafhopper vector control',
    ),

    // ── OKRA ──────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Okra',
      diseaseName: 'Yellow Vein Mosaic Virus',
      severity: 'High',
      symptoms:
          'Bright yellow network of veins on leaves; leaves turn fully yellow; fruits pale yellow, small and hard',
      treatment: [
        'Uproot and destroy infected plants — no chemical cure for the virus',
        'Spray Imidacloprid 0.5mL/L to control whitefly vector',
        'Install yellow sticky traps',
      ],
      prevention: [
        'Grow resistant varieties (Arka Anamika, Parbhani Kranti)',
        'Use virus-free seed; rogue infected plants early',
        'Remove weed hosts (bhendi-family weeds) nearby',
      ],
      pesticide: 'Imidacloprid 17.8% SL — 0.5mL/L; or Thiamethoxam 25% WG — 0.4g/L for whitefly',
    ),
    LocalDisease(
      crop: 'Okra',
      diseaseName: 'Powdery Mildew',
      severity: 'Medium',
      symptoms:
          'White powdery patches on the upper and lower leaf surface; yellowing and premature drying of leaves',
      treatment: [
        'Spray Wettable Sulfur 80% WP at 3g/L water',
        'Apply Hexaconazole 5% EC at 2mL/L as alternative',
        'Remove heavily affected lower leaves',
      ],
      prevention: [
        'Avoid dense planting; ensure sunlight and airflow',
        'Do not over-apply nitrogen',
        'Remove crop debris after harvest',
      ],
      pesticide: 'Wettable Sulfur 80% WP — 3g/L water; or Hexaconazole 5% EC — 2mL/L',
    ),
    LocalDisease(
      crop: 'Okra',
      diseaseName: 'Fruit Borer',
      severity: 'Medium',
      symptoms:
          'Bored holes in tender fruits with excreta at the entry; caterpillars inside; shoots may also wilt',
      treatment: [
        'Pick and destroy bored fruits regularly',
        'Spray Spinosad 45% SC at 0.3mL/L or B.t. formulation',
        'Install pheromone traps for monitoring',
      ],
      prevention: [
        'Spray NSKE 5% as an early deterrent',
        'Avoid continuous okra cropping; rotate fields',
        'Conserve natural enemies — avoid broad-spectrum sprays',
      ],
      pesticide: 'Spinosad 45% SC — 0.3mL/L; or Emamectin Benzoate 5% SG — 0.4g/L water',
    ),

    // ── TURMERIC ──────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Turmeric',
      diseaseName: 'Rhizome Rot',
      severity: 'High',
      symptoms:
          'Lower leaves yellow and droop; base of the shoot turns soft and watery; rhizomes rot with foul smell in waterlogged soil',
      treatment: [
        'Improve drainage immediately; stop excess irrigation',
        'Drench soil with Metalaxyl + Mancozeb at 2.5g/L',
        'Remove and destroy rotting clumps',
      ],
      prevention: [
        'Use healthy disease-free rhizomes for planting',
        'Treat seed rhizomes with Trichoderma before sowing',
        'Raised beds and good drainage; avoid waterlogging',
      ],
      pesticide: 'Metalaxyl 8% + Mancozeb 64% WP — 2.5g/L soil drench; Trichoderma rhizome treatment',
    ),
    LocalDisease(
      crop: 'Turmeric',
      diseaseName: 'Leaf Spot',
      severity: 'Medium',
      symptoms:
          'Brown oval spots with grey centres on leaves; spots merge and dry the leaf; reduces rhizome yield',
      treatment: [
        'Spray Mancozeb 75% WP at 2g/L water at 45 days',
        'Apply Carbendazim 50% WP at 1g/L as alternative',
        'Remove and destroy badly spotted leaves',
      ],
      prevention: [
        'Crop rotation; avoid continuous turmeric',
        'Adequate spacing for air movement',
        'Balanced nutrition; remove crop debris',
      ],
      pesticide: 'Mancozeb 75% WP — 2g/L water; or Carbendazim 50% WP — 1g/L, sprays every 15 days',
    ),
    LocalDisease(
      crop: 'Turmeric',
      diseaseName: 'Shoot Borer',
      severity: 'Medium',
      symptoms:
          'Holes in the pseudostem with excreta; central shoot dries up ("dead heart"); larva found inside the stem',
      treatment: [
        'Cut and destroy bored shoots showing dead heart',
        'Spray Dimethoate 30% EC at 2mL/L monthly during growth',
        'Light traps to monitor adult moths',
      ],
      prevention: [
        'Early planting to escape peak borer period',
        'Field sanitation — remove affected shoots promptly',
        'Avoid water stress which weakens plants',
      ],
      pesticide: 'Dimethoate 30% EC — 2mL/L water; or Quinalphos 25% EC — 2mL/L, monthly',
    ),

    // ── GARLIC ────────────────────────────────────────────────────────────
    LocalDisease(
      crop: 'Garlic',
      diseaseName: 'Purple Blotch',
      severity: 'Medium',
      symptoms:
          'Small white sunken spots on leaves enlarging to purple patches with yellow margins; tips dry back; bulbs undersized',
      treatment: [
        'Spray Mancozeb 75% WP at 2g/L at first sign',
        'Apply Iprodione 50% WP at 2g/L as alternative',
        'Remove severely infected leaves',
      ],
      prevention: [
        'Avoid overhead irrigation; use drip if possible',
        'Crop rotation with non-allium crops',
        'Balanced nutrition — avoid potassium deficiency',
      ],
      pesticide: 'Mancozeb 75% WP — 2g/L water; or Iprodione 50% WP — 2g/L, sprays every 10 days',
    ),
    LocalDisease(
      crop: 'Garlic',
      diseaseName: 'Thrips',
      severity: 'Medium',
      symptoms:
          'Silvery-white streaks and curled, distorted leaves; tiny yellow insects in leaf folds; stunted bulbs',
      treatment: [
        'Spray Imidacloprid 17.8% SL at 0.5mL/L water',
        'Apply Spinosad 45% SC at 0.3mL/L as alternative',
        'Install blue sticky traps (4–5/acre)',
      ],
      prevention: [
        'Remove weed hosts around field edges',
        'Adequate irrigation — stressed crops suffer more',
        'Avoid late planting which favours thrips build-up',
      ],
      pesticide: 'Imidacloprid 17.8% SL — 0.5mL/L; or Spinosad 45% SC — 0.3mL/L water',
    ),
    LocalDisease(
      crop: 'Garlic',
      diseaseName: 'Basal Rot',
      severity: 'High',
      symptoms:
          'Yellowing and dieback of leaves; white fungal growth and pink-brown rot at the base plate; roots decay; plant pulls out easily',
      treatment: [
        'Remove and destroy affected plants immediately',
        'Drench soil with Carbendazim 1g/L around nearby plants',
        'Improve drainage; avoid waterlogging',
      ],
      prevention: [
        'Crop rotation — avoid onion/garlic family for 3 years',
        'Treat seed cloves with Carbendazim 2g/kg before planting',
        'Use well-drained raised beds; avoid heavy soils',
      ],
      pesticide: 'Carbendazim 50% WP — 1g/L soil drench; 2g/kg clove treatment before planting',
    ),
  ];
}
