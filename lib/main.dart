import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/presentation/login_page.dart';
import 'core/theme/theme_controller.dart';
import 'features/cart/cart_controller.dart';
import 'features/favorites/favorites_controller.dart';
import 'features/checkout/checkout_controller.dart';
import 'features/orders/orders_controller.dart';
import 'features/account/profile_controller.dart';
import 'core/routes/app_routes.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => CartController()),
        ChangeNotifierProvider(create: (_) => FavoritesController()),
        ChangeNotifierProvider(create: (_) => CheckoutController()),
        ChangeNotifierProvider(create: (_) => OrdersController()..loadOrders()),
        ChangeNotifierProvider(create: (_) => ProfileController()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: theme.themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const LoginPage(),

      routes: AppRoutes.routes,
    );
  }
}
