import 'package:flutter/material.dart';

import '../widgets/placeholder_screen_content.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.selectedCategory});

  final String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreenContent(
      title: 'Katalog',
      subtitle: selectedCategory,
    );
  }
}
