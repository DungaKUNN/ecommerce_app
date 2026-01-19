import 'package:flutter/material.dart';
import '../data/auth_service.dart';

class ResetPasswordPage extends StatelessWidget {
  final tokenCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  ResetPasswordPage({super.key});

  Future<void> reset(BuildContext context) async {
    await AuthService.resetPassword(
      token: tokenCtrl.text,
      password: passCtrl.text,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nueva contraseña")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: tokenCtrl,
              decoration: const InputDecoration(labelText: "Token"),
            ),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Nueva contraseña"),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => reset(context),
              child: const Text("Cambiar contraseña"),
            ),
          ],
        ),
      ),
    );
  }
}
