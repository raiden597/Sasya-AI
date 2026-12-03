import 'package:flutter/material.dart';
import '../data/disease_database.dart';
import '../services/dose_parser.dart';
import '../services/language_provider.dart';
import '../services/translations.dart';

class DosageCalculatorScreen extends StatefulWidget {
  final String lang;
  const DosageCalculatorScreen({super.key, required this.lang});

  @override
  State<DosageCalculatorScreen> createState() => _DosageCalculatorScreenState();
}

class _DosageCalculatorScreenState extends State<DosageCalculatorScreen> {
  String? _crop;
  LocalDisease? _disease;
  final _tankController = TextEditingController(text: '15');

  String _t(String key) => AppTranslations.get(appLang.value, key);

  @override
  void dispose() {
    _tankController.dispose();
    super.dispose();
  }

  List<LocalDisease> get _diseases =>
      _crop == null ? [] : DiseaseDatabase.forCrop(_crop!);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10211A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        title: Text(_t('doseCalc'),
            style: const TextStyle(color: Color(0xFFB7E4C7))),
        iconTheme: const IconThemeData(color: Color(0xFFB7E4C7)),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildIntro(),
              const SizedBox(height: 16),
              _buildDropdown(
                label: _t('selectCrop'),
                value: _crop,
                hint: _t('selectCrop'),
                items: DiseaseDatabase.crops,
                onChanged: (v) => setState(() {
                  _crop = v;
                  _disease = null;
                }),
              ),
              const SizedBox(height: 14),
              _buildDiseaseDropdown(),
              const SizedBox(height: 14),
              _buildTankField(),
              const SizedBox(height: 20),
              _buildResult(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B4332).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.science, color: Color(0xFF74C69D), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _t('doseCalcMsg'),
              style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF16241C).withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF2D6A4F)),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: const Color(0xFF16241C),
            hint: Text(hint, style: const TextStyle(color: Color(0xFF40916C), fontSize: 14)),
            style: const TextStyle(color: Color(0xFFB7E4C7), fontSize: 14),
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF74C69D)),
            items: items
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildDiseaseDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_t('selectDisease'),
            style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF16241C).withValues(alpha: _crop == null ? 0.2 : 0.5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF2D6A4F)),
          ),
          child: DropdownButton<LocalDisease>(
            value: _disease,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: const Color(0xFF16241C),
            hint: Text(
              _crop == null ? _t('selectCropFirst') : _t('selectDisease'),
              style: const TextStyle(color: Color(0xFF40916C), fontSize: 14),
            ),
            style: const TextStyle(color: Color(0xFFB7E4C7), fontSize: 14),
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF74C69D)),
            items: _diseases
                .map((d) => DropdownMenuItem(
                      value: d,
                      child: Text(d.diseaseName, overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: _crop == null
                ? null
                : (v) => setState(() => _disease = v),
          ),
        ),
      ],
    );
  }

  Widget _buildTankField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_t('tankSize'),
            style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12)),
        const SizedBox(height: 6),
        TextField(
          controller: _tankController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Color(0xFFB7E4C7), fontSize: 16),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            suffixText: _t('litres'),
            suffixStyle: const TextStyle(color: Color(0xFF74C69D)),
            filled: true,
            fillColor: const Color(0xFF16241C).withValues(alpha: 0.5),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2D6A4F)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF40916C)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    if (_disease == null) return const SizedBox.shrink();
    final options = parseDoseOptions(_disease!.pesticide);
    final tank = double.tryParse(_tankController.text.trim());

    if (options.isEmpty) {
      return _resultBox(
        color: const Color(0xFFFBBF24),
        child: Text(
          _t('doseNotFound'),
          style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 13, height: 1.4),
        ),
      );
    }
    if (tank == null || tank <= 0) {
      return _resultBox(
        color: const Color(0xFFFBBF24),
        child: Text(
          _t('enterValidTank'),
          style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 13),
        ),
      );
    }

    final multipleOptions = options.length > 1;

    return _resultBox(
      color: const Color(0xFF4ADE80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('youNeed'),
            style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12),
          ),
          if (multipleOptions) ...[
            const SizedBox(height: 8),
            _buildNote(_t('doseUseOne')),
          ],
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0)
              const Divider(height: 24, color: Color(0xFF2D6A4F)),
            if (i == 0) const SizedBox(height: 10),
            if (multipleOptions)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${_t('doseOption')} ${i + 1}',
                  style: const TextStyle(
                    color: Color(0xFFB7E4C7),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            for (final c in options[i]) _buildComponent(c, tank),
            if (options[i].length > 1) _buildNote(_t('doseMixAll')),
          ],
          const SizedBox(height: 10),
          Text(
            '${_t('mixInto')} ${_tankController.text.trim()} ${_t('litres')} ${_t('ofWater')}',
            style: const TextStyle(color: Color(0xFFBBF7D0), fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _disease!.pesticide,
              style: const TextStyle(
                  color: Color(0xFF52B788), fontSize: 11, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          _buildLabelReminder(),
        ],
      ),
    );
  }

  /// One product line: total amount for the tank, product name, and rate.
  Widget _buildComponent(DoseComponent c, double tank) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${formatDoseAmount(c.perLitre * tank)} ${c.unit}',
            style: const TextStyle(
              color: Color(0xFF4ADE80),
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (c.product.isNotEmpty)
            Text(
              c.product,
              style: const TextStyle(
                color: Color(0xFFB7E4C7),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          Text(
            '${_t('rate')}: ${formatDoseAmount(c.perLitre)} ${c.unit}/${_t('litreShort')}',
            style: const TextStyle(color: Color(0xFF74C69D), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildNote(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFFFBBF24), size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  color: Color(0xFFFDE68A), fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelReminder() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.warning_amber_rounded,
            color: Color(0xFFFBBF24), size: 14),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _t('labelCheck'),
            style: const TextStyle(
                color: Color(0xFFFDE68A), fontSize: 11, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _resultBox({required Color color, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: child,
    );
  }
}
