import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/order_model.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final Color background;
    switch (status) {
      case OrderStatus.pending:
        background = AppColors.lightYellow;
        break;
      case OrderStatus.processing:
        background = AppColors.lightLavender;
        break;
      case OrderStatus.shipped:
        background = AppColors.lavender;
        break;
      case OrderStatus.delivered:
        background = AppColors.lightMint;
        break;
      case OrderStatus.cancelled:
        background = AppColors.lightPink;
        break;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          status.label,
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}
