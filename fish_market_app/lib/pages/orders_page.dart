import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../controllers/client_nav_controller.dart'; 
import 'client_order_detail.dart'; 
import 'dart:convert'; // Tambahkan untuk json decode
import 'package:http/http.dart' as http; // Tambahkan untuk API Suhu
import 'package:intl/intl.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  Future<List<dynamic>>? _ordersFuture;

  final NumberFormat rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadOrders();
    
    // Auto-refresh saat tab diklik (Asumsi tab ke-3 / Index 2)
    ClientNavController.index.addListener(_refreshOnTabChange);
  }

  @override
  void dispose() {
    ClientNavController.index.removeListener(_refreshOnTabChange);
    super.dispose();
  }

  void _refreshOnTabChange() {
    if (ClientNavController.index.value == 2) {
      _loadOrders();
    }
  }

  Future<void> _loadOrders() async {
    if (mounted) {
      setState(() {
        _ordersFuture = OrderService.getOrders();
      });
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'dibayar':
      case 'paid':
        return Colors.green;
      case 'dibatalkan':
      case 'cancelled':
        return Colors.red;
      case 'pesanan':
      case 'created':
        return Colors.orange;
      default:
        return const Color(0xFF4FC3F7);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Pesanan Saya',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        // TAMBAHAN: Menampilkan Suhu di pojok kanan atas (Tanpa Logout)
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
          child: RefreshIndicator(
            onRefresh: _loadOrders,
            color: const Color(0xFF0096D1),
            child: FutureBuilder<List<dynamic>>(
              future: _ordersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                }

                if (snapshot.hasError) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                      const Center(
                        child: Text(
                          'Gagal memuat data.',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  );
                }

                final orders = snapshot.data ?? [];

                if (orders.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                      const Center(
                        child: Text(
                          'Belum ada pesanan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final o = orders[index];
                    final items = o['items'] ?? [];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Text(
                          'Order #${o['id']}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            ...items.take(2).map<Widget>((i) {
                              return Text(
                                '${i['product']['name']} x ${i['qty']}',
                                style: const TextStyle(fontSize: 13),
                              );
                            }).toList(),
                            if (items.length > 2)
                              const Text('...', style: TextStyle(fontSize: 12)),
                            const SizedBox(height: 8),
                            Text(
                              'Total: ${rupiah.format(o['total'])}',
                              style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _statusColor(o['status'].toString()).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            o['status'].toString().toUpperCase(),
                            style: TextStyle(
                              color: _statusColor(o['status'].toString()),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClientOrderDetailPage(order: o),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}