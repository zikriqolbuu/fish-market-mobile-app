import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ClientOrderDetailPage extends StatelessWidget {
  final Map<String, dynamic> order;

  const ClientOrderDetailPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final NumberFormat rupiah = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final List<dynamic> items = order['items'] ?? [];

    return Scaffold(
      // Header Putih Kotak
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Detail Pesanan Saya',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Latar belakang gradasi biru
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 0, 150, 209),
              Color.fromARGB(255, 0, 100, 146),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // DAFTAR PRODUK (Langsung muncul tanpa Info Pelanggan)
                const Text(
                  'Daftar Produk', 
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 18, 
                    color: Colors.white
                  )
                ),
                const SizedBox(height: 12),
                
                ...items.map((item) {
                  // Logika pemanggilan gambar produk
                  String imageUrl = '';
                  final productData = item['product'];
                  if (productData != null && 
                      productData['image_url'] != null && 
                      productData['image_url'].toString().isNotEmpty) {
                    final host = Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000';
                    imageUrl = '$host/storage/products/${productData['image_url']}';
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1F5FE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: imageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => 
                                    const Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              )
                            : const Icon(Icons.set_meal, color: Color(0xFF0288D1)),
                      ),
                      title: Text(
                        productData?['name'] ?? 'Produk Terhapus', 
                        style: const TextStyle(fontWeight: FontWeight.bold)
                      ),
                      subtitle: Text('${item['qty']} x ${rupiah.format(item['price'])}'),
                      trailing: Text(
                        rupiah.format((item['qty'] ?? 0) * (item['price'] ?? 0)),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold, 
                          color: Colors.orange
                        ),
                      ),
                    ),
                  );
                }).toList(),
                
                const SizedBox(height: 24),
                
                // TOTAL PEMBAYARAN
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL BAYAR', 
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                      Text(
                        rupiah.format(order['total'] ?? 0),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900, 
                          fontSize: 20, 
                          color: Color(0xFF006492)
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}