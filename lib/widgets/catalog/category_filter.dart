import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/product_categories.dart';

class CategoryFilter extends StatefulWidget {
  const CategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onChanged,
  });

  final String? selectedCategory;
  final ValueChanged<String?> onChanged;

  @override
  State<CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<CategoryFilter> {
  final _selectedChip = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selectedChip.currentContext;
      if (!mounted || widget.selectedCategory == null || chip == null) return;
      final renderObject = chip.findRenderObject();
      if (renderObject != null) {
        Scrollable.maybeOf(
          chip,
          axis: Axis.horizontal,
        )?.position.ensureVisible(renderObject, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scrollBehavior = ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior: scrollBehavior.copyWith(
        dragDevices: {...scrollBehavior.dragDevices, PointerDeviceKind.mouse},
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [
            for (final category in [null, ...ProductCategory.values])
              ChoiceChip(
                key: widget.selectedCategory == category?.label
                    ? _selectedChip
                    : null,
                label: Text(category?.label ?? 'Sve'),
                selected: widget.selectedCategory == category?.label,
                selectedColor: AppColors.lightLavender,
                onSelected: (_) => widget.onChanged(category?.label),
              ),
          ],
        ),
      ),
    );
  }
}
