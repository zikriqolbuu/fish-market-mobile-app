import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/client_nav_controller.dart';
import '../providers/cart_provider.dart';
import 'client_dashboard.dart';
import 'cart_page.dart';
import 'orders_page.dart';
import 'profile_page.dart';

class ClientNavbar extends StatefulWidget {
  final int? initialIndex;

  const ClientNavbar({super.key, this.initialIndex});

  @override
  State<ClientNavbar> createState() => _ClientNavbarState();
}

class _ClientNavbarState extends State<ClientNavbar> {
  @override
  void initState() {
    super.initState();
    if (widget.initialIndex != null) {
      ClientNavController.index.value = widget.initialIndex!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartQuantity = context.select<CartProvider, int>(
      (p) => p.totalQuantity,
    );

    final navIndex = ClientNavController.index;
    final orderBadge = ClientNavController.orderBadge;

    final List<Widget> pages = const [
      ClientDashboardPage(),
      CartPage(),
      OrdersPage(),
      ProfilePage(),
    ];

    return ValueListenableBuilder<int>(
      valueListenable: navIndex,
      builder: (_, index, __) {
        return Scaffold(
          body: IndexedStack(index: index, children: pages),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: index,
              onTap: (i) {
                navIndex.value = i;

                // ===== HILANGKAN BADGE SAAT TAB PESANAN (INDEX 2) DIBUKA =====
                if (i == 2) {
                  ClientNavController.orderBadge.value = 0;
                }
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: const Color(0xFF00AEFF),
              unselectedItemColor: Colors.grey.shade400,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded),
                  label: 'Beranda',
                ),

                BottomNavigationBarItem(
                  label: 'Keranjang',
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.shopping_cart_rounded),
                      if (cartQuantity > 0)
                        Positioned(
                          right: -6,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.redAccent,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Text(
                              cartQuantity.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // ===== TAB PESANAN DENGAN NOTIFIKASI (BADGE) =====
                BottomNavigationBarItem(
                  label: 'Pesanan',
                  icon: ValueListenableBuilder<int>(
                    valueListenable: orderBadge,
                    builder: (_, badge, __) {
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.receipt_long_rounded),
                          // Notifikasi akan muncul jika nilai orderBadge > 0
                          if (badge > 0)
                            Positioned(
                              right: -6,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.redAccent,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                child: Text(
                                  badge.toString(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),

                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_rounded),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}