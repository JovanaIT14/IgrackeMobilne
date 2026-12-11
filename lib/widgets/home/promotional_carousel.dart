import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import 'promotional_banner.dart';

class PromotionalCarousel extends StatefulWidget {
  const PromotionalCarousel({super.key, required this.onPromotion});

  final ValueChanged<HomePromotion> onPromotion;

  @override
  State<PromotionalCarousel> createState() => _PromotionalCarouselState();
}

class _PromotionalCarouselState extends State<PromotionalCarousel> {
  final _controller = PageController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _buildCarousel(_bannerHeight(context, constraints.maxWidth)),
    );
  }

  double _bannerHeight(BuildContext context, double width) {
    final layout = PromotionalBanner.layoutFor(context, width);
    final scaler = MediaQuery.textScalerOf(context);
    final text = Theme.of(context).textTheme;
    final titleStyle = layout.compact ? text.titleLarge : text.headlineMedium;
    const actionPadding = PromotionalBanner.actionPadding;

    double measure(String value, TextStyle? style, double maxWidth) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout(maxWidth: maxWidth);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    var height = layout.compact ? 210.0 : 290.0;
    for (final promotion in HomePromotion.values) {
      final actionHeight =
          measure(
            promotion.action,
            text.labelLarge,
            layout.textWidth - actionPadding.horizontal,
          ) +
          actionPadding.vertical;
      final contentHeight =
          measure(promotion.title, titleStyle, layout.textWidth) +
          measure(promotion.description, text.bodyMedium, layout.textWidth) +
          PromotionalBanner.titleGap +
          PromotionalBanner.actionGap +
          math.max(actionHeight, PromotionalBanner.actionMinSize.height) +
          2 * layout.padding;
      height = math.max(height, contentHeight);
    }
    return height;
  }

  Widget _buildCarousel(double height) {
    return Column(
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _controller,
            itemCount: HomePromotion.values.length,
            onPageChanged: (index) => setState(() => _selectedIndex = index),
            itemBuilder: (context, index) => PromotionalBanner(
              promotion: HomePromotion.values[index],
              onTap: () => widget.onPromotion(HomePromotion.values[index]),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final promotion in HomePromotion.values)
              Semantics(
                selected: _selectedIndex == promotion.index,
                child: IconButton(
                  tooltip: promotion.title,
                  onPressed: () => _controller.animateToPage(
                    promotion.index,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOut,
                  ),
                  icon: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: _selectedIndex == promotion.index ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _selectedIndex == promotion.index
                          ? AppColors.purple
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
