import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_hub/data/services/reciter_image_service.dart';

/// An authentic portrait avatar for Quranic Reciters (Qaris).
///
/// Renders instantly from synchronous in-memory permanent file storage when
/// already saved on device, automatically triggers a one-time persistent
/// download on first view via [ReciterImageService], falls back cleanly to
/// any bundled asset, and renders an emerald initials emblem while loading.
class ReciterAvatar extends ConsumerStatefulWidget {
  const ReciterAvatar({
    super.key,
    required this.imageUrl,
    required this.name,
    this.fallbackImageUrl,
    this.identifier,
    this.assetPath,
    this.size = 48.0,
    this.isSelected = false,
    this.borderRadius = 14.0,
  });

  final String imageUrl;
  final String? fallbackImageUrl;
  final String? identifier;
  final String? assetPath;
  final String name;
  final double size;
  final bool isSelected;
  final double borderRadius;

  @override
  ConsumerState<ReciterAvatar> createState() => _ReciterAvatarState();
}

class _ReciterAvatarState extends ConsumerState<ReciterAvatar> {
  Future<File?>? _avatarFuture;
  String? _trackedKey;

  String? get _resolvedId =>
      widget.identifier ??
      widget.assetPath?.split('/').last.split('.').first;

  @override
  void initState() {
    super.initState();
    _primeAvatarFuture();
  }

  @override
  void didUpdateWidget(covariant ReciterAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.identifier != widget.identifier ||
        oldWidget.imageUrl != widget.imageUrl ||
        oldWidget.assetPath != widget.assetPath) {
      _primeAvatarFuture();
    }
  }

  void _primeAvatarFuture() {
    final resolvedId = _resolvedId;
    final key = '$resolvedId|${widget.imageUrl}';
    if (_trackedKey == key && _avatarFuture != null) return;
    _trackedKey = key;

    if (resolvedId == null) {
      _avatarFuture = null;
      return;
    }

    final service = ref.read(reciterImageServiceProvider);
    final syncFile = service.getPermanentFileSync(resolvedId);
    if (syncFile != null) {
      _avatarFuture = Future.value(syncFile);
      return;
    }

    // Check permanent disk storage first; if not present yet, immediately fetch
    // and persist in Application Documents so future loads are instant.
    _avatarFuture = _loadAndAutoFetch(service, resolvedId, widget.imageUrl);
  }

  Future<File?> _loadAndAutoFetch(
    ReciterImageService service,
    String id,
    String imageUrl,
  ) async {
    final existing = await service.getPermanentFile(id);
    if (existing != null) return existing;
    if (imageUrl.trim().startsWith('http') ||
        (widget.fallbackImageUrl?.trim().startsWith('http') ?? false)) {
      return service.ensureReciterImage(
        id,
        imageUrl,
        fallbackImageUrl: widget.fallbackImageUrl,
      );
    }
    return null;
  }

  String _getInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'Q';
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isSelected
        ? const Color(0xFF9A762A)
        : (isDark ? Colors.white12 : const Color(0xFFE2E8F0));

    // Watch revision counter so background batch syncs also update this avatar.
    ref.watch(reciterImagesSyncedProvider);
    final service = ref.watch(reciterImageServiceProvider);
    final resolvedId = _resolvedId;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: borderColor,
          width: widget.isSelected ? 1.8 : 0.9,
        ),
        boxShadow: widget.isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFF9A762A).withValues(
                    alpha: isDark ? 0.35 : 0.15,
                  ),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          widget.borderRadius - (widget.isSelected ? 1.8 : 0.9),
        ),
        child: _buildImageContent(context, service, resolvedId, isDark),
      ),
    );
  }

  bool get isSelected => widget.isSelected;

  Widget _buildImageContent(
    BuildContext context,
    ReciterImageService service,
    String? resolvedId,
    bool isDark,
  ) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodeWidth = (widget.size * dpr).round().clamp(96, 384);

    if (resolvedId != null) {
      final syncFile = service.getPermanentFileSync(resolvedId);
      if (syncFile != null) {
        return _buildFileImage(syncFile, decodeWidth, isDark);
      }

      return FutureBuilder<File?>(
        future: _avatarFuture,
        builder: (context, snapshot) {
          final file = snapshot.data ?? service.getPermanentFileSync(resolvedId);
          if (file != null) {
            return _buildFileImage(file, decodeWidth, isDark);
          }
          return _buildAssetOrFallback(isDark);
        },
      );
    }

    return _buildAssetOrFallback(isDark);
  }

  Widget _buildFileImage(File file, int decodeWidth, bool isDark) {
    return Image.file(
      file,
      fit: BoxFit.cover,
      cacheWidth: decodeWidth,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => _buildAssetOrFallback(isDark),
    );
  }

  Widget _buildAssetOrFallback(bool isDark) {
    final assetPath = widget.assetPath;
    if (assetPath != null && assetPath.isNotEmpty) {
      return Image.asset(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallback(isDark),
      );
    }
    return _buildFallback(isDark);
  }

  Widget _buildFallback(bool isDark) {
    final gold = isDark ? const Color(0xFFE7CE8E) : const Color(0xFF9A762A);
    return Container(
      color: isDark ? const Color(0xFF221F1A) : const Color(0xFFF3EDE2),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _getInitials(widget.name),
            style: TextStyle(
              fontFamily: 'Urbanist',
              fontSize: widget.size * 0.34,
              fontWeight: FontWeight.w800,
              color: gold,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}
