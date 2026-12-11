import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../toyland_brand.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ToylandBrand(),
        const SizedBox(height: 12),
        Text(
          'Dobro došli! Pronađite igračke koje će djeca voljeti.',
          style: text.bodyMedium?.copyWith(color: AppColors.mutedText),
        ),
      ],
    );
  }
}
