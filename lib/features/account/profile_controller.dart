import 'package:flutter/material.dart';
import 'profile_service.dart';
import 'dart:io';

class ProfileController extends ChangeNotifier {
  Map<String, dynamic>? user;
  bool loading = false;
  String? error;

  Future<void> loadProfile() async {
    loading = true;
    notifyListeners();

    try {
      user = await ProfileService.getProfile();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    await ProfileService.updateProfile(data);

    // 🔄 volver a pedir el perfil actualizado
    await loadProfile();
  }

  Future<void> uploadAvatar(File image) async {
    await ProfileService.uploadAvatar(image);
    await loadProfile(); // 🔄 refresca avatar
  }

  Future<void> changePassword(String current, String next) async {
    await ProfileService.changePassword(current, next);
  }

  Future<void> deleteAccount(String password) async {
    await ProfileService.deleteAccount(password);
  }
}
