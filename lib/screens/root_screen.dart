import 'package:flutter/material.dart';

import '../models/catalog_filters.dart';
import '../widgets/home/promotional_banner.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key, this.adminPreview = false});

  final bool adminPreview;

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  final _pageController = PageController();
  int _selectedIndex = 0;
  int _catalogRequest = 0;
  String? _initialCategory;
  CatalogPromotion? _initialPromotion;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openCatalog({String? category, CatalogPromotion? promotion}) {
    setState(() {
      _catalogRequest++;
      _initialCategory = category;
      _initialPromotion = promotion;
    });
    _selectDestination(1);
  }

  void _openPromotion(HomePromotion promotion) {
    _openCatalog(
      promotion: switch (promotion) {
        HomePromotion.imagination => null,
        HomePromotion.learning => CatalogPromotion.learning,
        HomePromotion.gifts => CatalogPromotion.gifts,
      },
    );
  }

  void _selectDestination(int index) {
    if (widget.adminPreview && index == 2) {
      Navigator.of(context).pop();
      return;
    }
    if (_selectedIndex == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selectedIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            HomeScreen(
              onOpenCatalog: _openCatalog,
              onPromotion: _openPromotion,
              onSelectCategory: (category) => _openCatalog(category: category),
            ),
            SearchScreen(
              key: ValueKey(_catalogRequest),
              initialCategory: _initialCategory,
              initialPromotion: _initialPromotion,
            ),
            if (!widget.adminPreview) ...[
              CartScreen(onOpenCatalog: _openCatalog),
              ProfileScreen(onOpenCatalog: _openCatalog),
            ],
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectDestination,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Početna',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Katalog',
          ),
          if (widget.adminPreview)
            const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: Icon(Icons.admin_panel_settings),
              label: 'Admin panel',
            )
          else ...const [
            NavigationDestination(
              icon: Icon(Icons.shopping_cart_outlined),
              selectedIcon: Icon(Icons.shopping_cart),
              label: 'Korpa',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ],
      ),
    );
  }
}
