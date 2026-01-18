import 'package:flutter/material.dart';

class CartProvider extends ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  int get totalQuantity =>
      _items.fold(0, (sum, e) => sum + (e['quantity'] as int));

  int get subtotal =>
      _items.fold(0, (sum, e) => sum + (e['price'] * e['quantity']) as int);

  void increment(Map<String, dynamic> product) {
    final index = _items.indexWhere((e) => e['id'] == product['id']);

    if (index >= 0) {
      _items[index]['quantity'] += 1;
    } else {
      // PERBAIKAN: Wajib simpan image_url agar halaman Keranjang bisa memuat foto
      _items.add({
        'id': product['id'],
        'name': product['name'],
        'price': product['price'],
        'image_url': product['image_url'], // TAMBAHKAN BARIS INI
        'quantity': 1,
      });
    }

    notifyListeners(); 
  }

  void decrement(int productId) {
    final index = _items.indexWhere((e) => e['id'] == productId);
    if (index == -1) return;

    if (_items[index]['quantity'] > 1) {
      _items[index]['quantity'] -= 1;
    } else {
      _items.removeAt(index);
    }

    notifyListeners(); 
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}