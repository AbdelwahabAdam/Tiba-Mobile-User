import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// A standardized network image widget for the Tiba user app.
/// Handles caching, placeholder, error fallback, and memory cache sizing.
class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final String fallbackAsset;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final Duration fadeInDuration;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppNetworkImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackAsset = 'assets/images/default_image.png',
    this.memCacheWidth,
    this.memCacheHeight,
    this.fadeInDuration = const Duration(milliseconds: 300),
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  bool get _isValidUrl {
    final url = imageUrl?.trim() ?? '';
    return url.isNotEmpty &&
        url.toLowerCase() != 'none' &&
        Uri.tryParse(url)?.hasScheme == true;
  }

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = _isValidUrl
        ? CachedNetworkImage(
            imageUrl: imageUrl!,
            width: width,
            height: height,
            fit: fit,
            memCacheWidth: memCacheWidth,
            memCacheHeight: memCacheHeight,
            fadeInDuration: fadeInDuration,
            placeholder: (context, url) =>
                placeholder ??
                Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            errorWidget: (context, url, error) =>
                errorWidget ??
                Image.asset(
                  fallbackAsset,
                  width: width,
                  height: height,
                  fit: fit,
                ),
          )
        : Image.asset(fallbackAsset, width: width, height: height, fit: fit);

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius as BorderRadiusGeometry,
        child: imageWidget,
      );
    }
    return imageWidget;
  }
}
