import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Gambar event yang tahan dua mode:
/// - kalau [imageUrl] diawali "assets/" -> coba Image.asset,
///   gagal (file belum ada) -> fallback network picsum.
/// - kalau URL -> CachedNetworkImage.
class EventImage extends StatelessWidget {
  final String imageUrl;
  final String eventId;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const EventImage({
    super.key,
    required this.imageUrl,
    required this.eventId,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (imageUrl.startsWith('assets/')) {
      child = Image.asset(
        imageUrl,
        height: height,
        width: width,
        fit: fit,
        cacheWidth: width != null ? (width! * 2).toInt() : null,
        cacheHeight: height != null ? (height! * 2).toInt() : null,
        errorBuilder: (ctx, err, stack) => _fallback(),
      );
    } else if (imageUrl.startsWith('http')) {
      child = CachedNetworkImage(
        imageUrl: imageUrl,
        height: height,
        width: width,
        fit: fit,
        memCacheWidth: width != null ? (width! * 2).toInt() : null,
        memCacheHeight: height != null ? (height! * 2).toInt() : null,
        placeholder: (ctx, url) => Container(
          height: height,
          color: Colors.grey.shade200,
          child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        errorWidget: (ctx, url, err) => _fallback(),
      );
    } else {
      child = _fallback();
    }
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _fallback() {
    return CachedNetworkImage(
      imageUrl: _fallbackUrl(eventId),
      height: height,
      width: width,
      fit: fit,
      memCacheWidth: width != null ? (width! * 2).toInt() : null,
      memCacheHeight: height != null ? (height! * 2).toInt() : null,
      placeholder: (ctx, url) => Container(
        height: height,
        color: Colors.grey.shade200,
        child: const Center(child: Icon(Icons.image)),
      ),
      errorWidget: (ctx, url, err) => Container(
        height: height,
        color: Colors.grey.shade300,
        child: const Icon(Icons.image, size: 40),
      ),
    );
  }

  /// URL fallback gambar event saat aset lokal belum tersedia.
  static String _fallbackUrl(String seed) =>
      'https://picsum.photos/seed/eventkuy$seed/600/400';
}
