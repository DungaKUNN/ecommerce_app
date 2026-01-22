import 'package:flutter/material.dart';
import '../../home/home_page.dart';
import 'package:intl/intl.dart';

class OrderDetailPage extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderDetailPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order["status"]);

    return Scaffold(
      appBar: AppBar(
        title: Text(order["order_number"]),
        backgroundColor: statusColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔖 ESTADO
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle("Estado del pedido"),
              Chip(
                label: Text(
                  order["status"],
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: statusColor,
              ),
            ],
          ),

          const SizedBox(height: 20),

          _sectionTitle("Seguimiento del pedido"),
          const SizedBox(height: 12),
          _timeline(order["timeline"]),

          // 📦 PRODUCTOS
          _sectionTitle("Productos"),
          const SizedBox(height: 8),

          ...order["items"].map<Widget>((item) {
            return Card(
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: GestureDetector(
                  onTap: () => _showImage(context, item["image"]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child:
                        item["image"] != null
                            ? Image.network(
                              item["image"],
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            )
                            : const Icon(Icons.image_not_supported),
                  ),
                ),
                title: Text(item["name"]),
                subtitle: Text(
                  "Cantidad: ${item["quantity"]}\nS/ ${item["price"]}",
                ),
              ),
            );
          }).toList(),

          const SizedBox(height: 20),

          // 💰 RESUMEN
          _sectionTitle("Resumen"),
          const SizedBox(height: 8),
          _summaryCard(),

          const SizedBox(height: 24),

          // ⚡ ACCIONES
          _sectionTitle("Acciones"),
          const SizedBox(height: 12),

          _actionButton(
            icon: Icons.shopping_cart,
            label: "Recomprar pedido",
            color: Colors.green,
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
                (route) => false,
              );
            },
          ),

          /*
          _actionButton(
            icon: Icons.local_shipping,
            label: "Seguimiento de envío",
            color: Colors.blue,
            onTap: () {
              _showTracking(context);
            },
          ),

          if (order["status"] == "PENDING_PAYMENT" || order["status"] == "PAID")
            _actionButton(
              icon: Icons.cancel,
              label: "Cancelar / Solicitar devolución",
              color: Colors.red,
              onTap: () {
                _confirmCancel(context);
              },
            ),
            */
        ],
      ),
    );
  }

  // ==========================
  // UI HELPERS
  // ==========================

  Widget _summaryCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row("Subtotal", order["subtotal"]),
            _row("Envío", order["shipping"]),
            const Divider(),
            _row("Total", order["total"], bold: true),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(icon, color: Colors.white),
        label: Text(label),
        onPressed: onTap,
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _row(String label, dynamic value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            "S/ $value",
            style: TextStyle(fontWeight: bold ? FontWeight.bold : null),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case "PAID":
        return Colors.green;
      case "SHIPPED":
        return Colors.blue;
      case "DELIVERED":
        return Colors.purple;
      case "CANCELLED":
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  int _statusIndex(String status) {
    switch (status) {
      case "PENDING_PAYMENT":
        return 0;
      case "PAID":
        return 1;
      case "SHIPPED":
        return 2;
      case "DELIVERED":
        return 3;
      default:
        return 0;
    }
  }

  String? _getDateForStatus(String status) {
    final entry = order["timeline"].firstWhere(
      (e) => e["status"] == status,
      orElse: () => null,
    );

    if (entry == null) return null;

    return DateFormat(
      "dd MMM yyyy • HH:mm",
    ).format(DateTime.parse(entry["date"]));
  }

  // ==========================
  // MODALS
  // ==========================

  // void _showTracking(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder:
  //         (_) => Padding(
  //           padding: const EdgeInsets.all(20),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: const [
  //               Text(
  //                 "Seguimiento de envío",
  //                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //               ),
  //               SizedBox(height: 16),
  //               ListTile(
  //                 leading: Icon(Icons.check_circle, color: Colors.green),
  //                 title: Text("Pedido confirmado"),
  //               ),
  //               ListTile(
  //                 leading: Icon(Icons.local_shipping, color: Colors.blue),
  //                 title: Text("En camino"),
  //               ),
  //               ListTile(
  //                 leading: Icon(Icons.home, color: Colors.grey),
  //                 title: Text("Entregado"),
  //               ),
  //             ],
  //           ),
  //         ),
  //   );
  // }

  // void _confirmCancel(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder:
  //         (_) => AlertDialog(
  //           title: const Text("¿Cancelar pedido?"),
  //           content: const Text(
  //             "¿Estás seguro que deseas cancelar o solicitar devolución?",
  //           ),
  //           actions: [
  //             TextButton(
  //               child: const Text("No"),
  //               onPressed: () => Navigator.pop(context),
  //             ),
  //             ElevatedButton(
  //               style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
  //               child: const Text("Sí, continuar"),
  //               onPressed: () {
  //                 Navigator.pop(context);
  //               },
  //             ),
  //           ],
  //         ),
  //   );
  // }

  void _showImage(BuildContext context, String? imageUrl) {
    if (imageUrl == null) return;

    showDialog(
      context: context,
      builder:
          (_) => Dialog(
            insetPadding: const EdgeInsets.all(16),
            backgroundColor: Colors.black,
            child: Stack(
              children: [
                InteractiveViewer(
                  child: Image.network(imageUrl, fit: BoxFit.contain),
                ),
                Positioned(
                  top: 8,
                  right: 8,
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

  Widget _timeline(List timeline) {
    final currentStatus = order["status"];

    final allSteps = ["PENDING_PAYMENT", "PAID", "SHIPPED", "DELIVERED"];

    return Column(
      children:
          allSteps.map((status) {
            final isCompleted =
                _statusIndex(status) < _statusIndex(currentStatus);
            final isActive = status == currentStatus;
            final date = _getDateForStatus(status);

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Icon(
                      isCompleted
                          ? Icons.check_circle
                          : isActive
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color:
                          isCompleted || isActive
                              ? _statusColor(status)
                              : Colors.grey,
                    ),
                    if (status != allSteps.last)
                      Container(
                        width: 2,
                        height: 30,
                        color: Colors.grey.shade400,
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _statusLabel(status),
                        style: TextStyle(
                          fontWeight:
                              isActive ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (date != null)
                        Text(
                          date,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case "PENDING_PAYMENT":
        return "Pedido creado";
      case "PAID":
        return "Pago confirmado";
      case "SHIPPED":
        return "Enviado";
      case "DELIVERED":
        return "Entregado";
      case "CANCELLED":
        return "Cancelado";
      default:
        return status;
    }
  }
}
