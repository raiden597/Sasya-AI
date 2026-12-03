import 'package:flutter/material.dart';
import '../services/language_provider.dart';
import '../services/market_service.dart';
import '../services/translations.dart';

class MarketScreen extends StatefulWidget {
  final String lang;
  const MarketScreen({super.key, required this.lang});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String _selectedCrop = 'Tomato';
  String _selectedState = 'Maharashtra';
  List<MandiRecord> _records = [];
  bool _loading = false;
  String? _error;
  bool _fetched = false;

  String _t(String key) => AppTranslations.get(appLang.value, key);

  Future<void> _fetchPrices() async {
    setState(() { _loading = true; _error = null; });
    try {
      final records = await MarketService.fetchPrices(
        crop: _selectedCrop,
        state: _selectedState,
      );
      if (mounted) setState(() { _records = records; _loading = false; _fetched = true; });
    } catch (e) {
      if (mounted) setState(() { _error = _t('marketError'); _loading = false; _fetched = true; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10211A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        title: Text(
          _t('marketPrices'),
          style: const TextStyle(color: Color(0xFFB7E4C7)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFB7E4C7)),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildFilters(),
            if (_loading) const LinearProgressIndicator(
              color: Color(0xFF40916C),
              backgroundColor: Color(0xFF1B4332),
            ),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF0F2318),
        border: Border(bottom: BorderSide(color: Color(0xFF1B4332))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildDropdown(
                label: _t('selectCrop'),
                value: _selectedCrop,
                items: MarketService.crops,
                onChanged: (v) => setState(() => _selectedCrop = v!),
              )),
              const SizedBox(width: 10),
              Expanded(child: _buildDropdown(
                label: _t('selectStateLabel'),
                value: _selectedState,
                items: MarketService.states,
                onChanged: (v) => setState(() => _selectedState = v!),
              )),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _fetchPrices,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF40916C),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                _t('fetchPrices'),
                style: const TextStyle(
                  color: Color(0xFFD8F3DC),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF74C69D), fontSize: 11)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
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
            style: const TextStyle(color: Color(0xFFB7E4C7), fontSize: 13),
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF74C69D)),
            items: items.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    if (!_fetched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront_outlined,
                size: 48, color: Color(0xFF2D6A4F)),
            const SizedBox(height: 12),
            Text(
              _t('fetchPrices'),
              style: const TextStyle(color: Color(0xFF40916C), fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF87171).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF87171).withValues(alpha: 0.4)),
            ),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 13),
            ),
          ),
        ),
      );
    }

    if (_records.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _t('noPriceData'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF40916C), fontSize: 13, height: 1.5),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: _records.length,
      itemBuilder: (_, i) => _buildPriceCard(_records[i]),
    );
  }

  Widget _buildPriceCard(MandiRecord r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF16241C).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D6A4F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.market,
                  style: const TextStyle(
                    color: Color(0xFFB7E4C7),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${_t('arrivalDate')}: ${r.arrivalDate}',
                style: const TextStyle(color: Color(0xFF40916C), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _priceChip(_t('minPrice'), r.minPrice, const Color(0xFF4ADE80)),
              const SizedBox(width: 8),
              _priceChip(_t('maxPrice'), r.maxPrice, const Color(0xFFF87171)),
              const SizedBox(width: 8),
              _priceChip(_t('modalPrice'), r.modalPrice, const Color(0xFFFBBF24)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceChip(String label, String price, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: color, fontSize: 10)),
            const SizedBox(height: 2),
            Text(
              price.isEmpty || price == '0' ? '—' : '₹$price',
              style: TextStyle(
                color: price.isEmpty || price == '0'
                    ? color.withValues(alpha: 0.4)
                    : color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _t('perQuintal'),
              style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}
