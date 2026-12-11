import 'package:flutter/material.dart';

import '../../models/catalog_filters.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.filters,
    required this.maxPrice,
    required this.ageGroups,
  });

  final CatalogFilters filters;
  final double maxPrice;
  final List<String> ageGroups;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late RangeValues _price;
  late String? _ageGroup;
  late bool _inStockOnly;
  late CatalogSort _sort;

  @override
  void initState() {
    super.initState();
    _price = RangeValues(
      (widget.filters.minPrice ?? 0).clamp(0.0, widget.maxPrice),
      (widget.filters.maxPrice ?? widget.maxPrice).clamp(0.0, widget.maxPrice),
    );
    _ageGroup = widget.filters.ageGroup;
    _inStockOnly = widget.filters.inStockOnly;
    _sort = widget.filters.sort;
  }

  void _apply() {
    Navigator.of(context).pop(
      CatalogFilters(
        minPrice: _price.start == 0 ? null : _price.start,
        maxPrice: _price.end == widget.maxPrice ? null : _price.end,
        ageGroup: _ageGroup,
        inStockOnly: _inStockOnly,
        sort: _sort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Filteri i sortiranje', style: text.titleLarge),
            const SizedBox(height: 16),
            Text('Raspon cijena', style: text.titleMedium),
            Text('${_price.start.round()} – ${_price.end.round()} RSD'),
            RangeSlider(
              min: 0,
              max: widget.maxPrice,
              values: _price,
              labels: RangeLabels(
                '${_price.start.round()} RSD',
                '${_price.end.round()} RSD',
              ),
              onChanged: (value) => setState(() {
                _price = RangeValues(
                  value.start.roundToDouble(),
                  value.end.roundToDouble(),
                );
              }),
            ),
            Text('Preporučeni uzrast', style: text.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (final age in [null, ...widget.ageGroups])
                  ChoiceChip(
                    label: Text(age ?? 'Svi uzrasti'),
                    selected: _ageGroup == age,
                    onSelected: (_) => setState(() => _ageGroup = age),
                  ),
              ],
            ),
            SwitchListTile(
              value: _inStockOnly,
              onChanged: (value) => setState(() => _inStockOnly = value),
              contentPadding: EdgeInsets.zero,
              title: const Text('Samo proizvodi na stanju'),
            ),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Sortiranje'),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<CatalogSort>(
                  value: _sort,
                  isDense: true,
                  isExpanded: true,
                  items: [
                    for (final sort in CatalogSort.values)
                      DropdownMenuItem(
                        value: sort,
                        child: Text(
                          sort.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _sort = value);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _apply, child: const Text('Primijeni')),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(const CatalogFilters()),
              child: const Text('Poništi filtere'),
            ),
          ],
        ),
      ),
    );
  }
}
