import 'package:flutter/material.dart';

class LocalAssetVisual extends StatelessWidget {
  const LocalAssetVisual({
    super.key,
    required this.path,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
  });

  final String path;
  final Widget fallback;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius;
    return Image.asset(
      path,
      fit: radius == null ? fit : null,
      alignment: alignment,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => fallback,
      frameBuilder: radius == null
          ? null
          : (context, image, frame, wasSynchronouslyLoaded) => FittedBox(
              fit: fit,
              alignment: alignment,
              child: ClipRRect(borderRadius: radius, child: image),
            ),
    );
  }
}
