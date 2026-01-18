import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class RegisterService {
  static Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      return true;
    }

    final data = jsonDecode(res.body);
    throw Exception(data['message'] ?? 'Registrasi gagal');
  }
}
