import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'; // Penting agar debugPrint tidak error
import 'package:http/http.dart' as http;
import '../config/api.dart';

class AdminProductService {
  // 1. MENGAMBIL DATA
  static Future<List<dynamic>> getAll() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/admin/products'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Sinkron dengan key 'items' di Laravel
        return data['items'] as List<dynamic>; 
      }
      throw Exception('Gagal muat data');
    } catch (e) {
      debugPrint("Error getAll: $e");
      rethrow;
    }
  }

  // 2. TAMBAH PRODUK
  static Future<bool> addProduct(String name, String price, String stock, File? image) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/products'));
      request.fields['name'] = name;
      request.fields['price'] = price;
      request.fields['stock'] = stock;

      if (image != null) {
        // Menggunakan key 'image' agar sinkron dengan $request->hasFile('image') di Laravel
        request.files.add(await http.MultipartFile.fromPath('image', image.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint("Error addProduct: $e");
      return false;
    }
  }

  // 3. UPDATE PRODUK (Fungsi yang tadinya hilang)
  static Future<bool> updateProduct(String id, String name, String price, String stock, File? image) async {
    try {
      // Laravel memerlukan metode POST dengan _method=PUT untuk update Multipart
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/admin/products/$id'));
      
      request.fields['_method'] = 'PUT'; 
      request.fields['name'] = name;
      request.fields['price'] = price;
      request.fields['stock'] = stock;

      if (image != null) {
        // Konsisten menggunakan key 'image'
        request.files.add(await http.MultipartFile.fromPath('image', image.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Error updateProduct: $e");
      return false;
    }
  }

  // 4. HAPUS PRODUK (Fungsi yang tadinya hilang)
  static Future<bool> delete(dynamic id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/admin/products/$id'),
        headers: {'Accept': 'application/json'},
      );
      // Status 200 berarti berhasil dihapus di server
      return response.statusCode == 200; 
    } catch (e) {
      debugPrint("Error delete: $e");
      return false;
    }
  }
}