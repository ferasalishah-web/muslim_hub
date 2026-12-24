import 'package:flutter/material.dart';

/// Centralized Figma 8-Point Design System Spacing Tokens for Muslim Hub.
///
/// Ensures consistent, pixel-perfect visual rhythm, padding, margins,
/// and radii across all screens of the application.
class HubSpacing {
  HubSpacing._();

  // ---------------------------------------------------------------------------
  // Core 8-Point Grid Spacing Units
  // ---------------------------------------------------------------------------
  /// 2.0 dp - Micro border offset, hairline margins
  static const double xxxs = 2.0;

  /// 4.0 dp - Pill inner padding, badge vertical padding
  static const double xxs = 4.0;

  /// 6.0 dp - Compact element gap
  static const double compact = 6.0;

  /// 8.0 dp - Tight list item gap, chip horizontal margin
  static const double xs = 8.0;

  /// 10.0 dp - Medium-tight padding
  static const double smCompact = 10.0;

  /// 12.0 dp - Standard row item spacing, subtitle gap
  static const double sm = 12.0;

  /// 14.0 dp - Medium separator
  static const double mdCompact = 14.0;

  /// 16.0 dp - Standard card padding, universal screen horizontal margin
  static const double md = 16.0;

  /// 16.0 dp - Universal screen horizontal margin, section separation
  static const double lg = 16.0;

  /// 20.0 dp - Section separation, comfortable gap
  static const double xlCompact = 20.0;

  /// 24.0 dp - Major card separation, hero bottom margin
  static const double xl = 24.0;

  /// 24.0 dp - Canonical breathing space before a new HubSectionHeader (2.4x proximity ratio)
  static const double sectionGap = xl;

  /// 10.0 dp - Canonical gap between a HubSectionHeader and its first card/list
  static const double sectionHeaderGap = smCompact;

  /// 32.0 dp - Large section divider, header top margin
  static const double xxl = 32.0;

  /// 40.0 dp - Screen bottom padding, splash gaps
  static const double xxxl = 40.0;

  // ---------------------------------------------------------------------------
  // Screen-Level Padding Presets
  // ---------------------------------------------------------------------------
  /// Standard horizontal screen margins: 20dp left & right
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(horizontal: lg);

  /// Standard screen content padding: (20dp, 12dp, 20dp, 24dp)
  static const EdgeInsets screenPadding = EdgeInsets.fromLTRB(lg, sm, lg, xl);

  /// Standard scrolling list content padding with comfortable bottom clearance
  static const EdgeInsets listContentPadding = EdgeInsets.fromLTRB(lg, xs, lg, xxxl);

  // ---------------------------------------------------------------------------
  // Card & Container Presets
  // ---------------------------------------------------------------------------
  /// Standard card inner padding: 16dp all sides
  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  /// Standard card outer margin: 20dp horizontal, 8dp vertical
  static const EdgeInsets cardMargin = EdgeInsets.symmetric(horizontal: lg, vertical: xs);

  // ---------------------------------------------------------------------------
  // Border Radius Tokens (Disciplined, Quiet-Luxury Architectural Curves)
  // ---------------------------------------------------------------------------
  /// 8.0 dp - Small badges, tag chips
  static const double radiusSm = 8.0;

  /// 10.0 dp - Action buttons, medium chips
  static const double radiusBtn = 10.0;

  /// 12.0 dp - Standard buttons, filter pills
  static const double radiusMd = 12.0;

  /// 14.0 dp - Segmented control pills, action buttons
  static const double radiusPill = 14.0;

  /// 14.0 dp - Secondary cards, dialog corners
  static const double radiusLg = 14.0;

  /// 16.0 dp - Primary content cards, edition cards
  static const double radiusCard = 16.0;

  /// 18.0 dp - Hero banners, featured containers
  static const double radiusHero = 18.0;

  // ---------------------------------------------------------------------------
  // Component Size Constants
  // ---------------------------------------------------------------------------
  /// 44.0 dp - Standard segmented tab bar height
  static const double segmentedBarHeight = 44.0;

  /// 48.0 dp - Standard touch target height
  static const double touchTargetMin = 48.0;
}
