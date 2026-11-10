import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows a photo from the internet. While loading, or if it fails (no internet),
/// it shows a blue placeholder instead of crashing.
class NetImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  const NetImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 0,
  });

  Widget _placeholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(gradient: AppColors.oceanGradient),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.landscape_rounded,
                color: Colors.white70, size: 32),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget img = url.isEmpty
        ? _placeholder()
        : Image.network(
            url,
            width: width,
            height: height,
            fit: fit,
            loadingBuilder: (ctx, child, progress) =>
                progress == null ? child : _placeholder(loading: true),
            errorBuilder: (ctx, error, stack) => _placeholder(),
          );
    if (radius <= 0) return img;
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
  }
}
