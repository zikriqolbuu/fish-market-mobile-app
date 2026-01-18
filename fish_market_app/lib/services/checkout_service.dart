import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../config/api.dart';

class CheckoutService {
  static Future<bool> checkout({
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      if (items.isEmpty) return false;

      final token = await AuthService.getToken();
      if (token == null) {
        print('TOKEN NULL');
        return false;
      }

      final payloadItems = items.map((e) {
        return {
          'product_id': e['id'],
          'qty': e['quantity'],
        };
      }).toList();

      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'items': payloadItems,
        }),
      );

      print('STATUS: ${response.statusCode}');
      print('BODY: ${response.body}');
      print('PAYLOAD: ${jsonEncode(payloadItems)}');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('CHECKOUT ERROR: $e');
      return false;
    }
  }
}
