import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'constants/app_theme.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/products_provider.dart';
import 'providers/user_provider.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/root_screen.dart';
import 'services/auth_service.dart';
import 'services/products_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider(AuthService())),
        ChangeNotifierProvider(
          create: (context) => ProductsProvider(
            LocalProductsService(),
            user: context.read<UserProvider>(),
          )..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (context) => CartProvider(
            context.read<ProductsProvider>(),
            context.read<UserProvider>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => OrdersProvider(
            context.read<UserProvider>(),
            context.read<CartProvider>(),
            context.read<ProductsProvider>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Toyland',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Consumer<UserProvider>(
          builder: (context, user, child) =>
              user.isAdmin ? const AdminScreen() : const RootScreen(),
        ),
      ),
    );
  }
}
