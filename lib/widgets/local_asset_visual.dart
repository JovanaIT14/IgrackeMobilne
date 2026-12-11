import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LocalAssetVisual extends StatelessWidget {
  const LocalAssetVisual({
    super.key,
    required this.path,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
  });

  static final _assetPaths = Expando<Future<Set<String>>>();

  final String path;
  final Widget fallback;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final bundle = DefaultAssetBundle.of(context);
    final paths = _assetPaths[bundle] ??= AssetManifest.loadFromAssetBundle(
      bundle,
    ).then((manifest) => manifest.listAssets().toSet());

    return FutureBuilder<Set<String>>(
      future: paths,
      builder: (context, snapshot) {
        if (!(snapshot.data?.contains(path) ?? false)) return fallback;
        final image = Image.asset(
          path,
          bundle: bundle,
          fit: borderRadius == null ? fit : null,
          alignment: alignment,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) => fallback,
        );
        final radius = borderRadius;
        if (radius == null) return image;
        return FittedBox(
          fit: fit,
          alignment: alignment,
          child: ClipRRect(borderRadius: radius, child: image),
        );
      },
    );
  }
}
