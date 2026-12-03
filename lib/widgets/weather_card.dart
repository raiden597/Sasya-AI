import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/translations.dart';
import '../services/weather_service.dart';

class WeatherCard extends StatefulWidget {
  final String lang;
  const WeatherCard({super.key, required this.lang});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  WeatherForecast? _data;
  bool _loading = true;
  bool _permDenied = false;
  bool _permDeniedForever = false;

  String _t(String key) => AppTranslations.get(widget.lang, key);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool requestPermission = false}) async {
    setState(() {
      _loading = true;
      _permDenied = false;
      _permDeniedForever = false;
    });
    WeatherForecast? data;
    var denied = false;
    var deniedForever = false;
    try {
      data = await WeatherService.fetch(requestPermission: requestPermission);
    } on LocationDeniedException catch (e) {
      denied = true;
      deniedForever = e.forever;
    }
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
      _permDenied = denied;
      _permDeniedForever = deniedForever;
    });
  }

  /// When the OS will no longer show the permission prompt, Retry can't help —
  /// send the user to the app's settings page instead. Re-checks first in case
  /// they already granted it there and came back.
  ///
  /// When permission simply hasn't been granted yet, this is the user's
  /// explicit "Use my location" tap — the only place the OS prompt is shown.
  Future<void> _onRetry() async {
    if (_permDeniedForever) {
      final p = await Geolocator.checkPermission();
      if (p == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        return;
      }
    }
    await _load(requestPermission: _permDenied);
  }

  /// Permission not granted, but the OS can still ask — invite the user in.
  bool get _canAsk => _permDenied && !_permDeniedForever;

  Color _advisoryColor(String key) {
    switch (key) {
      case 'advRain': return const Color(0xFFF97316);
      case 'advHumid': return const Color(0xFFFBBF24);
      case 'advHeat': return const Color(0xFFF87171);
      default: return const Color(0xFF4ADE80);
    }
  }

  String _dayLabel(DateTime date, int index) {
    if (index == 0) return _t('today');
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Container(
        margin: EdgeInsets.zero,
        constraints: const BoxConstraints(minHeight: 120),
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: const Color(0xFF16241C).withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2D6A4F), width: 2),
        ),
        child: const Center(
          child: SizedBox(
            width: 140,
            child: LinearProgressIndicator(
              color: Color(0xFF40916C),
              backgroundColor: Color(0xFF1B4332),
            ),
          ),
        ),
      );
    }

    if (_permDenied || _data == null) {
      return Container(
        margin: EdgeInsets.zero,
        constraints: const BoxConstraints(minHeight: 120),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF16241C).withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2D6A4F).withValues(alpha: 0.5), width: 2),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                  _canAsk
                      ? Icons.location_on_outlined
                      : Icons.cloud_off_rounded,
                  size: 30,
                  color: const Color(0xFF52B788)),
              const SizedBox(height: 8),
              Text(
                _canAsk
                    ? _t('weatherPrompt')
                    : _permDenied
                        ? _t('locationDenied')
                        : _t('weatherError'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF74C69D), fontSize: 13),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _onRetry,
                child: Text(
                  _canAsk
                      ? _t('weatherEnable')
                      : _permDeniedForever
                          ? _t('openSettings')
                          : _t('retry'),
                  style: const TextStyle(
                    color: Color(0xFF74C69D),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final f = _data!;
    final advColor = _advisoryColor(f.advisoryKey);

    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16241C).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D6A4F), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + refresh
          Row(
            children: [
              Expanded(
                child: Text(
                  _t('weatherForecast'),
                  style: const TextStyle(
                    color: Color(0xFFB7E4C7),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _load,
                child: const Icon(Icons.refresh,
                    color: Color(0xFF52B788), size: 17),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Advisory banner — the "how to prepare" line
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: advColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: advColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              _t(f.advisoryKey),
              style: TextStyle(
                color: advColor,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Daily strip
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: f.days.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _buildDayTile(f.days[i], i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayTile(DayForecast d, int index) {
    return Container(
      width: 64,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
      decoration: BoxDecoration(
        color: index == 0
            ? const Color(0xFF2D6A4F).withValues(alpha: 0.4)
            : const Color(0xFF14241A).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: index == 0
              ? const Color(0xFF52B788)
              : const Color(0xFF2D6A4F).withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _dayLabel(d.date, index),
              style: const TextStyle(color: Color(0xFF74C69D), fontSize: 10),
            ),
          ),
          Text(d.emoji, style: const TextStyle(fontSize: 22)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${d.tempMax.round()}°/${d.tempMin.round()}°',
              style: const TextStyle(
                color: Color(0xFFB7E4C7),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '💧${d.precipProb}%',
              style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}
