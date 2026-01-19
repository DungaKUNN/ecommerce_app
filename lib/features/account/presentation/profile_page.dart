import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'edit_profile_page.dart';
import '../profile_controller.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:ecommerce_app/core/config/env.dart';
import 'change_password_page.dart';
import 'delete_account_page.dart';

String? buildAvatarUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  return "${Env.baseUrl}$path";
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProfileController>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProfileController>();
    final theme = Theme.of(context);

    if (controller.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (controller.error != null) {
      return Scaffold(body: Center(child: Text(controller.error!)));
    }

    final user = controller.user;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("No se pudo cargar el perfil")),
      );
    }

    final avatarUrl = buildAvatarUrl(user["avatar_url"]);
    final fullName =
        "${user["first_name"] ?? ""} ${user["last_name"] ?? ""}".trim();

    return Scaffold(
      appBar: AppBar(title: const Text("Mi perfil")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔝 HEADER
          Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: theme.colorScheme.primary.withOpacity(
                      0.15,
                    ),
                    backgroundImage:
                        avatarUrl != null ? NetworkImage(avatarUrl) : null,
                    child:
                        avatarUrl == null
                            ? Icon(
                              Icons.person,
                              size: 45,
                              color: theme.colorScheme.primary,
                            )
                            : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickAvatar,
                      borderRadius: BorderRadius.circular(20),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: theme.colorScheme.primary,
                        child: const Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                fullName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user["email"] ?? "",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 📦 INFO CARD
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _infoTile(
                  icon: Icons.person_outline,
                  label: "Nombre",
                  value: user["first_name"],
                ),
                _divider(),
                _infoTile(
                  icon: Icons.person_outline,
                  label: "Apellido",
                  value: user["last_name"],
                ),
                _divider(),
                _infoTile(
                  icon: Icons.phone_outlined,
                  label: "Teléfono",
                  value: user["phone"],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ✏️ EDIT BUTTON
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text("Editar perfil"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfilePage(user: user),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          Text(
            "Seguridad",
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text("Cambiar contraseña"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordPage(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    "Eliminar cuenta",
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DeleteAccountPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String label,
    String? value,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value ?? "-"),
    );
  }

  Widget _divider() => const Divider(height: 1);

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await context.read<ProfileController>().uploadAvatar(File(picked.path));

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Avatar actualizado")));
    } catch (e) {
      if (mounted) Navigator.pop(context);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}
