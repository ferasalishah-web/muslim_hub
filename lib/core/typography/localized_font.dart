import 'package:flutter/widgets.dart';
import 'package:muslim_hub/core/typography/app_typography.dart';

const urduFontFamily = HubTypography.urduFontFamily;
const latinFontFamily = HubTypography.englishFontFamily;
const arabicFontFamily = HubTypography.arabicFontFamily;

bool isUrduLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ur';

String localizedFontFamily(BuildContext context) =>
    isUrduLocale(context) ? urduFontFamily : latinFontFamily;

/// Returns a generous yet balanced line height for Urdu Nastaliq so tall
/// ascenders and diagonal descenders never clip inside compact UI boxes.
double localizedLineHeight(
  BuildContext context, {
  double latin = 1.35,
  double urdu = 1.65,
}) => isUrduLocale(context) ? urdu : latin;
