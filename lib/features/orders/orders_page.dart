import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'orders_controller.dart';
import '../orders/presentation/order_detail_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  void initState() {
    super.initState();

    // 👇 CARGA REAL DE PEDIDOS
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersController>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<OrdersController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Mis pedidos")),
      body:
          controller.loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: () => controller.loadOrders(),
                child: ListView.builder(
                  itemCount: controller.orders.length,
                  itemBuilder: (_, i) {
                    final o = controller.orders[i];

                    return Card(
                      margin: const EdgeInsets.all(12),
                      child: ListTile(
                        title: Text(o["order_number"]),
                        subtitle: Text(o["status"]),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderDetailPage(order: o),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
    );
  }
}
