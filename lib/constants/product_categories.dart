import 'package:flutter/material.dart';

import 'app_colors.dart';

enum ProductCategory {
  plush(
    'Plišane igračke',
    'plush_toys',
    Icons.pets_outlined,
    AppColors.lightPink,
  ),
  puzzles(
    'Kocke i slagalice',
    'blocks_and_puzzles',
    Icons.extension_outlined,
    AppColors.lightMint,
  ),
  dolls(
    'Lutke i figure',
    'dolls_and_figures',
    Icons.emoji_people,
    AppColors.lightLavender,
  ),
  vehicles(
    'Vozila',
    'vehicles',
    Icons.directions_car_outlined,
    AppColors.lightMint,
  ),
  boardGames(
    'Društvene igre',
    'board_games',
    Icons.casino_outlined,
    AppColors.lightLavender,
  ),
  educational(
    'Edukativne igračke',
    'educational_toys',
    Icons.lightbulb_outline,
    AppColors.lightPink,
  );

  const ProductCategory(this.label, this.imageName, this.icon, this.color);

  final String label;
  final String imageName;
  final IconData icon;
  final Color color;

  String get imagePath => 'assets/images/categories/$imageName.webp';

  static ProductCategory? fromLabel(String label) {
    for (final category in values) {
      if (category.label == label) return category;
    }
    return null;
  }
}
