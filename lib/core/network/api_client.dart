import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env.dart';

class ApiClient {
  static Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) {
    return http.post(
      Uri.parse("${Env.apiBaseUrl}$path"),
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> get(String path, {String? token}) {
    return http.get(
      Uri.parse("${Env.apiBaseUrl}$path"),
      headers: {if (token != null) "Authorization": "Bearer $token"},
    );
  }

  static Future<http.Response> put(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) {
    return http.put(
      Uri.parse("${Env.apiBaseUrl}$path"),
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> delete(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) {
    return http.delete(
      Uri.parse("${Env.apiBaseUrl}$path"),
      headers: {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );
  }
}
