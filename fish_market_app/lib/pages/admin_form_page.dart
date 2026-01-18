import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Tambahkan ini untuk FilteringTextInputFormatter
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart'; // Pastikan intl sudah ada di pubspec.yaml
import '../../services/admin_product_service.dart';

// Helper class untuk format titik ribuan otomatis
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) return newValue;
    double value = double.parse(newValue.text);
    final formatter = NumberFormat.decimalPattern('id');
    String newText = formatter.format(value);
    return newValue.copyWith(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length));
  }
}

class AdminProductFormPage extends StatefulWidget {
  final Map<String, dynamic>? product;
  const AdminProductFormPage({super.key, this.product});

  @override
  State<AdminProductFormPage> createState() => _AdminProductFormPageState();
}

class _AdminProductFormPageState extends State<AdminProductFormPage> {
  final name = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController();
  
  File? _image; 
  final ImagePicker _picker = ImagePicker();
  bool loading = false;

  static const inputBg = Colors.white; 

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      name.text = widget.product!['name'];
      // Format harga awal dengan titik jika sedang edit
      final formatter = NumberFormat.decimalPattern('id');
      price.text = formatter.format(widget.product!['price']);
      stock.text = widget.product!['stock'].toString();
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, 
      );

      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error Image Picker: $e");
    }
  }

  Future<void> save() async {
    final nama = name.text.trim();
    // Hilangkan titik sebelum dikirim ke server/database
    final hargaStr = price.text.replaceAll('.', '').trim();
    final stok = stock.text.trim();

    if (nama.isEmpty || hargaStr.isEmpty || stok.isEmpty) {
      _showMessage('Semua data harus diisi');
      return;
    }

    if (widget.product == null && _image == null) {
      _showMessage('Silakan pilih foto ikan terlebih dahulu');
      return;
    }

    final parsedPrice = int.tryParse(hargaStr);
    final parsedStock = int.tryParse(stok);

    if (parsedPrice == null || parsedStock == null) {
      _showMessage('Harga dan stok harus berupa angka');
      return;
    }

    setState(() => loading = true);

    try {
      bool success;
      if (widget.product == null) {
        success = await AdminProductService.addProduct(nama, hargaStr, stok, _image);
      } else {
        success = await AdminProductService.updateProduct(
            widget.product!['id'].toString(), nama, hargaStr, stok, _image);
      }

      if (!mounted) return;
      
      if (success) {
        Navigator.pop(context, true);
      } else {
        _showMessage('Gagal menyimpan data ke server');
      }
    } catch (e) {
      if (!mounted) return;
      _showMessage('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      // PERBAIKAN: Mengubah warna tulisan label (Nama Ikan, Harga, Stok) menjadi HITAM
      labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500), 
      floatingLabelStyle: const TextStyle(color: Colors.black),
      prefixIcon: Icon(icon, color: const Color(0xFF0096D1)),
      filled: true,
      fillColor: inputBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? oldImageUrl;
    if (widget.product != null && widget.product!['image_url'] != null) {
        final host = Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000';
        oldImageUrl = '$host/storage/products/${widget.product!['image_url']}';
    }

    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        title: Text(widget.product == null ? 'Tambah Ikan' : 'Edit Ikan', 
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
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
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product == null ? 'Tambah Produk Baru' : 'Edit Produk',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 24),

                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: _image != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(_image!, fit: BoxFit.cover),
                            )
                          : (oldImageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.network(
                                    oldImageUrl, 
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.add_a_photo, size: 40, color: Color(0xFF0096D1)),
                                    SizedBox(height: 8),
                                    Text('Pilih Foto Ikan', style: TextStyle(color: Color(0xFF0096D1), fontWeight: FontWeight.w600)),
                                  ],
                                )),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: name,
                  style: const TextStyle(color: Colors.black), 
                  decoration: _inputDecoration('Nama Ikan', Icons.set_meal),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: price,
                  style: const TextStyle(color: Colors.black), 
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    CurrencyInputFormatter() 
                  ],
                  decoration: _inputDecoration('Harga', Icons.attach_money),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: stock,
                  style: const TextStyle(color: Colors.black), 
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Stok', Icons.inventory),
                ),
                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: loading
                      ? const Center(child: CircularProgressIndicator(color: Colors.white))
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white, 
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          onPressed: save,
                          child: Text(
                            widget.product == null ? 'Simpan' : 'Update',
                            style: const TextStyle(
                              fontSize: 16, 
                              fontWeight: FontWeight.bold, 
                              color: Color(0xFF006492) 
                            ),
                          ),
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