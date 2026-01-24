import 'package:flutter/material.dart';
import '../data/products_service.dart';
import 'widgets/product_card.dart';

class ProductsPage extends StatefulWidget {
  final int? categoryId;
  final String? searchQuery;

  const ProductsPage({super.key, this.categoryId, this.searchQuery});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List products = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  // 🔑 ESTA PARTE FALTABA
  @override
  void didUpdateWidget(covariant ProductsPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.categoryId != widget.categoryId) {
      load();
    }
  }

  Future<void> load() async {
    setState(() => loading = true);

    products = await ProductService.getProducts(categoryId: widget.categoryId);

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final query = widget.searchQuery?.trim().toLowerCase() ?? "";

    final filtered =
        query.isEmpty
            ? products
            : products.where((product) {
              final name = product["name"].toString().toLowerCase();
              final description =
                  product["description"]?.toString().toLowerCase() ?? "";
              return name.contains(query) || description.contains(query);
            }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          query.isEmpty
              ? "No hay productos"
              : "No hay resultados para tu busqueda",
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: filtered.length,
      itemBuilder: (_, i) => ProductCard(product: filtered[i]),
    );
  }
}
