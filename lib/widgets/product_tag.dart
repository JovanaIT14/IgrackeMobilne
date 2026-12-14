import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class ProductTag extends StatelessWidget {
  const ProductTag({super.key, required this.label, required this.color});

  static const horizontalPadding = 5.0;

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 3,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.text),
        ),
      ),
    );
  }
}
