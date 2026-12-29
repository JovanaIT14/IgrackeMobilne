import 'dart:typed_data';

import 'package:flutter/material.dart';

class LocalAssetVisual extends StatelessWidget {
  const LocalAssetVisual({
    super.key,
    required this.path,
    required this.fallback,
    this.bytes,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.onLoaded,
    this.onError,
  });

  final String path;
  final Uint8List? bytes;
  final Widget fallback;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final VoidCallback? onLoaded;
  final VoidCallback? onError;

  static bool isNetworkPath(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        !RegExp(r'\s').hasMatch(value);
  }

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius;
    final imageFit = radius == null ? fit : null;

    Widget handleError(BuildContext context, Object error, StackTrace? stack) {
      final callback = onError;
      if (callback != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => callback());
      }
      return fallback;
    }

    Widget buildFrame(
      BuildContext context,
      Widget image,
      int? frame,
      bool loaded,
    ) {
      final callback = onLoaded;
      if (frame != null && callback != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => callback());
      }
      if (radius == null) return image;
      return FittedBox(
        fit: fit,
        alignment: alignment,
        child: ClipRRect(borderRadius: radius, child: image),
      );
    }

    final frameBuilder = radius != null || onLoaded != null ? buildFrame : null;
    final memory = bytes;
    //sa uredjaja
    if (memory != null) {
      return Image.memory(
        memory,
        fit: imageFit,
        alignment: alignment,
        excludeFromSemantics: true,
        errorBuilder: handleError,
        frameBuilder: frameBuilder,
      );
    }
    if (isNetworkPath(path)) {
      return Image.network(
        path,
        fit: imageFit,
        alignment: alignment,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        excludeFromSemantics: true,
        errorBuilder: handleError,
        frameBuilder: frameBuilder,
      );
    }
    if (path.isEmpty) return fallback;
    return Image.asset(
      path,
      fit: imageFit,
      alignment: alignment,
      excludeFromSemantics: true,
      errorBuilder: handleError,
      frameBuilder: frameBuilder,
    );
  }
}
