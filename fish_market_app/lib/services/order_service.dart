import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';
import 'auth_service.dart';

class OrderService {
  // Fungsi untuk Admin mengambil SEMUA pesanan
  static Future<List<dynamic>> getAllOrders() async {
    String? token = await AuthService.getToken();

    final response = await http.get(
      // Pastikan endpoint ini sesuai dengan route index() di OrderController Anda
      Uri.parse('$baseUrl/orders'), 
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal mengambil semua data pesanan admin');
    }
  }

  // Fungsi untuk User mengambil pesanan MILIKNYA saja
  static Future<List<dynamic>> getOrders() async {
    String? token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/my-orders'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal mengambil data pesanan user');
    }
  }
}