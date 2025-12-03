import 'package:flutter/material.dart';
import 'package:gozila_user/screen_page/cart_page.dart';
import 'package:gozila_user/models/cart_model.dart';
import 'package:gozila_user/services/api_service.dart';
import 'package:intl/intl.dart';

class MenuDetailPage extends StatefulWidget {
  final Map<String, dynamic> produk;
  final VoidCallback? onCartChanged;

  const MenuDetailPage({
    Key? key,
    required this.produk,
    this.onCartChanged,
  }) : super(key: key);

  @override
  State<MenuDetailPage> createState() => _MenuDetailPageState();
}

class _MenuDetailPageState extends State<MenuDetailPage> {
  int quantity = 1;

  // === ensureDetail: auto-fetch kalau hanya id_produk yang dikirim ===
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _ensureDetail();
  }

  Future<void> _ensureDetail() async {
    final map = Map<String, dynamic>.from(widget.produk);
    final hasFull = map.containsKey('nama_produk') && map.containsKey('harga');

    if (hasFull) {
      setState(() {
        _data = map;
        _loading = false;
      });
      return;
    }

    final id = int.tryParse('${map['id_produk'] ?? 0}') ?? 0;
    if (id <= 0) {
      setState(() {
        _loading = false;
      });
      return;
    }

    final detail = await ApiService.fetchProductDetail(id);
    setState(() {
      _data = detail ?? map;
      _loading = false;
    });
  }
  // === end ensureDetail ===

  String formatCurrency(n) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(n ?? 0);

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // gunakan hasil merge dari ensureDetail
    final produk = _data ?? widget.produk;

    // pakai int aman untuk hitung total (kalau harga string, di-parse)
    final int hargaInt = int.tryParse('${produk['harga'] ?? 0}') ?? 0;
    final int total = hargaInt * quantity;
    final String imageUrl = (produk['gambar_produk'] ?? '').toString();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // AppBar Custom (tetap)
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  offset: Offset(0, 4),
                  blurRadius: 10,
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            child: Row(
              children: [
                IconButton(
                  icon: Image.asset('assets/Back.png', width: 24, height: 24),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'Detail',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          // Gambar produk (tetap)
          Image.network(
            imageUrl,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),

          // Konten Detail (tetap)
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama Produk + Qty
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        (produk['nama_produk'] ?? 'Produk').toString(),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle,
                                color: Colors.orange),
                            onPressed: () {
                              if (quantity > 1) {
                                setState(() => quantity--);
                              }
                            },
                          ),
                          Text(
                            quantity.toString(),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle,
                                color: Colors.orange),
                            onPressed: () {
                              setState(() => quantity++);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Deskripsi
                  Text(
                    (produk['keterangan'] ?? 'Tidak ada deskripsi.').toString(),
                    style: const TextStyle(
                        fontSize: 13, color: Colors.black87, height: 1.5),
                  ),

                  const SizedBox(height: 16),

                  // Waktu Tunggu
                  Row(
                    children: [
                      const Text("Waktu Tunggu",
                          style: TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(width: 16),
                      Image.asset('assets/timer.png', width: 16, height: 16),
                      const SizedBox(width: 6),
                      Text(
                        "${produk['waktu_tunggu'] ?? 0} menit",
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Footer Harga + Tombol (SnackBar tetap)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Total Harga", style: TextStyle(fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(
                      formatCurrency(total),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () async {
                    final int idProduk =
                        int.tryParse('${produk['id_produk'] ?? 0}') ?? 0;
                    final int jumlahPesan = quantity;

                    final success =
                        await ApiService.addToCart(idProduk, jumlahPesan);

                    if (!mounted) return;

                    if (success) {
                      // refresh badge (opsional)
                      widget.onCartChanged?.call();

                      // SnackBar hijau (style dipertahankan)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: const [
                              Icon(Icons.check_circle,
                                  color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Berhasil ditambahkan ke keranjang',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: const Color(0xFF4CAF50),
                          behavior: SnackBarBehavior.floating,
                          margin: const EdgeInsets.only(
                            bottom: 80,
                            left: 16,
                            right: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          duration: const Duration(seconds: 2),
                          elevation: 4,
                        ),
                      );

                      // gunakan harga asli dari map untuk kompatibilitas tipe di cart_model
                      final item = Datum(
                        idKeranjang: 0,
                        idUser: 0,
                        idProduk: idProduk,
                        jumlahPesan: jumlahPesan,
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                        produk: Produk(
                          idProduk: idProduk,
                          namaProduk:
                              (produk['nama_produk'] ?? 'Produk').toString(),
                          gambarProduk:
                              (produk['gambar_produk'] ?? '').toString(),
                          keterangan: (produk['keterangan'] ?? '').toString(),
                          // ⬇⬇ PERBAIKAN DI SINI: kirim nilai asli agar cocok tipe model
                          harga: produk['harga'],
                        ),
                      );

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CartPage(
                            newItem: CartItem(message: '', data: [item]),
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Gagal menambahkan ke keranjang'),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text("Add to cart",
                          style: TextStyle(color: Colors.white)),
                      const SizedBox(width: 8),
                      Image.asset(
                        'assets/shopebag.png',
                        width: 18,
                        height: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
