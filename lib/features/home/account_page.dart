import 'package:flutter/material.dart';
import '../../core/storage/secure_storage.dart';
import '../auth/presentation/login_page.dart';
import '../orders/orders_page.dart';
import '../account/presentation/profile_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<void> logout(BuildContext context) async {
    await SecureStorage.deleteToken();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: SecureStorage.getToken(),
      builder: (context, snapshot) {
        final isGuest = snapshot.data == null;

        return Padding(
          padding: const EdgeInsets.all(24),
          child:
              isGuest
                  ? _guestContent(context)
                  : _accountContent(context),
        );
      },
    );
  }

  Widget _guestContent(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Mi cuenta",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Inicia sesión para ver tu perfil y tus pedidos.",
          style: TextStyle(color: colors.onSurface.withOpacity(0.6)),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("Iniciar sesión"),
          ),
        ),
      ],
    );
  }

  Widget _accountContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Mi cuenta",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text("Mi perfil"),
          subtitle: const Text("Ver y editar mis datos"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            );
          },
        ),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.receipt_long),
          title: const Text("Mis pedidos"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrdersPage()),
            );
          },
        ),

        const Divider(),

        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text("Cerrar sesión"),
          onTap: () => logout(context),
        ),
      ],
    );
  }
}
