import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../cart/cart_controller.dart';
import 'checkout_controller.dart';
import 'order_success_page.dart';
import '../../core/data/ubigeo_peru.dart';
import '../../core/storage/secure_storage.dart';
import '../payment/presentation/izipay_webview_page.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final checkout = context.watch<CheckoutController>();

    final subtotal = checkout.subtotal(cart.items);
    final total = checkout.total(cart.items);

    return Scaffold(
      appBar: AppBar(title: const Text("Finalizar compra")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _sectionTitle(Icons.location_on, "Dirección de entrega"),
            _addressCard(context),

            const SizedBox(height: 20),

            _sectionTitle(Icons.local_shipping, "Método de envío"),
            _shippingCard(context),

            const SizedBox(height: 20),

            _sectionTitle(Icons.receipt_long, "Resumen"),
            _summaryCard(context, subtotal, total),

            const SizedBox(height: 90),
          ],
        ),
      ),

      // CTA FIJO
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.lock),
            label: Text("Confirmar pedido • S/ ${total.toStringAsFixed(2)}"),
            onPressed: () async {
              try {
                if (!checkout.isAddressValid) {
                  _snack(context, "Completa tu dirección");
                  return;
                }
                if (!checkout.isShippingValid) {
                  _snack(context, "Selecciona un envío");
                  return;
                }

                // 🔐 Obtener token real
                final token = await SecureStorage.getToken();
                if (token == null) {
                  _snack(context, "Sesión expirada, vuelve a iniciar sesión");
                  return;
                }

                // 1️⃣ Crear orden (PENDIENTE)
                final order = await checkout.confirmOrder(
                  token: token,
                  cartItems: cart.items,
                );

                final email = await SecureStorage.getEmail();
                print("📧 EMAIL GUARDADO: $email");

                if (email == null) {
                  _snack(context, "No se pudo obtener el email del usuario");
                  return;
                }

                // 2️⃣ Inicializar Izipay
                final payment = await checkout.initIzipayPayment(
                  amount: total,
                  orderId: order["order_number"],
                  email: email,
                );

                print("🧾 IZIPAY INIT OK: $payment");

                // 3️⃣ Abrir WebView
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => IzipayWebViewPage(
                          url: payment['paymentUrl'],
                          params: Map<String, String>.from(payment['params']),
                          orderNumber: order['order_number'],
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
                    MaterialPageRoute(
                      builder: (_) => OrderSuccessPage(order: order),
                    ),
                  );
                } else {
                  _snack(context, "Pago cancelado");
                }
              } catch (e) {
                print("🔥 CHECKOUT ERROR: $e");

                final message = e.toString().replaceFirst("Exception: ", "");
                _snack(context, message);
              }
            },
          ),
        ),
      ),
    );
  }

  // =========================
  // SECTIONS
  // =========================

  Widget _sectionTitle(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _addressCard(BuildContext context) {
    final checkout = context.watch<CheckoutController>();

    final departments = peruUbigeo.keys.toList();
    final districts =
        checkout.department != null
            ? peruUbigeo[checkout.department]!
            : <String>[];

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // País fijo
            Row(
              children: const [
                Text("🇵🇪", style: TextStyle(fontSize: 22)),
                SizedBox(width: 8),
                Text("Perú", style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              decoration: const InputDecoration(
                labelText: "Dirección",
                prefixIcon: Icon(Icons.home),
              ),
              onChanged: (v) => checkout.setAddressField("address", v),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: "Departamento",
                prefixIcon: Icon(Icons.map),
              ),
              value: checkout.department,
              items:
                  departments
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
              onChanged: (v) => checkout.setDepartment(v!),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: "Distrito",
                prefixIcon: Icon(Icons.location_city),
              ),
              value: checkout.district,
              items:
                  districts
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
              onChanged:
                  districts.isEmpty ? null : (v) => checkout.setDistrict(v!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shippingCard(BuildContext context) {
    final checkout = context.watch<CheckoutController>();

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Column(
        children:
            checkout.shippingMethods.map((m) {
              return RadioListTile<ShippingMethod>(
                value: m,
                groupValue: checkout.selectedShipping,
                onChanged: (_) => checkout.selectShipping(m),
                title: Text(m.name),
                subtitle: Text("Costo: S/ ${m.cost.toStringAsFixed(2)}"),
              );
            }).toList(),
      ),
    );
  }

  Widget _summaryCard(BuildContext context, double subtotal, double total) {
    final checkout = context.watch<CheckoutController>();

    return Card(
      margin: const EdgeInsets.only(top: 12),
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

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
