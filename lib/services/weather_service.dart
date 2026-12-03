import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// A single day in the forecast.
class DayForecast {
  final DateTime date;
  final int weatherCode;
  final double tempMax;
  final double tempMin;
  final int precipProb; // % chance of rain
  final double precipSum; // mm
  final int humidityMean; // %

  const DayForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
    required this.precipProb,
    required this.precipSum,
    required this.humidityMean,
  });

  String get emoji {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 3) return '⛅';
    if (weatherCode <= 48) return '🌫️';
    if (weatherCode <= 67) return '🌧️';
    if (weatherCode <= 82) return '🌦️';
    return '⛈️';
  }
}

/// A multi-day forecast plus a single farm-advisory key derived from the
/// next few days' conditions.
class WeatherForecast {
  final List<DayForecast> days;
  final String advisoryKey;

  const WeatherForecast({required this.days, required this.advisoryKey});

  /// Looks at the next 3 days to decide what the farmer should prepare for.
  static String classifyAdvisory(List<DayForecast> days) {
    if (days.isEmpty) return 'advGood';
    final window = days.take(3).toList();
    final maxRainProb =
        window.map((d) => d.precipProb).fold(0, (a, b) => a > b ? a : b);
    final totalRain =
        window.fold(0.0, (a, d) => a + d.precipSum);
    final avgHum =
        window.map((d) => d.humidityMean).reduce((a, b) => a + b) /
            window.length;
    final maxTemp =
        window.map((d) => d.tempMax).fold(0.0, (a, b) => a > b ? a : b);

    if (maxRainProb >= 60 || totalRain >= 10) return 'advRain';
    if (avgHum > 80) return 'advHumid';
    if (maxTemp > 38) return 'advHeat';
    return 'advGood';
  }
}

/// Thrown by [WeatherService.fetch] when the user has not granted location.
/// [forever] means the OS will no longer show the prompt — only the app's
/// system settings page can grant it.
class LocationDeniedException implements Exception {
  final bool forever;
  const LocationDeniedException({required this.forever});
}

class WeatherService {
  // 30-minute result cache — survives language-change rebuilds
  static WeatherForecast? _cached;
  static DateTime? _cacheTime;

  /// Returns the forecast, or null if it couldn't be fetched (offline, GPS
  /// off, timeout, bad response). Throws [LocationDeniedException] when
  /// location permission is missing, so the UI can say so accurately.
  ///
  /// Shows the OS permission prompt only when [requestPermission] is true —
  /// i.e. after the user tapped "Use my location" — never on screen load.
  static Future<WeatherForecast?> fetch({bool requestPermission = false}) async {
    final now = DateTime.now();
    if (_cached != null &&
        _cacheTime != null &&
        now.difference(_cacheTime!) < const Duration(minutes: 30)) {
      return _cached;
    }

    LocationPermission permission;
    try {
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }
    } catch (_) {
      return null;
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw LocationDeniedException(
        forever: permission == LocationPermission.deniedForever,
      );
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(const Duration(seconds: 8));

      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${pos.latitude}'
        '&longitude=${pos.longitude}'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min,'
        'precipitation_probability_max,precipitation_sum,relative_humidity_2m_mean'
        '&timezone=auto'
        '&forecast_days=7',
      );

      final res = await http.get(url).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final daily = json['daily'] as Map<String, dynamic>;

      final times = (daily['time'] as List?)?.cast<String>();
      if (times == null || times.isEmpty) return null;
      final codes = (daily['weather_code'] as List?) ?? [];
      final tMax = (daily['temperature_2m_max'] as List?) ?? [];
      final tMin = (daily['temperature_2m_min'] as List?) ?? [];
      final pProb = (daily['precipitation_probability_max'] as List?) ?? [];
      final pSum = (daily['precipitation_sum'] as List?) ?? [];
      final hum = (daily['relative_humidity_2m_mean'] as List?) ?? [];

      T? safeAt<T>(List list, int i) => i < list.length ? list[i] as T? : null;

      final days = <DayForecast>[];
      for (var i = 0; i < times.length; i++) {
        days.add(DayForecast(
          date: DateTime.parse(times[i]),
          weatherCode: (safeAt<num>(codes, i))?.toInt() ?? 0,
          tempMax: (safeAt<num>(tMax, i))?.toDouble() ?? 0,
          tempMin: (safeAt<num>(tMin, i))?.toDouble() ?? 0,
          precipProb: (safeAt<num>(pProb, i))?.toInt() ?? 0,
          precipSum: (safeAt<num>(pSum, i))?.toDouble() ?? 0,
          humidityMean: (safeAt<num>(hum, i))?.toInt() ?? 0,
        ));
      }

      if (days.isEmpty) return null;

      _cached = WeatherForecast(
        days: days,
        advisoryKey: WeatherForecast.classifyAdvisory(days),
      );
      _cacheTime = now;
      return _cached;
    } catch (_) {
      return null;
    }
  }
}
