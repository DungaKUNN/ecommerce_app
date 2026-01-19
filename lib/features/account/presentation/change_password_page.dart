import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../profile_controller.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final currentCtrl = TextEditingController();
  final newCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cambiar contraseña")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _passwordField("Contraseña actual", currentCtrl),
            const SizedBox(height: 12),
            _passwordField("Nueva contraseña", newCtrl),
            const SizedBox(height: 12),
            _passwordField("Confirmar contraseña", confirmCtrl),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: loading ? null : _submit,
                child:
                    loading
                        ? const CircularProgressIndicator()
                        : const Text("Actualizar contraseña"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _passwordField(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      obscureText: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _submit() async {
    if (newCtrl.text != confirmCtrl.text) {
      _toast("Las contraseñas no coinciden");
      return;
    }

    setState(() => loading = true);

    try {
      await context.read<ProfileController>().changePassword(
        currentCtrl.text,
        newCtrl.text,
      );

      if (!mounted) return;

      Navigator.pop(context);
      _toast("Contraseña actualizada");
    } catch (e) {
      _toast(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
