import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/product_categories.dart';
import '../local_asset_visual.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});

  final ProductCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: category.color,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 68,
                  child: LocalAssetVisual(
                    path: category.imagePath,
                    fit: BoxFit.contain,
                    fallback: Icon(
                      category.icon,
                      color: AppColors.purple,
                      size: 27,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  category.label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: AppColors.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
