import 'package:flutter/material.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
  });

  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: 'Smanji količinu',
          onPressed: maxQuantity > 0 && quantity > 1
              ? () => onChanged(quantity - 1)
              : null,
          icon: const Icon(Icons.remove),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Semantics(
            label: 'Odabrana količina',
            child: Text(
              '$quantity',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton.outlined(
          tooltip: 'Povećaj količinu',
          onPressed: quantity < maxQuantity
              ? () => onChanged(quantity + 1)
              : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
