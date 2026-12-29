import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'constants/app_theme.dart';
import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/products_provider.dart';
import 'providers/user_provider.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/root_screen.dart';
import 'services/auth_service.dart';
import 'services/products_service.dart';

void main() {
  runApp(const _FirebaseStartup());
}

class _FirebaseStartup extends StatefulWidget {
  const _FirebaseStartup();

  @override
  State<_FirebaseStartup> createState() => _FirebaseStartupState();
}

class _FirebaseStartupState extends State<_FirebaseStartup> {
  late final Future<FirebaseApp> _initialization = _initializeFirebase();

  Future<FirebaseApp> _initializeFirebase() async {
    return Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FirebaseApp>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return const MyApp();
        }

        return MaterialApp(
          title: 'Toyland',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Pokretanje aplikacije nije uspjelo. Osvježite stranicu i pokušajte ponovo.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : const CircularProgressIndicator(
                      semanticsLabel: 'Učitavanje aplikacije',
                    ),
            ),
          ),
        );
      },
    );
  }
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
