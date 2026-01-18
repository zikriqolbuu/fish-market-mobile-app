import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class ProductService {
  static Future<List<dynamic>> getAll() async {
    final res = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: {'Accept': 'application/json'},
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body)['items'];
    } else {
      throw Exception('Gagal load produk');
    }
  }
}
