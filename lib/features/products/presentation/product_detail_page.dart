import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../cart/cart_controller.dart';
import '../../cart/cart_page.dart';

class ProductDetailPage extends StatelessWidget {
  final Map product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: AppBar(
        elevation: 0,
        title: Text(product["name"], maxLines: 1),
        actions: [
          Consumer<CartController>(
            builder: (_, cart, __) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartPage()),
                      );
                    },
                  ),
                  if (cart.totalItems > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: _cartBadge(cart.totalItems, colors),
                    ),
                ],
              );
            },
          ),
        ],
      ),

      body: ListView(
        children: [_imageSection(context), _infoSection(context, colors)],
      ),

      bottomNavigationBar: _bottomBar(context, colors),
    );
  }

  // ===============================
  // SECTIONS
  // ===============================

  Widget _imageSection(BuildContext context) {
    return GestureDetector(
      onTap: () => _openImage(context),
      child: AspectRatio(
        aspectRatio: 1,
        child: CachedNetworkImage(
          imageUrl: product["image"],
          fit: BoxFit.cover,
          placeholder:
              (_, __) => const Center(child: CircularProgressIndicator()),
          errorWidget:
              (_, __, ___) => const Icon(Icons.image_not_supported, size: 60),
        ),
      ),
    );
  }

  Widget _infoSection(BuildContext context, ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🏷 NOMBRE
          Text(
            product["name"],
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          // 💰 PRECIO + STOCK
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "S/ ${product["price"]}",
                style: TextStyle(
                  fontSize: 26,
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _stockBadge(colors),
            ],
          ),

          const SizedBox(height: 20),

          // 📝 DESCRIPCIÓN
          Text("Descripción", style: Theme.of(context).textTheme.titleMedium),

          const SizedBox(height: 8),

          Text(
            product["description"] ?? "Sin descripción disponible",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.4),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context, ColorScheme colors) {
    final int stock = product["stock"] ?? 0;
    final bool hasStock = stock > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: hasStock ? colors.primary : colors.surfaceVariant,
          foregroundColor:
              hasStock ? colors.onPrimary : colors.onSurfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed:
            hasStock
                ? () {
                  context.read<CartController>().add(product);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text("Producto agregado al carrito"),
                      action: SnackBarAction(
                        label: "Ver carrito",
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CartPage()),
                          );
                        },
                      ),
                    ),
                  );
                }
                : null, // 🔥 CLAVE
        child: Text(
          hasStock ? "Agregar al carrito" : "Producto sin stock",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // ===============================
  // UI HELPERS
  // ===============================

  Widget _cartBadge(int count, ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.error,
        borderRadius: BorderRadius.circular(10),
      ),
      constraints: const BoxConstraints(minWidth: 18),
      child: Text(
        count.toString(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: colors.onError,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _stockBadge(ColorScheme colors) {
    final int stock = product["stock"] ?? 0;

    final bool hasStock = stock > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color:
            hasStock
                ? colors.primary.withOpacity(0.1)
                : colors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        hasStock ? "En stock ($stock)" : "Sin stock",
        style: TextStyle(
          color: hasStock ? colors.primary : colors.error,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ===============================
  // IMAGE FULLSCREEN
  // ===============================

  void _openImage(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (_) => Dialog(
            backgroundColor: Colors.black,
            insetPadding: const EdgeInsets.all(12),
            child: Stack(
              children: [
                InteractiveViewer(
                  child: Image.network(product["image"], fit: BoxFit.contain),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
