import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../services/key_service.dart';
import '../services/language_provider.dart';
import '../services/model_provider.dart';
import '../services/translations.dart';
import 'home_screen.dart';

class ApiKeyScreen extends StatefulWidget {
  final bool isEditing;
  const ApiKeyScreen({super.key, this.isEditing = false});

  @override
  State<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends State<ApiKeyScreen> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;
  String? _successInfo;

  String _t(String key) => AppTranslations.get(appLang.value, key);

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && KeyService.currentKey != null) {
      _controller.text = KeyService.currentKey!;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _verifyAndSave() async {
    final key = _controller.text.trim();
    if (key.isEmpty) {
      setState(() => _error = _t('keyErrEmpty'));
      return;
    }
    if (!key.startsWith('sk-or-')) {
      setState(() => _error = _t('keyErrFormat'));
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _successInfo = null;
    });

    try {
      final res = await http.get(
        Uri.parse('https://openrouter.ai/api/v1/auth/key'),
        headers: {'Authorization': 'Bearer $key'},
      ).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body)['data'];
        final label = data?['label'] as String? ?? 'API key';
        final remaining = data?['limit_remaining'];
        final info = remaining != null
            // limit_remaining is in OpenRouter credits, which are US dollars.
            ? '$label · \$${(remaining as num).toStringAsFixed(2)} remaining'
            : label;
        await KeyService.saveKey(key);
        if (mounted) {
          setState(() {
            _successInfo = '${_t('keyVerified')}: $info';
            _loading = false;
          });
          await Future.delayed(const Duration(milliseconds: 800));
          if (mounted) {
            if (widget.isEditing) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            }
          }
        }
      } else if (res.statusCode == 401) {
        if (mounted) {
          setState(() {
            _error = _t('keyErrInvalid');
            _loading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = '${_t('keyErrFailed')} (${res.statusCode})';
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = _t('keyErrNetwork');
          _loading = false;
        });
      }
    }
  }

  Future<void> _useDemo() async {
    // Switching to demo deletes the saved key — confirm before doing that.
    if (KeyService.hasKey) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF16241C),
          title: Text(_t('keyRemoveTitle'),
              style: const TextStyle(color: Color(0xFFB7E4C7))),
          content: Text(_t('keyRemoveMsg'),
              style: const TextStyle(color: Color(0xFF74C69D))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(_t('cancel'),
                  style: const TextStyle(color: Color(0xFF74C69D))),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(_t('remove'),
                  style: const TextStyle(color: Color(0xFFF87171))),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    await KeyService.clearKey();
    if (!mounted) return;
    if (widget.isEditing) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild the whole screen when language changes so onboarding is instantly
    // translated as the user picks their language.
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (context, _, __) => Scaffold(
        backgroundColor: const Color(0xFF10211A),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    const Icon(Icons.eco, color: Color(0xFF52B788), size: 56),
                    const SizedBox(height: 16),
                    const Text(
                      'Sasya AI',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB7E4C7),
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLanguagePicker(),
                    const SizedBox(height: 16),
                    Text(
                      _t('keyEnterPrompt'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0xFF74C69D), fontSize: 13, height: 1.5),
                    ),
                    const SizedBox(height: 32),
                    _buildSteps(),
                    const SizedBox(height: 28),
                    _buildKeyField(),
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      _buildBanner(_error!, const Color(0xFFF87171),
                          const Color(0xFFFCA5A5)),
                    ],
                    if (_successInfo != null) ...[
                      const SizedBox(height: 10),
                      _buildBanner(_successInfo!, const Color(0xFF4ADE80),
                          const Color(0xFFBBF7D0)),
                    ],
                    const SizedBox(height: 16),
                    _buildVerifyButton(),
                    const SizedBox(height: 20),
                    _buildModelSelector(),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: _loading ? null : _useDemo,
                      child: Text(
                        _t('keySkipBtn'),
                        style: const TextStyle(
                            color: Color(0xFF40916C), fontSize: 13),
                      ),
                    ),
                    Text(
                      _t('keyDemoNote'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0xFF2D6A4F), fontSize: 11, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModelSelector() {
    return ValueListenableBuilder<AiModel>(
      valueListenable: aiModel,
      builder: (context, current, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('modelTitle'),
            style: const TextStyle(
              color: Color(0xFFB7E4C7),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _modelOption(
                    model: AiModel.accurate,
                    title: _t('modelAccurate'),
                    desc: _t('modelAccurateDesc'),
                    selected: current == AiModel.accurate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _modelOption(
                    model: AiModel.economy,
                    title: _t('modelEconomy'),
                    desc: _t('modelEconomyDesc'),
                    selected: current == AiModel.economy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _modelOption({
    required AiModel model,
    required String title,
    required String desc,
    required bool selected,
  }) {
    return GestureDetector(
      onTap: () => setAiModel(model),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF40916C).withValues(alpha: 0.25)
              : const Color(0xFF16241C).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF52B788) : const Color(0xFF2D6A4F),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? const Color(0xFF52B788)
                      : const Color(0xFF40916C),
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFFB7E4C7),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              style: const TextStyle(
                color: Color(0xFF74C69D),
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguagePicker() {
    const langs = AppTranslations.supportedLanguages;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: langs.map((code) {
        final selected = appLang.value == code;
        return GestureDetector(
          onTap: () => setLanguage(code),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
                color: selected ? Colors.white : const Color(0xFF74C69D),
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSteps() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16241C).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2D6A4F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_t('keyStepsTitle'),
              style: const TextStyle(
                  color: Color(0xFFB7E4C7),
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const SizedBox(height: 10),
          _step('1', _t('keyStep1')),
          _step('2', _t('keyStep2')),
          _step('3', _t('keyStep3')),
          _step('4', _t('keyStep4')),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFBBF24).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: const Color(0xFFFBBF24).withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline,
                    color: Color(0xFFFBBF24), size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _t('keyWarning'),
                    style: const TextStyle(
                        color: Color(0xFFFDE68A), fontSize: 11, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.open_in_browser,
                  size: 16, color: Color(0xFF74C69D)),
              label: Text(
                _t('keyGotoBtn'),
                style: const TextStyle(color: Color(0xFF74C69D), fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF2D6A4F)),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => launchUrl(
                Uri.parse('https://openrouter.ai/keys'),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(String n, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.only(top: 1, right: 10),
            decoration: const BoxDecoration(
              color: Color(0xFF2D6A4F),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(n,
                  style:
                      const TextStyle(color: Color(0xFFB7E4C7), fontSize: 11)),
            ),
          ),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Color(0xFF74C69D), fontSize: 12, height: 1.4)),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyField() {
    return TextField(
      controller: _controller,
      obscureText: _obscure,
      style: const TextStyle(
          color: Color(0xFFB7E4C7), fontSize: 13, fontFamily: 'monospace'),
      decoration: InputDecoration(
        hintText: 'sk-or-v1-...',
        hintStyle: const TextStyle(color: Color(0xFF2D6A4F)),
        filled: true,
        fillColor: const Color(0xFF16241C).withValues(alpha: 0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2D6A4F)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2D6A4F)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF40916C), width: 2),
        ),
        suffixIcon: IconButton(
          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
              color: const Color(0xFF40916C), size: 20),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
    );
  }

  Widget _buildVerifyButton() {
    return ElevatedButton(
      onPressed: _loading ? null : _verifyAndSave,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF40916C),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: _loading
          ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(Color(0xFFB7E4C7)),
              ),
            )
          : Text(_t('keyVerifyBtn'),
              style: const TextStyle(
                  color: Color(0xFFD8F3DC),
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildBanner(String msg, Color border, Color text) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: border.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border.withValues(alpha: 0.6)),
      ),
      child:
          Text(msg, style: TextStyle(color: text, fontSize: 12, height: 1.4)),
    );
  }
}
