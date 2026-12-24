import 'package:flutter/material.dart';
import 'package:muslim_hub/core/design_system/hub_design_system.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/zakat/data/zakat_currencies_catalog.dart';

/// Opens a searchable 120+ worldwide currency picker sheet built on
/// [HubBottomSheet] & [HubSheetOptionTile].
Future<void> showZakatCurrencySheet(
  BuildContext context, {
  required ZakatCurrency selectedCurrency,
  required ValueChanged<ZakatCurrency> onSelected,
}) {
  final isUrdu = isUrduLocale(context);
  return HubBottomSheet.show<void>(
    context: context,
    title: isUrdu ? 'کرنسی منتخب کریں' : 'Select Currency',
    child: _ZakatCurrencySheetBody(
      selectedCurrency: selectedCurrency,
      onSelected: onSelected,
    ),
  );
}

class _ZakatCurrencySheetBody extends StatefulWidget {
  const _ZakatCurrencySheetBody({
    required this.selectedCurrency,
    required this.onSelected,
  });

  final ZakatCurrency selectedCurrency;
  final ValueChanged<ZakatCurrency> onSelected;

  @override
  State<_ZakatCurrencySheetBody> createState() =>
      _ZakatCurrencySheetBodyState();
}

class _ZakatCurrencySheetBodyState extends State<_ZakatCurrencySheetBody> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUrdu = isUrduLocale(context);
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    final results = ZakatCurrenciesCatalog.search(_query);
    final showPopular = _query.trim().isEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HubSpacing.lg,
        HubSpacing.sm,
        HubSpacing.lg,
        HubSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Clean Warm Paper Search Field
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF221F1A)
                  : const Color(0xFFF3EDE2),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: HubColors.borderSubtle(isDark)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(
                fontFamily: localizedFontFamily(context),
                fontSize: 14,
                color: HubColors.textPrimary(isDark),
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                icon: Icon(Icons.search_rounded, size: 19, color: gold),
                hintText: isUrdu
                    ? 'کرنسی تلاش کریں (PKR, USD, SAR)'
                    : 'Search 120+ currencies (PKR, USD, SAR)',
                hintStyle: TextStyle(
                  fontFamily: localizedFontFamily(context),
                  fontSize: 13,
                  color: HubColors.textMuted(isDark),
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: HubColors.textMuted(isDark),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          if (showPopular) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ZakatCurrenciesCatalog.popular.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final c = ZakatCurrenciesCatalog.popular[index];
                  final isSelected = c == widget.selectedCurrency;
                  return GestureDetector(
                    onTap: () {
                      widget.onSelected(c);
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? HubDesignTokens.primaryButtonBg(isDark)
                            : (isDark
                                  ? const Color(0xFF221F1A)
                                  : const Color(0xFFF3EDE2)),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isSelected
                              ? HubDesignTokens.primaryButtonBg(isDark)
                              : HubColors.borderSubtle(isDark),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${c.flag} ${c.code}',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? HubDesignTokens.primaryButtonFg(isDark)
                              : HubColors.textPrimary(isDark),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 12),
          SizedBox(
            height: 360,
            child: results.isEmpty
                ? Center(
                    child: Text(
                      isUrdu ? 'کوئی کرنسی نہیں ملی' : 'No currency found',
                      style: TextStyle(
                        fontFamily: localizedFontFamily(context),
                        color: HubColors.textMuted(isDark),
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final c = results[index];
                      return HubSheetOptionTile(
                        leading: Text(
                          c.flag,
                          style: const TextStyle(fontSize: 22),
                        ),
                        title: c.localizedName(isUrdu: isUrdu),
                        subtitle: c.code,
                        trailingLabel: c.symbol,
                        selected: c == widget.selectedCurrency,
                        onTap: () {
                          widget.onSelected(c);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

