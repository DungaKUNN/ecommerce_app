import 'package:flutter/material.dart';

import 'widgets/home_header.dart';
import '../categories/presentation/category_filter.dart';
import '../products/presentation/products_page.dart';
import '../cart/cart_page.dart';
import 'account_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  int? selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final pages = [_homeContent(), const CartPage(), const AccountPage()];

    return Scaffold(
      body: SafeArea(child: pages[currentIndex]),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => setState(() => currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Carrito",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Mi cuenta"),
        ],
      ),
    );
  }

  Widget _homeContent() {
    return Column(
      children: [
        const HomeHeader(),
        const SizedBox(height: 8),

        CategoryFilter(
          onSelected: (id) {
            setState(() => selectedCategoryId = id);
          },
        ),

        const SizedBox(height: 8),

        Expanded(child: ProductsPage(categoryId: selectedCategoryId)),
      ],
    );
  }
}
