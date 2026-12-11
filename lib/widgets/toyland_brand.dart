import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class ToylandBrand extends StatelessWidget {
  const ToylandBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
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
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontFamily: 'Georgia',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
              color: AppColors.text,
            ),
          ),
        ),
      ],
    );
  }
}
