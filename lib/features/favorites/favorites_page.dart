import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'favorites_controller.dart';
import '../products/presentation/widgets/product_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesController>();
    final items = fav.items;

    return Scaffold(
      appBar: AppBar(title: const Text("Favoritos")),
      body:
          items.isEmpty
              ? const Center(child: Text("Aún no tienes favoritos ❤️"))
              : GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => ProductCard(product: items[i]),
              ),
    );
  }
}
