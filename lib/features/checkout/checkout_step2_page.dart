import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../cart/cart_controller.dart';
import 'checkout_controller.dart';
import '../../core/storage/secure_storage.dart';
import '../payment/presentation/izipay_webview_page.dart';
import 'order_success_page.dart';

class CheckoutStep2Page extends StatelessWidget {
  const CheckoutStep2Page({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final checkout = context.watch<CheckoutController>();

    final subtotal = checkout.subtotal(cart.items);
    final total = checkout.total(cart.items);

    return Scaffold(
      appBar: AppBar(title: const Text("Confirmar y pagar")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _customerSummary(checkout),
          const SizedBox(height: 12),
          _couponSection(checkout, subtotal),
          const SizedBox(height: 12),
          _summaryCard(checkout, subtotal, total),
        ],
      ),

      // CTA FINAL
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.lock),
            label: Text("Pagar ahora • S/ ${total.toStringAsFixed(2)}"),
            onPressed: () => _pay(context, cart, checkout, total),
          ),
        ),
      ),
    );
  }

  // ==========================
  // SECTIONS
  // ==========================

  Widget _customerSummary(CheckoutController checkout) {
    final c = checkout.customer;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.person),
        title: Text("${c["name"]} ${c["lastname"]}"),
        subtitle: Text("${c["email"]}\n${c["phone"]}"),
        isThreeLine: true,
      ),
    );
  }

  Widget _couponSection(CheckoutController checkout, double subtotal) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Cupón de descuento",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: "Ingresa tu cupón",
                    ),
                    onChanged: checkout.setCoupon,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => checkout.applyCoupon(subtotal),
                  child: const Text("Aplicar"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(
    CheckoutController checkout,
    double subtotal,
    double total,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row("Subtotal", subtotal),
            _row("Descuento", -checkout.discountTotal),
            _row("Envío", checkout.selectedShipping?.cost ?? 0),
            const Divider(),
            _row("Total", total, bold: true),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            "S/ ${value.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================
  // PAY FLOW
  // ==========================

  Future<void> _pay(
    BuildContext context,
    CartController cart,
    CheckoutController checkout,
    double total,
  ) async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) {
        _snack(context, "Sesión expirada");
        return;
      }

      // 1️⃣ Crear orden
      final order = await checkout.confirmOrder(
        token: token,
        cartItems: cart.items,
      );

      final email = checkout.customer["email"];

      // 2️⃣ Init Izipay
      final payment = await checkout.initIzipayPayment(
        amount: total,
        orderId: order["order_number"],
        email: email,
      );

      // 3️⃣ WebView
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => IzipayWebViewPage(
                url: payment["paymentUrl"],
                params: Map<String, String>.from(payment["params"]),
                orderNumber: order["order_number"],
                token: token,
              ),
        ),
      );

      // 4️⃣ Resultado
      if (result == true) {
        cart.clear();
        checkout.reset();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => OrderSuccessPage(order: order)),
        );
      } else {
        _snack(context, "Pago cancelado");
      }
    } catch (e) {
      _snack(context, e.toString().replaceFirst("Exception: ", ""));
    }
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
