import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/crop_result.dart';
import '../services/ai_service.dart';
import '../services/language_provider.dart';
import '../services/model_provider.dart';
import '../services/translations.dart';
import '../widgets/weather_card.dart';
import 'api_key_screen.dart';
import 'calendar_screen.dart';
import 'dosage_calculator_screen.dart';
import 'history_screen.dart';
import 'market_screen.dart';
import 'offline_screen.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Uint8List? _imageBytes;
  bool _loading = false;
  bool _imageBlurry = false;
  bool _networkError = false;
  String? _error;
  final _aiService = AIService();

  String get _lang => appLang.value;
  String _t(String key) => AppTranslations.get(_lang, key);

  void _showLanguagePicker() {
    const langs = AppTranslations.supportedLanguages;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16241C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Language / भाषा चुनें',
                style: TextStyle(
                  color: Color(0xFFB7E4C7),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: langs.map((code) {
                  final selected = _lang == code;
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      setLanguage(
                          code); // updates notifier → rebuilds whole app
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF40916C)
                            : const Color(0xFF2D6A4F).withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF74C69D)
                              : const Color(0xFF2D6A4F),
                        ),
                      ),
                      child: Text(
                        AppTranslations.get(code, 'langName'),
                        style: TextStyle(
                          color:
                              selected ? Colors.white : const Color(0xFF74C69D),
                          fontSize: 14,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showModelPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16241C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _t('modelTitle'),
                  style: const TextStyle(
                    color: Color(0xFFB7E4C7),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _modelSheetOption(
                  model: AiModel.accurate,
                  title: _t('modelAccurate'),
                  desc: _t('modelAccurateDesc'),
                  onTap: () {
                    setAiModel(AiModel.accurate);
                    setSheet(() {});
                  },
                ),
                const SizedBox(height: 10),
                _modelSheetOption(
                  model: AiModel.economy,
                  title: _t('modelEconomy'),
                  desc: _t('modelEconomyDesc'),
                  onTap: () {
                    setAiModel(AiModel.economy);
                    setSheet(() {});
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _modelSheetOption({
    required AiModel model,
    required String title,
    required String desc,
    required VoidCallback onTap,
  }) {
    final selected = aiModel.value == model;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF40916C).withValues(alpha: 0.25)
              : const Color(0xFF1D3525).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF52B788) : const Color(0xFF2D6A4F),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: selected ? const Color(0xFF52B788) : const Color(0xFF40916C),
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFFB7E4C7),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      color: Color(0xFF74C69D),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 90,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        final blurry = await compute(AIService.isImageTooBlurry, bytes);
        if (!mounted) return;
        setState(() {
          _imageBytes = bytes;
          _imageBlurry = blurry;
          _networkError = false;
          _error = null;
        });
      }
    } catch (e) {
      debugPrint('Image pick failed (${source.name}): $e');
      if (mounted) setState(() => _error = _t('errImageAccess'));
    }
  }

  /// User-facing message for a failed analysis. Raw server bodies and
  /// exception text go to the debug log only.
  String _analysisErrorMessage(Object e) {
    if (e is AiHttpException) {
      if (e.statusCode == 401) return _t('errInvalidKey');
      if (e.statusCode == 402) return _t('errNoCredits');
      return '${_t('errAnalysis')} (HTTP ${e.statusCode})';
    }
    return _t('errAnalysis');
  }

  Future<void> _analyzeCrop() async {
    if (_imageBytes == null) return;
    // Capture lang now — user might switch language while AI is processing
    final lang = _lang;
    setState(() {
      _loading = true;
      _networkError = false;
      _error = null;
    });

    try {
      CropAnalysisResult result;
      AiModel? fallbackTier;
      bool isDemo = false;

      // Use demo data if API key not configured
      if (AIService.isApiKeyMissing()) {
        await Future.delayed(const Duration(seconds: 1));
        result = _aiService.getDemoResult(lang);
        isDemo = true;
      } else {
        final scan = await _aiService.analyzeCropBytes(_imageBytes!, lang);
        result = scan.result;
        fallbackTier = scan.fallbackTier;
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              result: result,
              imageBytes: _imageBytes!,
              lang: lang,
              isDemo: isDemo,
              fallbackTier: fallbackTier,
            ),
          ),
        );
      }
    } catch (e) {
      final msg = e.toString();
      if (e is AiRateLimitException) {
        // Never substitute the demo diagnosis here: it would appear next to
        // the farmer's real photo and could be mistaken for a real result.
        if (mounted) setState(() => _error = _t('rateLimitMsg'));
      } else if (e is TimeoutException ||
          msg.contains('SocketException') ||
          msg.contains('ClientException') ||
          msg.contains('Network is unreachable') ||
          msg.contains('Connection refused')) {
        if (mounted) setState(() => _networkError = true);
      } else {
        debugPrint('Analysis failed: $e');
        if (mounted) setState(() => _error = _analysisErrorMessage(e));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _clearImage() {
    setState(() {
      _imageBytes = null;
      _imageBlurry = false;
      _networkError = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild in place when the language changes (from the picker) so we
    // re-translate without remounting the app / losing the navigation stack.
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (context, _, __) => Scaffold(
        backgroundColor: const Color(0xFF10211A),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                      child: Column(
                        children: [
                          _buildUploadZone(),
                          const SizedBox(height: 14),
                          if (_imageBlurry) _buildBlurWarning(),
                          if (_networkError) _buildNetworkError(),
                          if (_error != null) _buildErrorBanner(),
                          _buildAnalyzeButton(),
                          const SizedBox(height: 14),
                          WeatherCard(lang: _lang),
                          const SizedBox(height: 28),
                          _buildFooter(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        border: const Border(
          bottom: BorderSide(color: Color(0xFF40916C), width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.eco, color: Color(0xFFB7E4C7), size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _t('title'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB7E4C7),
                letterSpacing: 0.5,
              ),
            ),
          ),
          _headerIconButton(
            icon: Icons.history,
            tooltip: _t('historyTitle'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HistoryScreen(lang: _lang),
              ),
            ),
          ),
          const SizedBox(width: 4),
          ValueListenableBuilder<AiModel>(
            valueListenable: aiModel,
            builder: (_, model, __) => _headerIconButton(
              icon: model == AiModel.accurate ? Icons.auto_awesome : Icons.bolt,
              tooltip: _t('modelTitle'),
              onPressed: _showModelPicker,
            ),
          ),
          const SizedBox(width: 4),
          _headerIconButton(
            icon: Icons.key,
            tooltip: _t('apiKeySettings'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ApiKeyScreen(isEditing: true),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _headerIconButton(
            icon: Icons.language,
            tooltip: AppTranslations.get(_lang, 'langName'),
            onPressed: _showLanguagePicker,
          ),
        ],
      ),
    );
  }

  /// Compact header action button — tighter than the default IconButton so
  /// several fit without crowding the header.
  Widget _headerIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(icon, color: const Color(0xFFB7E4C7), size: 22),
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(),
      splashRadius: 22,
    );
  }

  Widget _buildUploadZone() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFF16241C).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2D6A4F), width: 2),
      ),
      child: _imageBytes != null
          ? Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    _imageBytes!,
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: _clearImage,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                const Icon(Icons.add_a_photo_outlined,
                    size: 48, color: Color(0xFF52B788)),
                const SizedBox(height: 12),
                Text(
                  _t('upload'),
                  style: const TextStyle(
                    color: Color(0xFF74C69D),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Camera button - hidden on Web (not supported well)
                    if (!kIsWeb) ...[
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.camera_alt, size: 18),
                          label: Text(_t('camera')),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D6A4F),
                            foregroundColor: const Color(0xFFD8F3DC),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => _pickImage(ImageSource.camera),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.photo_library, size: 18),
                        label: Text(_t('gallery')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D6A4F),
                          foregroundColor: const Color(0xFFD8F3DC),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => _pickImage(ImageSource.gallery),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _t('supported'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF40916C),
                    height: 1.5,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildBlurWarning() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFBBF24).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFBBF24)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFFFBBF24), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _t('blurWarning'),
              style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF87171).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF87171)),
      ),
      child: Text(
        _error!,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 13),
      ),
    );
  }

  Widget _buildNetworkError() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF78350F).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFBBF24)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: Color(0xFFFBBF24), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _t('noConnection'),
                  style:
                      const TextStyle(color: Color(0xFFFDE68A), fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.menu_book, size: 16),
              label: Text(_t('browseOffline')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF92400E),
                foregroundColor: const Color(0xFFFDE68A),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OfflineScreen(
                    imageBytes: _imageBytes!,
                    lang: _lang,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    final enabled = _imageBytes != null && !_loading;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? _analyzeCrop : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled
              ? const Color(0xFF40916C)
              : const Color(0xFF52B788).withValues(alpha: 0.2),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: enabled ? 8 : 0,
          shadowColor: const Color(0xFF40916C).withValues(alpha: 0.3),
        ),
        child: _loading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Color(0xFF52B788)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _t('analyzing'),
                    style: const TextStyle(
                      color: Color(0xFF52B788),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.center_focus_strong,
                    size: 20,
                    color: enabled
                        ? const Color(0xFFD8F3DC)
                        : const Color(0xFF52B788),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _t('analyze'),
                    style: TextStyle(
                      color: enabled
                          ? const Color(0xFFD8F3DC)
                          : const Color(0xFF52B788),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFF1B4332))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: _buildFooterButton(
                icon: Icons.calendar_month,
                label: _t('cropCalendar'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CalendarScreen(lang: _lang),
                    )),
              )),
              const SizedBox(width: 10),
              Expanded(
                  child: _buildFooterButton(
                icon: Icons.storefront,
                label: _t('marketPrices'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MarketScreen(lang: _lang),
                    )),
              )),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: _buildFooterButton(
                icon: Icons.menu_book,
                label: _t('diseaseGuide'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OfflineScreen(lang: _lang),
                    )),
              )),
              const SizedBox(width: 10),
              Expanded(
                  child: _buildFooterButton(
                icon: Icons.calculate,
                label: _t('doseCalc'),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DosageCalculatorScreen(lang: _lang),
                    )),
              )),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _t('footer'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF2D6A4F)),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 15, color: const Color(0xFF74C69D)),
      label: Text(
        label,
        style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12),
        overflow: TextOverflow.ellipsis,
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFF2D6A4F)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
