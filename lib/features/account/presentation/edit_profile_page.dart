import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../profile_controller.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController nameCtrl;
  late TextEditingController lastNameCtrl;
  late TextEditingController phoneCtrl;

  bool saving = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.user["first_name"]);
    lastNameCtrl = TextEditingController(text: widget.user["last_name"]);
    phoneCtrl = TextEditingController(text: widget.user["phone"]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar perfil")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input(controller: nameCtrl, label: "Nombre", icon: Icons.person),
            const SizedBox(height: 12),
            _input(
              controller: lastNameCtrl,
              label: "Apellido",
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            _input(
              controller: phoneCtrl,
              label: "Teléfono",
              icon: Icons.phone,
              keyboard: TextInputType.phone,
            ),
            const Spacer(),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saving ? null : _saveProfile,
                child:
                    saving
                        ? const CircularProgressIndicator()
                        : const Text("Guardar cambios"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (nameCtrl.text.isEmpty || lastNameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    setState(() => saving = true);

    try {
      await context.read<ProfileController>().updateProfile({
        "first_name": nameCtrl.text.trim(),
        "last_name": lastNameCtrl.text.trim(),
        "phone": phoneCtrl.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Perfil actualizado correctamente")),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
