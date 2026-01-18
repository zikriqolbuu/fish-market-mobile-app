import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/client_nav_controller.dart'; // Import Controller Navigasi
import '../providers/cart_provider.dart';
import '../services/product_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class ClientDashboardPage extends StatefulWidget {
  const ClientDashboardPage({super.key});

  @override
  State<ClientDashboardPage> createState() => _ClientDashboardPageState();
}

class _ClientDashboardPageState extends State<ClientDashboardPage> {
  late Future<List<dynamic>> products;
  final Map<int, int> quantities = {};

  final NumberFormat rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadProducts();

    // 🔥 REFRESH OTOMATIS: DENGARKAN PERUBAHAN TAB
    ClientNavController.index.addListener(_refreshOnTabChange);
  }

  @override
  void dispose() {
    // Hapus listener saat halaman dihancurkan agar tidak memory leak
    ClientNavController.index.removeListener(_refreshOnTabChange);
    super.dispose();
  }

  // Fungsi pengecek: jika tab berubah ke index 0 (Beranda), ambil data baru
  void _refreshOnTabChange() {
    if (ClientNavController.index.value == 0) {
      _loadProducts();
    }
  }

  Future<void> _loadProducts() async {
    if (mounted) {
      setState(() {
        products = ProductService.getAll();
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 2), () {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
          }
        });

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.check_circle, color: Colors.green, size: 60),
              SizedBox(height: 14),
              Text('Berhasil!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Produk ditambahkan ke keranjang', textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Daftar Ikan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FutureBuilder(
              future: http.get(Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=-6.9175&longitude=107.6191&current=temperature_2m')),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Text('--°C', style: TextStyle(color: Colors.white));
                final res = snapshot.data as http.Response;
                final jsonData = json.decode(res.body);
                final temp = jsonData['current']['temperature_2m'].round();
                return Text('$temp°C', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white));
              },
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF0096D1), Color(0xFF006492)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          // TAMBAHAN: RefreshIndicator agar user bisa tarik layar kebawah untuk reload
          child: RefreshIndicator(
            onRefresh: () async {
              _loadProducts();
              await products; // Tunggu data selesai dimuat
            },
            color: const Color(0xFF0096D1),
            backgroundColor: Colors.white,
            child: FutureBuilder<List<dynamic>>(
              future: products,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  // Gunakan ListView agar tetap bisa ditarik kebawah (pull-to-refresh) saat kosong
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 200),
                      Center(child: Text('Belum ada ikan', style: TextStyle(color: Colors.white))),
                    ],
                  );
                }

                final items = snapshot.data!;

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        // Wajib ditambahkan agar Pull-to-refresh aktif
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(14),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final p = items[i];
                          final qty = quantities[p['id']] ?? 0;

                          String imageUrl = '';
                          if (p['image_url'] != null && p['image_url'].toString().isNotEmpty) {
                            final host = Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000';
                            imageUrl = '$host/storage/products/${p['image_url']}';
                          }

                          return Card(
                            elevation: 6,
                            margin: const EdgeInsets.only(bottom: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 72, height: 72,
                                    decoration: BoxDecoration(color: Colors.lightBlue.shade50, borderRadius: BorderRadius.circular(14)),
                                    child: imageUrl.isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(14),
                                            child: Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, color: Colors.grey)),
                                          )
                                        : const Icon(Icons.set_meal, size: 42, color: Color(0xFF0288D1)),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(p['name'], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                                        Text(rupiah.format(p['price']), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFFF9800))),
                                        Text('Stok: ${p['stock']}', style: TextStyle(fontSize: 12, color: p['stock'] > 0 ? Colors.green : Colors.redAccent)),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(color: const Color(0xFFF4F6F8), borderRadius: BorderRadius.circular(24)),
                                    child: Row(
                                      children: [
                                        IconButton(icon: const Icon(Icons.remove), onPressed: qty > 0 ? () => setState(() => quantities[p['id']] = qty - 1) : null),
                                        Text(qty.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        IconButton(icon: const Icon(Icons.add), color: Colors.blue, onPressed: qty < p['stock'] ? () => setState(() => quantities[p['id']] = qty + 1) : null),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                          onPressed: () {
                            bool added = false;
                            for (final entry in quantities.entries) {
                              if (entry.value > 0) {
                                final product = items.firstWhere((e) => e['id'] == entry.key);
                                for (int i = 0; i < entry.value; i++) {
                                  cart.increment({'id': product['id'], 'name': product['name'], 'price': product['price'], 'image_url': product['image_url']});
                                }
                                added = true;
                              }
                            }
                            if (added) {
                              _showSuccessDialog();
                              setState(() => quantities.clear());
                            }
                          },
                          child: const Text('Tambah ke Keranjang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0288D1))),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}