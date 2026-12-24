import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:muslim_hub/core/typography/localized_font.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/data/hafizi_page_cache_manager.dart';
import 'package:muslim_hub/features/quran/hafizi_quran/application/hafizi_page_theme.dart';

/// Renders an authentic 5K Ultra HD scanned page from the Indo-Pak 16-line Mushaf.
///
/// Pages are saved permanently in [HafiziPageCacheManager]'s app documents storage,
/// opening in 0ms offline once downloaded. Supports dark mode color inversion
/// (Midnight/Emerald) and warm Sepia tint.
class HafiziScannedPage extends StatefulWidget {
  const HafiziScannedPage({
    super.key,
    required this.pageNumber,
    required this.colors,
  });

  /// Printed Mushaf page number (2 to 549).
  final int pageNumber;
  final HafiziPageColors colors;

  @override
  State<HafiziScannedPage> createState() => _HafiziScannedPageState();
}

class _HafiziScannedPageState extends State<HafiziScannedPage> {
  File? _localFile;
  bool _isLoading = true;
  bool _hasError = false;
  int _loadToken = 0;
  StreamSubscription<int>? _savedSub;

  @override
  void initState() {
    super.initState();
    _savedSub = HafiziPageCacheManager.pageSavedStream.listen((savedPage) {
      final target = HafiziPageCacheManager.normalizePageNumber(widget.pageNumber);
      if (savedPage == target && mounted && (_hasError || _localFile == null)) {
        _loadPage();
      }
    });
    _loadPage();
  }

  @override
  void didUpdateWidget(covariant HafiziScannedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber) {
      _loadPage();
    }
  }

  @override
  void dispose() {
    _savedSub?.cancel();
    super.dispose();
  }

  Future<void> _loadPage({bool forceRedownload = false}) async {
    if (forceRedownload) {
      if (_localFile != null) {
        await FileImage(_localFile!).evict();
      }
      await HafiziPageCacheManager.invalidatePage(widget.pageNumber);
    } else {
      final syncFile =
          HafiziPageCacheManager.getLocalPageFileSync(widget.pageNumber);
      if (syncFile != null) {
        ++_loadToken;
        if (mounted) {
          setState(() {
            _localFile = syncFile;
            _isLoading = false;
            _hasError = false;
          });
        }
        _precacheNeighbors();
        return;
      }
    }

    final token = ++_loadToken;
    if (mounted) {
      setState(() {
        _localFile = null;
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final file = await HafiziPageCacheManager.getOrDownloadPage(
        widget.pageNumber,
      );
      if (!mounted || token != _loadToken) return;
      setState(() {
        _localFile = file;
        _isLoading = false;
        _hasError = false;
      });
      // Prefetch neighbors only after the active page succeeds so it gets full bandwidth.
      _precacheNeighbors();
    } catch (_) {
      if (!mounted || token != _loadToken) return;
      setState(() {
        _localFile = null;
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _precacheNeighbors() {
    if (widget.pageNumber < HafiziPageCacheManager.maxPageNumber) {
      HafiziPageCacheManager.precachePage(widget.pageNumber + 1);
    }
    if (widget.pageNumber > HafiziPageCacheManager.minPageNumber) {
      HafiziPageCacheManager.precachePage(widget.pageNumber - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;
    final screenWidth = MediaQuery.of(context).size.width;
    final memWidth =
        (screenWidth * devicePixelRatio * 1.15).round().clamp(1080, 2400);

    Widget child;
    if (_localFile != null) {
      final fileImage = Image.file(
        _localFile!,
        key: ValueKey('page-file-${widget.pageNumber}-$_loadToken'),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        cacheWidth: memWidth,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          debugPrint(
            '[HafiziScannedPage] Decode error on page ${widget.pageNumber}: $error',
          );
          return _buildError(context, isUrdu, allowRedownload: true);
        },
      );
      final filtered = colors.colorFilter != null
          ? ColorFiltered(
              colorFilter: colors.colorFilter!,
              child: fileImage,
            )
          : fileImage;
      // Smartly trim baked-in white scanner margins (~12%) so the Mushaf
      // frame fills edge-to-edge while preserving outer Manzil/Ruku markers.
      child = ClipRect(
        child: Transform.scale(
          scale: 1.13,
          child: filtered,
        ),
      );
    } else if (_isLoading) {
      child = _buildLoading(context, isUrdu);
    } else {
      child = _buildError(context, isUrdu);
    }

    return Container(
      color: colors.background,
      child: Center(child: child),
    );
  }

  Widget _buildLoading(BuildContext context, bool isUrdu) {
    final colors = widget.colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: CircularProgressIndicator(
              strokeWidth: 2.8,
              color: colors.accent,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isUrdu
                ? 'صفحہ ${widget.pageNumber - 1} لوڈ ہو رہا ہے...'
                : 'Loading Page ${widget.pageNumber - 1}...',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colors.text.withValues(alpha: 0.65),
              fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    bool isUrdu, {
    bool allowRedownload = false,
  }) {
    assert(_hasError || _localFile != null);
    final colors = widget.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: colors.accent.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 12),
            Text(
              isUrdu ? 'صفحہ لوڈ نہیں ہو سکا' : 'Could not load page',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.text,
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isUrdu
                  ? 'برائے مہربانی اپنا انٹرنیٹ کنکشن چیک کریں'
                  : 'Please check your internet connection',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: colors.text.withValues(alpha: 0.6),
                fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _loadPage(forceRedownload: allowRedownload),
              icon: Icon(Icons.refresh_rounded, size: 18, color: colors.accent),
              label: Text(
                isUrdu ? 'دوبارہ کوشش کریں' : 'Retry',
                style: TextStyle(
                  color: colors.accent,
                  fontWeight: FontWeight.w600,
                  fontFamily: isUrdu ? urduFontFamily : 'Urbanist',
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.accent.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
