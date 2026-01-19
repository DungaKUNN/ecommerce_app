import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../product_detail_page.dart';
import '../../../favorites/favorites_controller.dart';

class ProductCard extends StatelessWidget {
  final Map product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final imageUrl = product["image"];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(product: product),
          ),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      memCacheHeight: 400, // 🔥 CLAVE
                      placeholder:
                          (_, __) => Container(color: Colors.grey.shade200),
                      errorWidget:
                          (_, __, ___) => const Icon(Icons.image_not_supported),
                    ),
                  ),

                  // ❤️ SOLO el icono se rebuild
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Selector<FavoritesController, bool>(
                      selector: (_, fav) => fav.isFavorite(product["id"]),
                      builder: (_, isFav, __) {
                        return Material(
                          color: Colors.black.withOpacity(0.25),
                          shape: const CircleBorder(),
                          child: IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              context.read<FavoritesController>().toggle(
                                product,
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                product["name"] ?? "Sin nombre",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                "S/ ${product["price"] ?? "0.00"}",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
