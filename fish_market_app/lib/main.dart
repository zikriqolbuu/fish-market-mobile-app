import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
// import 'pages/admin_dashboard.dart';
import 'pages/client_navbar.dart';
import 'pages/admin_navbar.dart';

void main() {
  // Binding inisialisasi tetap diperlukan jika Anda menggunakan SharedPreferences atau plugin lain nanti
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fish Market',
      
      // ===== PENGATURAN FONT GLOBAL =====
      theme: ThemeData(
        useMaterial3: true,
        // Ini akan merubah semua teks di aplikasi menjadi Poppins
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),

        '/register': (context) => const RegisterPage(),

        '/client': (context) {
          // Menangkap argumen (misal: index tab) yang dikirim saat navigasi
          final args = ModalRoute.of(context)?.settings.arguments as int?;

          // Melemparkan initialIndex ke ClientNavbar
          return ClientNavbar(initialIndex: args ?? 0);
        },

        '/admin': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as int?;
          return AdminNavbar(initialIndex: args ?? 0);
        },
      },
    );
  }
}