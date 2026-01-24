import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/storage/secure_storage.dart';
import '../auth/presentation/login_page.dart';
import '../checkout/checkout_step1_page.dart';
import 'cart_controller.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      appBar: AppBar(title: const Text("Mi carrito"), elevation: 0),

      body:
          cart.items.isEmpty
              ? _emptyCart(context, colors)
              : _cartList(cart, context, colors),

      bottomNavigationBar:
          cart.items.isEmpty ? null : _bottomSummary(context, cart, colors),
    );
  }

  // ===============================
  // EMPTY STATE
  // ===============================

  Widget _emptyCart(BuildContext context, ColorScheme colors) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: colors.onSurface.withOpacity(0.4),
          ),
          const SizedBox(height: 16),
          Text(
            "Tu carrito está vacío",
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            "Agrega productos para continuar",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  // ===============================
  // CART LIST
  // ===============================

  Widget _cartList(
    CartController cart,
    BuildContext context,
    ColorScheme colors,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: cart.items.length,
      itemBuilder: (_, i) {
        final product = cart.items[i];

        return Card(
          elevation: 1,
          color: colors.surfaceVariant,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // 🖼 IMAGE
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    product["image"],
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(width: 12),

                // 📦 INFO
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product["name"],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "S/ ${product["price"]}",
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ➖ ➕ CONTROLES
                      Row(
                        children: [
                          _qtyButton(
                            icon: Icons.remove,
                            colors: colors,
                            onTap: () => cart.decrease(product),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              product["quantity"].toString(),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),

                          _qtyButton(
                            icon: Icons.add,
                            colors: colors,
                            onTap: () => cart.increase(product),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ❌ DELETE
                IconButton(
                  icon: Icon(Icons.delete_outline, color: colors.error),
                  onPressed: () => cart.remove(product),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _qtyButton({
    required IconData icon,
    required VoidCallback onTap,
    required ColorScheme colors,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: colors.outline.withOpacity(0.3)),
        ),
        child: Icon(icon, size: 18, color: colors.onSurface),
      ),
    );
  }

  // ===============================
  // BOTTOM SUMMARY
  // ===============================

  Widget _bottomSummary(
    BuildContext context,
    CartController cart,
    ColorScheme colors,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 💰 TOTAL
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total", style: Theme.of(context).textTheme.titleMedium),
                Text(
                  "S/ ${cart.total.toStringAsFixed(2)}",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 🟢 CTA
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  _goToCheckout(context);
                },
                child: const Text(
                  "Continuar con la compra",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _goToCheckout(BuildContext context) async {
    final token = await SecureStorage.getToken();

    if (token == null) {
      _loginRequired(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutStep1Page()),
    );
  }

  void _loginRequired(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          "Inicia sesión para continuar con el checkout",
        ),
        action: SnackBarAction(
          label: "Iniciar sesión",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          },
        ),
      ),
    );
  }
}
