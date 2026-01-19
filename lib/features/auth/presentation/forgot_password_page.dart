import 'package:flutter/material.dart';
import '../data/auth_service.dart';

class ForgotPasswordPage extends StatelessWidget {
  final emailCtrl = TextEditingController();

  ForgotPasswordPage({super.key});

  Future<void> send(BuildContext context) async {
    await AuthService.forgotPassword(emailCtrl.text.trim());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Revisa tu correo (simulado)")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Restablecer contraseña")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(
                labelText: "Correo electrónico",
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => send(context),
              child: const Text("Enviar"),
            ),
          ],
        ),
      ),
    );
  }
}
