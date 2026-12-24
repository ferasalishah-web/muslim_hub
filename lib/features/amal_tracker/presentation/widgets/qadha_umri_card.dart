import 'package:flutter/material.dart';
import 'package:muslim_hub/core/components/hub_card.dart';
import 'package:muslim_hub/core/components/hub_dialog.dart';
import 'package:muslim_hub/core/design_system/hub_design_tokens.dart';
import 'package:muslim_hub/core/theme/app_colors.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';
import 'package:muslim_hub/features/amal_tracker/application/amal_logic.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

class QadhaUmriCard extends StatelessWidget {
  const QadhaUmriCard({
    super.key,
    required this.qadhaState,
    required this.onDecrement,
    required this.onSetCount,
  });

  final QadhaUmriState qadhaState;
  final ValueChanged<String> onDecrement;
  final void Function(String prayer, int count) onSetCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final subtitleText = qadhaState.totalRemaining == 0
        ? (isUrdu
              ? 'قضاء نمازیں درج کرنے کے لیے کسی بھی نماز پر ٹیپ کریں۔'
              : 'Tap any prayer below to enter missed prayers (Qadha) to track.')
        : (isUrdu
              ? 'جب کوئی قضاء نماز ادا کریں تو “-1” دبائیں یا تعداد تبدیل کرنے کے لیے ٹیپ کریں۔'
              : 'Tap “-1” whenever you pray a missed prayer, or tap a prayer to edit.');

    final prayers = [
      ('Fajr', qadhaState.fajr),
      ('Dhuhr', qadhaState.dhuhr),
      ('Asr', qadhaState.asr),
      ('Maghrib', qadhaState.maghrib),
      ('Isha', qadhaState.isha),
      ('Witr', qadhaState.witr),
    ];

    return HubCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Qadha Umri (Missed Prayers)',
                  style: HubTypography.cardTitle(isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: HubColors.goldAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${qadhaState.totalRemaining} Total Due',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: HubColors.goldAccent,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),
          Text(
            subtitleText,
            style: TextStyle(
              fontSize: 11,
              color: HubColors.textMuted(isDark),
            ),
          ),

          const SizedBox(height: 12),

          // 2-Column Grid of 6 Qadha Prayers
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: prayers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 10,
              childAspectRatio: 2.35,
            ),
            itemBuilder: (context, index) {
              final (name, remaining) = prayers[index];
              return _QadhaTile(
                name: name,
                remaining: remaining,
                isDark: isDark,
                onDecrement: () => onDecrement(name),
                onTapEdit: () => _showEditDialog(context, name, remaining, isDark),
              );
            },
          ),

          if (qadhaState.totalPrayed > 0) ...[
            const SizedBox(height: 14),
            Divider(color: HubColors.borderSubtle(isDark), height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PhosphorIcon(
                  PhosphorIcons.checkCircleFill,
                  size: 15,
                  color: HubColors.accentText(isDark),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Alhamdulillah! You have completed ${qadhaState.totalPrayed} Qadha prayers.',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: HubColors.accentText(isDark),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    String name,
    int current,
    bool isDark,
  ) {
    final controller = TextEditingController(text: '$current');
    HubDialog.show<void>(
      context: context,
      title: 'Edit $name Qadha Count',
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: HubColors.textPrimary(isDark),
        ),
        decoration: InputDecoration(
          labelText: 'Total missed $name prayers',
          labelStyle: TextStyle(color: HubColors.textSecondary(isDark)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: HubColors.textMuted(isDark)),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final parsed = int.tryParse(controller.text) ?? current;
            onSetCount(name, parsed);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: HubDesignTokens.primaryButtonBg(isDark),
            foregroundColor: HubDesignTokens.primaryButtonFg(isDark),
            elevation: 0,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _QadhaTile extends StatelessWidget {
  const _QadhaTile({
    required this.name,
    required this.remaining,
    required this.isDark,
    required this.onDecrement,
    required this.onTapEdit,
  });

  final String name;
  final int remaining;
  final bool isDark;
  final VoidCallback onDecrement;
  final VoidCallback onTapEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: HubColors.surfaceElevated(isDark),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: HubColors.borderSubtle(isDark),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Prayer Name & Count
          Expanded(
            child: InkWell(
              onTap: onTapEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: HubColors.textSecondary(isDark),
                    ),
                  ),
                  Text(
                    '$remaining left',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: remaining > 0
                          ? HubColors.goldAccent
                          : HubColors.accentText(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Quick -1 when Qadha remaining, or Edit icon when 0 so it's always actionable
          InkWell(
            onTap: remaining > 0 ? onDecrement : onTapEdit,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: remaining > 0
                    ? HubColors.sagePrimary.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: remaining > 0
                      ? HubColors.sagePrimary
                      : HubColors.borderSubtle(isDark),
                  width: 0.8,
                ),
              ),
              child: remaining > 0
                  ? const Text(
                      '-1',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: HubColors.sagePrimary,
                      ),
                    )
                  : Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: HubColors.textMuted(isDark),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

