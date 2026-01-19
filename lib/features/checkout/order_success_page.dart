import 'package:flutter/material.dart';
import '../home/home_page.dart';

class OrderSuccessPage extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderSuccessPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Orden confirmada")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle, size: 64, color: Colors.green),
            const SizedBox(height: 12),

            Text(
              "¡Gracias por tu compra!",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),

            Text("Orden: ${order["order_number"]}"),
            Text(
              "Total pagado: S/ ${double.parse(order["total"].toString()).toStringAsFixed(2)}",
            ),
            Text("Estado: ${order["status"]}"),

            const Divider(height: 32),

            const Text(
              "Tu pedido fue registrado correctamente.",
              style: TextStyle(color: Colors.black54),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomePage()),
                    (_) => false,
                  );
                },
                child: const Text("Volver al inicio"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
