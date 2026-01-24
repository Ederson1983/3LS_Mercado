import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/products/presentation/products_page.dart';

import 'features/auth/presentation/login_page.dart';
import 'features/markets/presentation/markets_page.dart';
import 'features/prices/presentation/prices_page.dart';
import 'features/purchases/presentation/purchase_page.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/markets', builder: (_, __) => const MarketsPage()),
    GoRoute(path: '/products', builder: (_, __) => const ProductsPage()),
    GoRoute(path: '/purchase', builder: (_, __) => const PurchasePage()),

    GoRoute(
      path: '/markets/:id/prices',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final name = state.uri.queryParameters['name'] ?? 'Mercado';
        return PricesPage(marketId: id, marketName: name);
      },
    ),
  ],
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      title: '3LS Mercado',
      theme: ThemeData(
        useMaterial3: true,

        // Fundo geral (igual ao HTML)
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // #f8f9fa
        // Cor principal (botões, foco, etc.)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF007BFF), // #007bff
        ),

        // AppBar limpa, sem sombra
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F9FA),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.black),
        ),

        // Inputs iguais ao HTML
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Color(0xFFDDDDDD)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Color(0xFFDDDDDD)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Color(0xFF007BFF), width: 2),
          ),
        ),

        // Botão azul padrão (Bootstrap-like)
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF007BFF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Cards padrão
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: EdgeInsets.zero,
        ),

        // FloatingActionButton no mesmo azul
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF007BFF),
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}
