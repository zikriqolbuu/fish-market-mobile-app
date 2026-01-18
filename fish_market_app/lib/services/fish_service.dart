import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fish.dart';

class FishService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static Future<List<Fish>> fetchFishes() async {
    final response = await http.get(
      Uri.parse('$baseUrl/fishes'),
      headers: {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Fish>.from(
        data.map((item) => Fish.fromJson(item)),
      );
    } else {
      throw Exception('Gagal mengambil data ikan');
    }
  }
}
