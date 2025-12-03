// lib/screen_page/history_order.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:gozila_user/components/bottom_navigation.dart';
import 'package:gozila_user/screen_page/ongoing_order_page.dart';
import 'package:gozila_user/screen_page/page_detailmenu.dart';
import 'package:gozila_user/services/api_service.dart' as api;
import 'package:gozila_user/models/history_model.dart';

class HistoryOrderPage extends StatefulWidget {
  const HistoryOrderPage({super.key});

  @override
  State<HistoryOrderPage> createState() => _HistoryOrderPageState();
}

class _HistoryOrderPageState extends State<HistoryOrderPage> {
  late Future<HistoryModel?> _future;

  @override
  void initState() {
    super.initState();
    _future = api.ApiService.fetchOrderHistoryModel();
  }

  String _rp(num n) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(n);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // AppBar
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
                    color: Colors.black12, offset: Offset(0, 4), blurRadius: 10)
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            child: const Center(
              child: Text('Aktifitas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
          ),

          const SizedBox(height: 12),

          // Tab
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Column(
                  children: [
                    const Text('History',
                        style: TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Container(
                        width: 30,
                        height: 3,
                        decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(10))),
                  ],
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OngoingOrderPage())),
                  child: const Text('Ongoing',
                      style: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // List
          Expanded(
            child: FutureBuilder<HistoryModel?>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                      child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('Gagal memuat history: ${snap.error}',
                        textAlign: TextAlign.center),
                  ));
                }

                final model = snap.data;
                final list = model?.data ?? <Datum>[];

                if (list.isEmpty) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/waiters.jpeg',
                          width: 180, height: 180),
                      const SizedBox(height: 24),
                      const Text('Kami menunggu pesananmu',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text(
                          'Ke taman safari liat berang-berang\nKalau lapar, pesan dari Gozila sekarang',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => BottomNavigationPage())),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 14)),
                        child: const Text('Pesan Sekarang',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  itemCount: list.length,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final d = list[i];
                    final co = d.checkout;

                    final hasItem = d.pesanans.isNotEmpty;
                    final firstProduk =
                        hasItem ? d.pesanans.first.produk : null;
                    final title = hasItem
                        ? (d.pesanans.length > 1
                            ? '${firstProduk!.namaProduk}, dll'
                            : firstProduk!.namaProduk)
                        : 'Pesanan';
                    final imageUrl = api.ApiService.imageUrlFromStorage(
                      hasItem ? firstProduk!.gambarProduk : '',
                    );

                    final labelTime = (co.waktuDisplay.trim().isNotEmpty)
                        ? co.waktuDisplay
                        : DateFormat('d MMMM, HH:mm', 'id_ID')
                            .format(co.tglPemesanan.toLocal());

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text(DateFormat('d MMMM, HH:mm', 'id_ID').format(co.tglPemesanan), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          // Text(
                          //   (co.waktuDisplay.trim().isNotEmpty)
                          //       ? co.waktuDisplay
                          //       : DateFormat('d MMMM, HH:mm', 'id_ID')
                          //           .format(co.tglPemesanan.toLocal()),
                          //   style: const TextStyle(fontSize: 11, color: Colors.grey),
                          // ),
                          Text(labelTime,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey)),

                          const SizedBox(height: 8),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  imageUrl,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Image.asset(
                                      'assets/default.jpg',
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 6),
                                    Text(co.statusPengambilan,
                                        style: const TextStyle(
                                            fontSize: 13, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(_rp(co.totalBayar),
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 6),
                                  // ElevatedButton(
                                  //   onPressed: () async {
                                  //     // 1) Ambil id_produk dari history (jika tersedia)
                                  //     final id = (firstProduk?.idProduk ?? 0);

                                  //     Map<String, dynamic>? detail;
                                  //     if (id > 0) {
                                  //       // loading dialog kecil
                                  //       showDialog(
                                  //         context: context,
                                  //         barrierDismissible: false,
                                  //         builder: (_) => const Center(child: CircularProgressIndicator()),
                                  //       );
                                  //       detail = await api.ApiService.fetchProductDetail(id);
                                  //       if (mounted) Navigator.pop(context); // tutup dialog
                                  //     }

                                  //     // 2) Fallback kalau gagal ambil detail
                                  //     detail ??= {
                                  //       'id_produk'    : id,
                                  //       'nama_produk'  : firstProduk?.namaProduk ?? title,
                                  //       'harga'        : firstProduk?.harga ?? co.totalBayar,
                                  //       'gambar_produk': imageUrl,         // URL penuh
                                  //       'keterangan'   : firstProduk?.keterangan ?? '',
                                  //       'waktu_tunggu' : firstProduk?.waktuTunggu ?? 0,
                                  //     };

                                  //     // 3) Arahkan ke halaman detail (pakai map yang lengkap)
                                  //     if (!mounted) return;
                                  //     Navigator.push(
                                  //       context,
                                  //       MaterialPageRoute(
                                  //         builder: (_) => MenuDetailPage(produk: detail!),
                                  //       ),
                                  //     );
                                  //   },
                                  //   style: ElevatedButton.styleFrom(
                                  //     backgroundColor: Colors.orange,
                                  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                  //     minimumSize: const Size(20, 30),
                                  //     elevation: 0,
                                  //   ),
                                  //   child: const Text('Repeat', style: TextStyle(fontSize: 12, color: Colors.white)),
                                  // ),
//                                   ElevatedButton(
//   onPressed: () async {
//     final id = firstProduk?.idProduk ?? 0;
//     if (id <= 0) return;
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => MenuDetailPage(
//           // cukup id saja; DetailPage akan fetch sendiri
//           produk: {'id_produk': id},
//         ),
//       ),
//     );
//   },
//   style: ElevatedButton.styleFrom(
//     backgroundColor: Colors.orange,
//     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//     minimumSize: const Size(20, 30),
//     elevation: 0,
//   ),
//   child: const Text('Repeat', style: TextStyle(fontSize: 12, color: Colors.white)),
// )
// ElevatedButton(
//   onPressed: () async {
//     final id = firstProduk?.idProduk ?? 0;

//     // Loading kecil
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => const Center(child: CircularProgressIndicator()),
//     );

//     Map<String, dynamic>? detail;
//     if (id > 0) {
//       try { detail = await api.ApiService.fetchProductDetail(id); } catch (_) {}
//     }
//     if (mounted) Navigator.pop(context); // tutup loading

//     // Fallback bila fetch gagal / id=0
//     detail ??= {
//       'id_produk'    : id,
//       'nama_produk'  : firstProduk?.namaProduk ?? title,
//       'harga'        : firstProduk?.harga ?? co.totalBayar,
//       'gambar_produk': api.ApiService.imageUrlFromStorage(firstProduk?.gambarProduk ?? ''),
//       'keterangan'   : firstProduk?.keterangan ?? '',
//       'waktu_tunggu' : firstProduk?.waktuTunggu ?? 0,
//     };

//     if (!mounted) return;
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => MenuDetailPage(produk: detail!)),
//     );
//   },
//   style: ElevatedButton.styleFrom(
//     backgroundColor: Colors.orange,
//     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//     minimumSize: const Size(20, 30),
//     elevation: 0,
//   ),
//   child: const Text('Repeat', style: TextStyle(fontSize: 12, color: Colors.white)),
// )

// ElevatedButton(
//   onPressed: () async {
//     final id = firstProduk?.idProduk ?? 0;
//     if (id <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Produk tidak ditemukan di riwayat')),
//       );
//       return;
//     }

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => MenuDetailPage(
//           produk: {'id_produk': id}, // ➜ biar detail fetch sendiri
//         ),
//       ),
//     );
//   },
//   style: ElevatedButton.styleFrom(
//     backgroundColor: Colors.orange,
//     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//     minimumSize: const Size(20, 30),
//     elevation: 0,
//   ),
//   child: const Text('Repeat', style: TextStyle(fontSize: 12, color: Colors.white)),
// )

                                  ElevatedButton(
                                    onPressed: () async {
                                      final id = firstProduk?.idProduk ?? 0;
                                      if (id <= 0) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Produk tidak ditemukan di riwayat')),
                                        );
                                        return;
                                      }

                                      // loading kecil
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (_) => const Center(
                                            child: CircularProgressIndicator()),
                                      );

                                      Map<String, dynamic>? detail;
                                      try {
                                        detail = await api.ApiService
                                            .fetchProductDetail(
                                                id); // ⬅️ HIT /produk/{id}
                                      } finally {
                                        if (mounted) Navigator.pop(context);
                                      }

                                      if (detail == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Gagal mengambil detail produk')),
                                        );
                                        return;
                                      }

                                      if (!mounted) return;
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => MenuDetailPage(
                                                produk: detail!)),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 6),
                                      minimumSize: const Size(20, 30),
                                      elevation: 0,
                                    ),
                                    child: const Text('Repeat',
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.white)),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
