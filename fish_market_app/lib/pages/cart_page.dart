import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/client_nav_controller.dart';
import '../providers/cart_provider.dart';
import '../services/checkout_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final NumberFormat rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  void _showCheckoutSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(seconds: 2), () {
          if (Navigator.canPop(context)) {
            Navigator.of(context).pop();
            // 🔥 OTOMATIS PINDAH KE TAB BERANDA (INDEX 0)
            ClientNavController.index.value = 0;
          }
        });

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.check_circle, color: Colors.green, size: 60),
              SizedBox(height: 14),
              Text('Berhasil!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Pesanan berhasil dibuat', textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Keranjang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: FutureBuilder(
                future: http.get(Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=-6.9175&longitude=107.6191&current=temperature_2m')),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Text('--°C', style: TextStyle(color: Colors.white));
                  final res = snapshot.data as http.Response;
                  final jsonData = json.decode(res.body);
                  final temp = jsonData['current']['temperature_2m'].round();
                  return Text(
                    '$temp°C', 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF0096D1), Color(0xFF006492)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              setState(() {});
              await Future.delayed(const Duration(milliseconds: 500));
            },
            color: const Color(0xFF0096D1),
            backgroundColor: Colors.white,
            child: cart.items.isEmpty
                ? ListView( 
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.35),
                      const Center(child: Text('Keranjang masih kosong', style: TextStyle(color: Colors.white, fontSize: 16))),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(8),
                          itemCount: cart.items.length,
                          itemBuilder: (context, index) {
                            final e = cart.items[index];
                            String imageUrl = '';
                            if (e['image_url'] != null && e['image_url'].toString().isNotEmpty) {
                              final host = Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000';
                              imageUrl = '$host/storage/products/${e['image_url']}';
                            }

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              child: ListTile(
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: imageUrl.isNotEmpty
                                      ? Image.network(imageUrl, width: 50, height: 50, fit: BoxFit.cover, 
                                          errorBuilder: (c, e, s) => const Icon(Icons.broken_image, color: Colors.grey))
                                      : const Icon(Icons.set_meal, color: Colors.blue),
                                ),
                                title: Text(e['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(rupiah.format(e['price'])),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red), onPressed: () => cart.decrement(e['id'])),
                                    Text('${e['quantity']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                    IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.blue), onPressed: () => cart.increment(e)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Bayar', style: TextStyle(color: Colors.grey)),
                                Text(rupiah.format(cart.subtotal), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF006492), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                                onPressed: () async {
                                  final success = await CheckoutService.checkout(items: List<Map<String, dynamic>>.from(cart.items));
                                  if (success) {
                                    // 1. TAMBAHKAN NOTIFIKASI KE TAB PESANAN (BADGE)
                                    ClientNavController.orderBadge.value += 1;
                                    
                                    // 2. BERSIHKAN KERANJANG
                                    context.read<CartProvider>().clear();
                                    
                                    // 3. TAMPILKAN DIALOG SUKSES
                                    _showCheckoutSuccessDialog();
                                  }
                                },
                                child: const Text('Checkout Sekarang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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