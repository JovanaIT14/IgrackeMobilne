import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.purple,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.card_giftcard_outlined,
                color: AppColors.white,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'Toyland',
                style: text.headlineMedium?.copyWith(
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Dobro došli! Pronađite igračke koje će djeca voljeti.',
          style: text.bodyMedium?.copyWith(color: AppColors.mutedText),
        ),
      ],
    );
  }
}
