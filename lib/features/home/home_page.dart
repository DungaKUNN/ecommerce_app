import 'dart:async';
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
  int bannerIndex = 0;
  String searchQuery = "";

  final TextEditingController searchController = TextEditingController();
  final PageController bannerController = PageController();
  Timer? bannerTimer;

  final List<Map<String, String>> banners = const [
    {
      "title": "Ofertas de temporada",
      "subtitle": "Hasta 40% en seleccionados",
      "image": "assets/images/login_header.jpg",
    },
    {
      "title": "Nuevas colecciones",
      "subtitle": "Lanzamientos semanales",
      "image": "assets/images/login_header.jpg",
    },
    {
      "title": "Envio express",
      "subtitle": "Recibe en 24 horas",
      "image": "assets/images/login_header.jpg",
    },
  ];

  @override
  void dispose() {
    bannerTimer?.cancel();
    bannerController.dispose();
    searchController.dispose();
    super.dispose();
  }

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
    _startBannerAutoPlay();

    return Column(
      children: [
        HomeHeader(
          searchController: searchController,
          onSearchChanged: (value) {
            setState(() => searchQuery = value);
          },
        ),
        const SizedBox(height: 8),

        _bannerSection(),
        const SizedBox(height: 12),

        CategoryFilter(
          onSelected: (id) {
            setState(() => selectedCategoryId = id);
          },
        ),

        const SizedBox(height: 8),

        Expanded(
          child: ProductsPage(
            categoryId: selectedCategoryId,
            searchQuery: searchQuery,
          ),
        ),
      ],
    );
  }

  Widget _bannerSection() {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: bannerController,
            itemCount: banners.length,
            onPageChanged: (index) => setState(() => bannerIndex = index),
            itemBuilder:
                (_, i) => _bannerCard(
                  title: banners[i]["title"]!,
                  subtitle: banners[i]["subtitle"]!,
                  image: banners[i]["image"]!,
                ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: bannerIndex == i ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color:
                    bannerIndex == i
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _startBannerAutoPlay() {
    if (bannerTimer != null) return;

    bannerTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!bannerController.hasClients) return;

      final nextIndex = (bannerIndex + 1) % banners.length;

      bannerController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _bannerCard({
    required String title,
    required String subtitle,
    required String image,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(image, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.55),
                    Colors.black.withOpacity(0.1),
                  ],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.white.withOpacity(0.9)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
