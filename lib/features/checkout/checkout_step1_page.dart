import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import 'checkout_controller.dart';
import '../../core/data/ubigeo_peru.dart';
import 'checkout_step2_page.dart';

class CheckoutStep1Page extends StatefulWidget {
  const CheckoutStep1Page({super.key});

  @override
  State<CheckoutStep1Page> createState() => _CheckoutStep1PageState();
}

class _CheckoutStep1PageState extends State<CheckoutStep1Page> {
  // Controllers persistentes
  final _nameCtrl = TextEditingController();
  final _lastnameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  // Control de expansión
  bool expandCustomer = true;
  bool expandAddress = false;
  bool expandShipping = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _lastnameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final checkout = context.watch<CheckoutController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Finalizar compra")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _customerSection(checkout),
          const SizedBox(height: 12),
          _addressSection(checkout),
          const SizedBox(height: 12),
          _shippingSection(checkout),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed:
              checkout.isStep1Valid
                  ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CheckoutStep2Page(),
                      ),
                    );
                  }
                  : null,
          child: const Text("Continuar"),
        ),
      ),
    );
  }

  // =========================
  // DATOS CLIENTE
  // =========================
  Widget _customerSection(CheckoutController checkout) {
    return _sectionCard(
      expanded: expandCustomer,
      icon: Icons.person,
      title: "Datos del cliente",
      completed: checkout.isCustomerValid,
      onToggle: (v) => setState(() => expandCustomer = v),
      children: [
        _input(
          controller: _nameCtrl,
          label: "Nombre",
          icon: Icons.person,
          onChanged: (v) {
            checkout.setCustomerField("name", v);
            _autoNext(checkout);
          },
        ),
        _input(
          controller: _lastnameCtrl,
          label: "Apellido",
          icon: Icons.person_outline,
          onChanged: (v) {
            checkout.setCustomerField("lastname", v);
            _autoNext(checkout);
          },
        ),
        _input(
          controller: _phoneCtrl,
          label: "Teléfono",
          icon: Icons.phone,
          keyboard: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (v) {
            checkout.setCustomerField("phone", v);
            _autoNext(checkout);
          },
        ),
        _input(
          controller: _emailCtrl,
          label: "Email",
          icon: Icons.email,
          keyboard: TextInputType.emailAddress,
          onChanged: (v) {
            checkout.setCustomerField("email", v);
            _autoNext(checkout);
          },
        ),
      ],
    );
  }

  // =========================
  // DIRECCIÓN
  // =========================
  Widget _addressSection(CheckoutController checkout) {
    final departments = peruUbigeo.keys.toList();

    final provinces =
        checkout.department == null
            ? <String>[]
            : peruUbigeo[checkout.department!]!.keys.toList();

    final districts =
        (checkout.department != null && checkout.province != null)
            ? peruUbigeo[checkout.department!]![checkout.province!]!
            : <String>[];

    return _sectionCard(
      expanded: expandAddress,
      icon: Icons.location_on,
      title: "Dirección de entrega",
      completed: checkout.isAddressValid,
      onToggle: (v) => setState(() => expandAddress = v),
      children: [
        _input(
          controller: _addressCtrl,
          label: "Dirección",
          icon: Icons.home,
          onChanged: (v) => checkout.setAddressField("address", v),
        ),

        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: "Departamento"),
          value: checkout.department,
          items:
              departments
                  .map(
                    (d) => DropdownMenuItem<String>(value: d, child: Text(d)),
                  )
                  .toList(),
          onChanged: (v) => checkout.setDepartment(v!),
        ),

        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: "Provincia"),
          value: checkout.province,
          items:
              provinces
                  .map(
                    (p) => DropdownMenuItem<String>(value: p, child: Text(p)),
                  )
                  .toList(),
          onChanged: (v) => checkout.setProvince(v!),
        ),

        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: "Distrito"),
          value: checkout.district,
          items:
              districts
                  .map(
                    (d) => DropdownMenuItem<String>(value: d, child: Text(d)),
                  )
                  .toList(),
          onChanged: (v) => checkout.setDistrict(v!),
        ),
      ],
    );
  }

  // =========================
  // ENVÍO
  // =========================
  Widget _shippingSection(CheckoutController checkout) {
    return _sectionCard(
      expanded: expandShipping,
      icon: Icons.local_shipping,
      title: "Método de envío",
      completed: checkout.isShippingValid,
      onToggle: (v) => setState(() => expandShipping = v),
      children:
          checkout.shippingMethods.map((m) {
            return RadioListTile(
              value: m,
              groupValue: checkout.selectedShipping,
              onChanged: (_) {
                checkout.selectShipping(m);
                setState(() => expandShipping = false);
              },
              title: Text(m.name),
              subtitle: Text("S/ ${m.cost.toStringAsFixed(2)}"),
            );
          }).toList(),
    );
  }

  // =========================
  // AUTO AVANCE
  // =========================
  void _autoNext(CheckoutController checkout) {
    if (checkout.isCustomerValid && expandCustomer) {
      setState(() {
        expandCustomer = false;
        expandAddress = true;
      });
    }

    if (checkout.isAddressValid && expandAddress) {
      setState(() {
        expandAddress = false;
        expandShipping = true;
      });
    }
  }

  // =========================
  // UI HELPERS
  // =========================
  Widget _sectionCard({
    required bool expanded,
    required IconData icon,
    required String title,
    required bool completed,
    required Function(bool) onToggle,
    required List<Widget> children,
  }) {
    return Card(
      child: ExpansionTile(
        initiallyExpanded: expanded,
        onExpansionChanged: onToggle,
        leading: Icon(icon),
        title: Row(
          children: [
            Text(title),
            if (completed)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.check_circle, color: Colors.green, size: 18),
              ),
          ],
        ),
        childrenPadding: const EdgeInsets.all(16),
        children: children,
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Function(String) onChanged,
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }
}
