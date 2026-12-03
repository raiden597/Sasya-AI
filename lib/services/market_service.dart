import 'dart:convert';
import 'package:http/http.dart' as http;

class MandiRecord {
  final String market;
  final String commodity;
  final String minPrice;
  final String maxPrice;
  final String modalPrice;
  final String arrivalDate;

  const MandiRecord({
    required this.market,
    required this.commodity,
    required this.minPrice,
    required this.maxPrice,
    required this.modalPrice,
    required this.arrivalDate,
  });

  factory MandiRecord.fromJson(Map<String, dynamic> j) => MandiRecord(
        market: j['market']?.toString() ?? '',
        commodity: j['commodity']?.toString() ?? '',
        minPrice: j['min_price']?.toString() ?? '',
        maxPrice: j['max_price']?.toString() ?? '',
        modalPrice: j['modal_price']?.toString() ?? '',
        arrivalDate: j['arrival_date']?.toString() ?? '',
      );
}

class MarketService {
  static const _apiKey =
      '579b464db66ec23bdd000001cdd3946e44ce4aad7209ff7b23ac571b';
  static const _baseUrl =
      'https://api.data.gov.in/resource/9ef84268-d588-465a-a308-a864a43d0070';

  // Maps DiseaseDatabase crop names to Agmarknet commodity names
  static const Map<String, String> cropToAgmarknet = {
    'Rice': 'Rice',
    'Wheat': 'Wheat',
    'Tomato': 'Tomato',
    'Cotton': 'Cotton',
    'Sugarcane': 'Sugarcane',
    'Maize': 'Maize',
    'Potato': 'Potato',
    'Onion': 'Onion',
    'Chilli': 'Chilli',
    'Groundnut': 'Groundnut',
    'Soybean': 'Soyabean',
    'Mustard': 'Mustard',
    'Banana': 'Banana',
    'Mango': 'Mango',
  };

  static const List<String> crops = [
    'Rice', 'Wheat', 'Tomato', 'Cotton', 'Sugarcane', 'Maize',
    'Potato', 'Onion', 'Chilli', 'Groundnut', 'Soybean',
    'Mustard', 'Banana', 'Mango',
  ];

  static const List<String> states = [
    'Andhra Pradesh', 'Bihar', 'Gujarat', 'Haryana',
    'Himachal Pradesh', 'Jharkhand', 'Karnataka', 'Kerala',
    'Madhya Pradesh', 'Maharashtra', 'Odisha', 'Punjab',
    'Rajasthan', 'Tamil Nadu', 'Telangana', 'Uttar Pradesh',
    'Uttarakhand', 'West Bengal',
  ];

  static Future<List<MandiRecord>> fetchPrices({
    required String crop,
    required String state,
  }) async {
    final commodity = cropToAgmarknet[crop] ?? crop;
    final params = <String, String>{
      'api-key': _apiKey,
      'format': 'json',
      'limit': '50',
      'filters[commodity]': commodity,
      'filters[state]': state,
    };

    final uri = Uri.parse(_baseUrl).replace(queryParameters: params);
    final res = await http.get(uri).timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }

    final decoded = jsonDecode(res.body);
    if (decoded is! Map<String, dynamic>) return [];
    final records = decoded['records'] as List? ?? [];
    return records
        .whereType<Map<String, dynamic>>()
        .map((r) => MandiRecord.fromJson(r))
        .where((r) => r.market.isNotEmpty &&
            ((r.modalPrice.isNotEmpty && r.modalPrice != '0') ||
             (r.minPrice.isNotEmpty && r.minPrice != '0')))
        .toList();
  }
}
