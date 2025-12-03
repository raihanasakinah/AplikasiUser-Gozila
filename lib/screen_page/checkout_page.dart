// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import 'package:gozila_user/models/checkout_model.dart';
// import 'package:gozila_user/models/outlet_model.dart';
// // import 'package:gozila_user/screen_page/payment_page.dart';
// import 'package:gozila_user/screen_page/pembayaran.dart';

// import 'package:gozila_user/screen_page/voucher_page.dart';
// import 'package:gozila_user/services/api_service.dart';

// class CheckoutPage extends StatefulWidget {
//   const CheckoutPage({super.key});
//   @override
//   State<CheckoutPage> createState() => _CheckoutPageState();
// }

// class _CheckoutPageState extends State<CheckoutPage> {
//   String selectedMethod = 'Pickup';

//   // voucher terpilih
//   int? _voucherId;
//   String? _voucherName;        // "Promo HUT RI Diskon 20%"
//   String? _voucherDiskonRaw;   // "20" atau "7000"
//   String? _voucherMinBelanja;  // string angka

//   CheckoutModel? _checkout;
//   OutletModel? _outlets;
//   bool _loading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadAll();
//   }

//   Future<void> _loadAll() async {
//     setState(() => _loading = true);
//     try {
//       final c = await ApiService.getCheckout();
//       final o = await ApiService.getOutlets();
//       if (!mounted) return;
//       setState(() {
//         _checkout = c;
//         _outlets = o;
//       });
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }

//   String _rp(num n) =>
//       NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(n);

//   int _subtotal() {
//     if (_checkout == null) return 0;
//     int total = 0;
//     for (final p in _checkout!.data.pesanan) {
//       final harga = (double.tryParse(p.produk.harga) ?? 0).toInt();
//       total += harga * p.jumlahPesan;
//     }
//     return total;
//   }

//   int _grandTotal() {
//     final sub = _subtotal();
//     if (_voucherDiskonRaw == null) return sub;

//     final minBel = double.tryParse(_voucherMinBelanja ?? '0') ?? 0;
//     if (sub < minBel) return sub;

//     final diskon = double.tryParse(_voucherDiskonRaw!) ?? 0;
//     double after = sub.toDouble();

//     if (diskon <= 100) {
//       after = sub - (sub * (diskon / 100));
//     } else {
//       after = sub - diskon;
//     }
//     if (after < 0) after = 0;
//     return after.round();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final waitMin = _checkout?.data.waktuEstimasiAwal;
//     final waitMax = _checkout?.data.waktuEstimasiPalingLama;

//     final selectedOutletId = _outlets?.selectedOutletId;
//     final selectedOutlet = _outlets?.outlets
//         .where((o) => o.idOutlet == selectedOutletId)
//         .cast<Outlet?>()
//         .firstOrNull;

//     return Scaffold(
//       backgroundColor: const Color(0xffFAFAFA),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Column(
//               children: [
//                 // AppBar
//                 Container(
//                   width: double.infinity,
//                   decoration: const BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.only(
//                       bottomLeft: Radius.circular(24),
//                       bottomRight: Radius.circular(24),
//                     ),
//                     boxShadow: [BoxShadow(color: Colors.black12, offset: Offset(0, 4), blurRadius: 10)],
//                   ),
//                   padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
//                   child: Row(
//                     children: [
//                       IconButton(
//                         icon: Image.asset('assets/Back.png', width: 24, height: 24),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                       const Expanded(
//                         child: Center(child: Text('Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
//                       ),
//                       const SizedBox(width: 48),
//                     ],
//                   ),
//                 ),

//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         // Toggle
//                         Center(
//                           child: Container(
//                             decoration: BoxDecoration(color: const Color(0xffD9D9D9), borderRadius: BorderRadius.circular(40)),
//                             padding: const EdgeInsets.all(4),
//                             child: Row(mainAxisSize: MainAxisSize.min, children: [
//                               _buildToggleButton('Pickup', 'assets/pickup.png'),
//                               const SizedBox(width: 8),
//                               _buildToggleButton('Delivery', 'assets/delivery.png'),
//                             ]),
//                           ),
//                         ),
//                         const SizedBox(height: 24),

//                         // Outlet
//                         Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//                                 Expanded(
//                                   child: Row(
//                                     children: [
//                                       Expanded(
//                                         child: Text(
//                                           selectedOutlet?.namaOutlet ?? 'Outlet',
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//                                         ),
//                                       ),
//                                       if (selectedOutlet != null) ...[
//                                         const SizedBox(width: 8),
//                                         _statusChip(selectedOutlet.status),
//                                       ],
//                                     ],
//                                   ),
//                                 ),
//                                 IconButton(
//                                   onPressed: _showOutletPicker,
//                                   icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
//                                 ),
//                               ]),
//                               const SizedBox(height: 4),
//                               Text(
//                                 selectedOutlet?.alamatOutlet ?? '-',
//                                 style: const TextStyle(color: Color(0xFFB4B4B4), fontSize: 12.5, height: 1.4),
//                               ),
//                               const Padding(
//                                 padding: EdgeInsets.symmetric(vertical: 12),
//                                 child: Divider(color: Color(0xFFEAEAEA), thickness: 1),
//                               ),
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Container(
//                                     padding: const EdgeInsets.all(8),
//                                     decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xffF7941D)),
//                                     child: Image.asset('assets/waiting.png', width: 16, height: 16, color: Colors.white),
//                                   ),
//                                   const SizedBox(width: 12),
//                                   Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text.rich(TextSpan(children: [
//                                         const TextSpan(text: "Waktu Tunggu ", style: TextStyle(color: Colors.black, fontSize: 13)),
//                                         TextSpan(
//                                           text: (waitMin != null && waitMax != null) ? '$waitMin–$waitMax' : '-',
//                                           style: const TextStyle(color: Colors.orange, fontSize: 13),
//                                         ),
//                                         const TextSpan(text: " menit", style: TextStyle(color: Colors.black, fontSize: 13)),
//                                       ])),
//                                       const SizedBox(height: 4),
//                                       const Text("Ambil di tempat", style: TextStyle(color: Colors.grey, fontSize: 12)),
//                                     ],
//                                   )
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),

//                         const SizedBox(height: 16),

//                         // Order
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text("Order", style: TextStyle(fontWeight: FontWeight.bold)),
//                               const SizedBox(height: 12),
//                               for (final item in _checkout?.data.pesanan ?? []) ...[
//                                 _buildOrderItem(item),
//                                 const SizedBox(height: 12),
//                               ],
//                             ],
//                           ),
//                         ),

//                         const SizedBox(height: 16),

//                         // Voucher
//                         _voucherSection(),

//                         const SizedBox(height: 16),

//                         // Subtotal & Payment
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
//                           ),
//                           child: Column(
//                             children: [
//                               _rowKV('Subtotal', _rp(_subtotal())),
//                               if (_voucherId != null)
//                                 _rowKV('Potongan', '- ${_rp((_subtotal() - _grandTotal()).clamp(0, _subtotal()))}'),
//                               const SizedBox(height: 8),
//                               const Divider(height: 1),
//                               const SizedBox(height: 8),
//                               _rowKV('Total', _rp(_grandTotal()), isBold: true),
//                               const SizedBox(height: 12),
// //                               Align(
// //   alignment: Alignment.centerRight,
// //   child: ElevatedButton(
// //     onPressed: (_checkout == null)
// //         ? null
// //         : () {
// //             final int? idCheckout = _checkout?.data.checkout.idCheckout;
// //             if (idCheckout == null) {
// //               ScaffoldMessenger.of(context).showSnackBar(
// //                 const SnackBar(content: Text('ID checkout tidak ditemukan')),
// //               );
// //               return;
// //             }
// //             Navigator.push(
// //               context,
// //               MaterialPageRoute(
// //                 builder: (_) => PaymentPage(
// //                   totalAmount: _grandTotal(),
// //                   idCheckout: idCheckout, // <-- dikirim
// //                 ),
// //               ),
// //             );
// //           },
// //     style: ElevatedButton.styleFrom(
// //       backgroundColor: Colors.orange,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
// //       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
// //     ),
// //     child: const Text("Select Payment", style: TextStyle(color: Colors.white)),
// //   ),
// // ),
// Align(
//   alignment: Alignment.centerRight,
//   child: ElevatedButton(
//     onPressed: (_checkout == null)
//         ? null
//         : () async {
//             final int? idCheckout = _checkout?.data.checkout.idCheckout;
//             if (idCheckout == null) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text('ID checkout tidak ditemukan')),
//               );
//               return;
//             }

//             try {
//               // 1) Panggil server kamu untuk buat transaksi & ambil snap_token
//               final res = await ApiService.createMidtransTransaction(
//                 totalAmount: _grandTotal(),
//                 idCheckout: idCheckout,
//               );
//               // Pastikan field sesuai response server-mu
//               final snapToken = res['snap_token'] as String?;
//               final orderId   = res['order_id']?.toString();

//               if (snapToken == null || orderId == null) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Gagal ambil Snap Token')),
//                 );
//                 return;
//               }

//               // 2) Buka halaman Snap
//               if (!mounted) return;
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => SnapMidtransPage(
//                     snapToken: snapToken,
//                     orderId: orderId,
//                   ),
//                 ),
//               );
//             } catch (e) {
//               if (!mounted) return;
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text('Error: $e')),
//               );
//             }
//           },
//     style: ElevatedButton.styleFrom(
//       backgroundColor: Colors.orange,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//     ),
//     child: const Text("Select Payment", style: TextStyle(color: Colors.white)),
//   ),
// )

//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               ],
//             ),
//     );
//   }

//   Widget _rowKV(String k, String v, {bool isBold = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(k, style: const TextStyle(color: Colors.grey)),
//         Text(v, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500)),
//       ],
//     );
//   }

//   Widget _buildOrderItem(Pesanan item) {
//     final harga = (double.tryParse(item.produk.harga) ?? 0).toInt();
//     return Row(
//       children: [
//         ClipOval(
//           child: Image.network(
//             'http://10.0.2.2:8000/storage/produk/${item.produk.gambarProduk}',
//             width: 40, height: 40, fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => Image.asset('assets/default.jpg', width: 40, height: 40, fit: BoxFit.cover),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(item.produk.namaProduk, style: const TextStyle(fontWeight: FontWeight.w600)),
//               Text(item.produk.keterangan, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//               const SizedBox(height: 4),
//               Text(_rp(harga), style: const TextStyle(fontSize: 13)),
//             ],
//           ),
//         ),
//         Text('x${item.jumlahPesan}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
//       ],
//     );
//   }

//   Widget _voucherSection() {
//     final sub = _subtotal();
//     final meetsMin = sub >= (double.tryParse(_voucherMinBelanja ?? '0') ?? 0);

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(children: [
//             Image.asset('assets/voucher.png', width: 20, height: 20),
//             const SizedBox(width: 10),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text("Voucher", style: TextStyle(fontSize: 13)),
//                 if (_voucherName != null)
//                   Text(
//                     _voucherName!,
//                     style: TextStyle(fontSize: 12, color: meetsMin ? Colors.grey : Colors.orange),
//                   ),
//                 if (_voucherName != null && !meetsMin)
//                   Text('Belanja minimal ${_rp(double.tryParse(_voucherMinBelanja ?? "0") ?? 0)}',
//                       style: const TextStyle(fontSize: 11, color: Colors.orange)),
//               ],
//             ),
//           ]),
//           ElevatedButton(
//             onPressed: () async {
//               // === INI BAGIAN YANG KAMU TANYA: taruh di sini ===
//               final result = await Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => VoucherPage(
//                     totalBelanja: _subtotal(),
//                     appliedPromoId: _checkout?.data.checkout.idPromo, // sesuaikan path modelmu
//                   ),
//                 ),
//               );

//               if (!mounted) return;

//               if (result is Map && result['removed'] == true) {
//                 // voucher dihapus
//                 setState(() {
//                   _voucherId = null;
//                   _voucherName = null;
//                   _voucherDiskonRaw = null;
//                   _voucherMinBelanja = null;
//                 });
//                 await _loadAll(); // refresh subtotal/potongan dari server (jika perlu)
//               } else if (result is Map && result['id'] != null) {
//                 // voucher diterapkan / diganti
//                 setState(() {
//                   _voucherId = result['id'] as int?;
//                   _voucherName = result['name'] as String?;
//                   _voucherDiskonRaw = result['diskon'] as String?;
//                   _voucherMinBelanja = result['minBelanja'] as String?;
//                 });
//                 await _loadAll();
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.orange,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//             ),
//             child: Text(_voucherName == null ? "Select Voucher" : "Ganti Voucher",
//                 style: const TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showOutletPicker() {
//     if (_outlets == null) return;

//     final list = _outlets!.outlets;
//     int selectedId = _outlets!.selectedOutletId;

//     showGeneralDialog(
//       context: context,
//       barrierDismissible: true,
//       barrierLabel: 'Outlet Picker',
//       barrierColor: Colors.black54,
//       transitionDuration: const Duration(milliseconds: 220),
//       pageBuilder: (_, __, ___) {
//         return Center(
//           child: Material(
//             color: Colors.transparent,
//             child: Dialog(
//               insetPadding: const EdgeInsets.symmetric(horizontal: 24),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//               child: StatefulBuilder(builder: (ctx, setModalState) {
//                 Future<void> apply(int val) async {
//                   final ok = await ApiService.updateSelectedOutlet(val);
//                   if (!mounted) return;
//                   if (ok) {
//                     setModalState(() => selectedId = val);
//                     setState(() {
//                       _outlets = OutletModel(
//                         message: _outlets!.message,
//                         selectedOutletId: val,
//                         outlets: list,
//                       );
//                     });
//                     Navigator.pop(context);
//                   }
//                 }

//                 return Container(
//                   constraints: const BoxConstraints(maxHeight: 420),
//                   padding: const EdgeInsets.all(16),
//                   child: ListView.separated(
//                     itemCount: list.length,
//                     separatorBuilder: (_, __) => const Divider(),
//                     itemBuilder: (_, i) {
//                       final o = list[i];
//                       final disabled = !o.isActive;

//                       return InkWell(
//                         onTap: disabled ? null : () => apply(o.idOutlet),
//                         child: Opacity(
//                           opacity: disabled ? 0.45 : 1.0,
//                           child: Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Row(
//                                       children: [
//                                         Expanded(
//                                           child: Text(
//                                             o.namaOutlet,
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                             style: const TextStyle(fontWeight: FontWeight.bold),
//                                           ),
//                                         ),
//                                         const SizedBox(width: 8),
//                                         _statusChip(o.status),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(o.alamatOutlet, style: const TextStyle(color: Colors.grey, fontSize: 13)),
//                                   ],
//                                 ),
//                               ),
//                               Radio<int>(
//                                 value: o.idOutlet,
//                                 groupValue: selectedId,
//                                 onChanged: disabled ? null : (v) => apply(v!),
//                                 activeColor: Colors.orange,
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 );
//               }),
//             ),
//           ),
//         );
//       },
//       transitionBuilder: (_, a, __, child) {
//         final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
//         return FadeTransition(
//           opacity: curved,
//           child: ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved), child: child),
//         );
//       },
//     );
//   }

//   Widget _buildToggleButton(String label, String iconPath) {
//     final bool isSelected = selectedMethod == label;
//     return GestureDetector(
//       onTap: () async {
//         if (label == 'Delivery') {
//           await _showDeliveryComingSoonDialog();
//           return;
//         }
//         setState(() => selectedMethod = label);
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         decoration: BoxDecoration(color: isSelected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(40)),
//         child: Row(
//           children: [
//             Image.asset(iconPath, width: 16, height: 16, color: isSelected ? Colors.black : Colors.grey),
//             const SizedBox(width: 6),
//             Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isSelected ? Colors.black : Colors.grey)),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _showDeliveryComingSoonDialog() async {
//     await showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (context) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 24),
//         child: Stack(
//           clipBehavior: Clip.none,
//           alignment: Alignment.topCenter,
//           children: [
//             Container(
//               margin: const EdgeInsets.only(top: 80),
//               padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
//               decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [
//                 BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
//               ]),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Text('Uppss..', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18), textAlign: TextAlign.center),
//                   const SizedBox(height: 8),
//                   const Text('Saat ini fitur masih dalam pengembangan.\nTerimakasih!',
//                       style: TextStyle(fontSize: 13, color: Colors.grey), textAlign: TextAlign.center),
//                   const SizedBox(height: 20),
//                   SizedBox(
//                     width: double.infinity,
//                     child: TextButton(
//                       style: TextButton.styleFrom(
//                         backgroundColor: Colors.orange,
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
//                       ),
//                       onPressed: () => Navigator.pop(context),
//                       child: const Text('Mengerti', style: TextStyle(color: Colors.white)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Positioned(
//               top: 0,
//               child: SizedBox(height: 160, width: 160, child: Image.asset('assets/coming_soon.gif', fit: BoxFit.cover)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _statusChip(String status) {
//     final buka = status.toLowerCase() == 'buka';
//     final bg = buka ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);
//     final fg = buka ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
//       child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
//     );
//   }
// }

// // helper .firstOrNull
// extension _FirstOrNull<E> on Iterable<E> {
//   E? get firstOrNull => isEmpty ? null : first;
// }

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:gozila_user/models/checkout_model.dart';
import 'package:gozila_user/models/outlet_model.dart';
import 'package:gozila_user/screen_page/pembayaran.dart';
import 'package:gozila_user/screen_page/voucher_page.dart';
import 'package:gozila_user/services/api_service.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String selectedMethod = 'Pickup';

  // voucher terpilih
  int? _voucherId;
  String? _voucherName;        // "Promo HUT RI Diskon 20%"
  String? _voucherDiskonRaw;   // "20" atau "7000"
  String? _voucherMinBelanja;  // string angka

  CheckoutModel? _checkout;
  OutletModel? _outlets;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final c = await ApiService.getCheckout();
      final o = await ApiService.getOutlets();
      if (!mounted) return;
      setState(() {
        _checkout = c;
        _outlets = o;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _rp(num n) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(n);

  int _subtotal() {
    if (_checkout == null) return 0;
    int total = 0;
    for (final p in _checkout!.data.pesanan) {
      final harga = (double.tryParse(p.produk.harga) ?? 0).toInt();
      total += harga * p.jumlahPesan;
    }
    return total;
  }

  int _grandTotal() {
    final sub = _subtotal();
    if (_voucherDiskonRaw == null) return sub;

    final minBel = double.tryParse(_voucherMinBelanja ?? '0') ?? 0;
    if (sub < minBel) return sub;

    final diskon = double.tryParse(_voucherDiskonRaw!) ?? 0;
    double after = sub.toDouble();

    if (diskon <= 100) {
      after = sub - (sub * (diskon / 100));
    } else {
      after = sub - diskon;
    }
    if (after < 0) after = 0;
    return after.round();
  }

  @override
  Widget build(BuildContext context) {
    final waitMin = _checkout?.data.waktuEstimasiAwal;
    final waitMax = _checkout?.data.waktuEstimasiPalingLama;

    final selectedOutletId = _outlets?.selectedOutletId;
    final selectedOutlet = _outlets?.outlets
        .where((o) => o.idOutlet == selectedOutletId)
        .cast<Outlet?>()
        .firstOrNull;

    return Scaffold(
      backgroundColor: const Color(0xffFAFAFA),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
                    boxShadow: [BoxShadow(color: Colors.black12, offset: Offset(0, 4), blurRadius: 10)],
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Image.asset('assets/Back.png', width: 24, height: 24),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Center(child: Text('Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Toggle
                        Center(
                          child: Container(
                            decoration: BoxDecoration(color: const Color(0xffD9D9D9), borderRadius: BorderRadius.circular(40)),
                            padding: const EdgeInsets.all(4),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              _buildToggleButton('Pickup', 'assets/pickup.png'),
                              const SizedBox(width: 8),
                              _buildToggleButton('Delivery', 'assets/delivery.png'),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Outlet
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _titleWithChip(
                                      selectedOutlet?.namaOutlet ?? 'Outlet',
                                      selectedOutlet?.status ?? '',
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _showOutletPicker,
                                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                selectedOutlet?.alamatOutlet ?? '-',
                                style: const TextStyle(color: Color(0xFFB4B4B4), fontSize: 12.5, height: 1.4),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(color: Color(0xFFEAEAEA), thickness: 1),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xffF7941D)),
                                    child: Image.asset('assets/waiting.png', width: 16, height: 16, color: Colors.white),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text.rich(TextSpan(children: [
                                        const TextSpan(text: "Waktu Tunggu ", style: TextStyle(color: Colors.black, fontSize: 13)),
                                        TextSpan(
                                          text: (waitMin != null && waitMax != null) ? '$waitMin–$waitMax' : '-',
                                          style: const TextStyle(color: Colors.orange, fontSize: 13),
                                        ),
                                        const TextSpan(text: " menit", style: TextStyle(color: Colors.black, fontSize: 13)),
                                      ])),
                                      const SizedBox(height: 4),
                                      const Text("Ambil di tempat", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Order
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Order", style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              for (final item in _checkout?.data.pesanan ?? []) ...[
                                _buildOrderItem(item),
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Voucher
                        _voucherSection(),

                        const SizedBox(height: 16),

                        // Subtotal & Payment
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
                          ),
                          child: Column(
                            children: [
                              _rowKV('Subtotal', _rp(_subtotal())),
                              if (_voucherId != null)
                                _rowKV('Potongan', '- ${_rp((_subtotal() - _grandTotal()).clamp(0, _subtotal()))}'),
                              const SizedBox(height: 8),
                              const Divider(height: 1),
                              const SizedBox(height: 8),
                              _rowKV('Total', _rp(_grandTotal()), isBold: true),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  onPressed: (_checkout == null)
                                      ? null
                                      : () async {
                                          final int? idCheckout = _checkout?.data.checkout.idCheckout;
                                          if (idCheckout == null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('ID checkout tidak ditemukan')),
                                            );
                                            return;
                                          }

                                          try {
                                            final res = await ApiService.createMidtransTransaction(
                                              totalAmount: _grandTotal(),
                                              idCheckout: idCheckout,
                                            );
                                            final snapToken = res['snap_token'] as String?;
                                            final orderId   = res['order_id']?.toString();

                                            if (snapToken == null || orderId == null) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Gagal ambil Snap Token')),
                                              );
                                              return;
                                            }

                                            if (!mounted) return;
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => SnapMidtransPage(
                                                  snapToken: snapToken,
                                                  orderId: orderId,
                                                ),
                                              ),
                                            );
                                          } catch (e) {
                                            if (!mounted) return;
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Error: $e')),
                                            );
                                          }
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                  ),
                                  child: const Text("Select Payment", style: TextStyle(color: Colors.white)),
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
    );
  }

  /// Judul outlet + chip status dalam satu baris
  Widget _titleWithChip(String name, String status) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        if (status.isNotEmpty) ...[
          const SizedBox(width: 8),
          _statusChip(status),
        ],
      ],
    );
  }

  Widget _rowKV(String k, String v, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: const TextStyle(color: Colors.grey)),
        Text(v, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500)),
      ],
    );
  }

  Widget _buildOrderItem(Pesanan item) {
    final harga = (double.tryParse(item.produk.harga) ?? 0).toInt();
    return Row(
      children: [
        ClipOval(
          child: Image.network(
            'http://10.0.2.2:8000/storage/produk/${item.produk.gambarProduk}',
            width: 40, height: 40, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Image.asset('assets/default.jpg', width: 40, height: 40, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.produk.namaProduk, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(item.produk.keterangan, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(_rp(harga), style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
        Text('x${item.jumlahPesan}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _voucherSection() {
    final sub = _subtotal();
    final meetsMin = sub >= (double.tryParse(_voucherMinBelanja ?? '0') ?? 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(blurRadius: 8, offset: const Offset(0, 2), color: Colors.black.withOpacity(0.05))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Image.asset('assets/voucher.png', width: 20, height: 20),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Voucher", style: TextStyle(fontSize: 13)),
                if (_voucherName != null)
                  Text(
                    _voucherName!,
                    style: TextStyle(fontSize: 12, color: meetsMin ? Colors.grey : Colors.orange),
                  ),
                if (_voucherName != null && !meetsMin)
                  Text('Belanja minimal ${_rp(double.tryParse(_voucherMinBelanja ?? "0") ?? 0)}',
                      style: const TextStyle(fontSize: 11, color: Colors.orange)),
              ],
            ),
          ]),
          ElevatedButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VoucherPage(
                    totalBelanja: _subtotal(),
                    appliedPromoId: _checkout?.data.checkout.idPromo,
                  ),
                ),
              );

              if (!mounted) return;

              if (result is Map && result['removed'] == true) {
                setState(() {
                  _voucherId = null;
                  _voucherName = null;
                  _voucherDiskonRaw = null;
                  _voucherMinBelanja = null;
                });
                await _loadAll();
              } else if (result is Map && result['id'] != null) {
                setState(() {
                  _voucherId = result['id'] as int?;
                  _voucherName = result['name'] as String?;
                  _voucherDiskonRaw = result['diskon'] as String?;
                  _voucherMinBelanja = result['minBelanja'] as String?;
                });
                await _loadAll();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: Text(_voucherName == null ? "Select Voucher" : "Ganti Voucher",
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // void _showOutletPicker() {
  //   if (_outlets == null) return;

  //   final list = _outlets!.outlets;
  //   int selectedId = _outlets!.selectedOutletId;

  //   showGeneralDialog(
  //     context: context,
  //     barrierDismissible: true,
  //     barrierLabel: 'Outlet Picker',
  //     barrierColor: Colors.black54,
  //     transitionDuration: const Duration(milliseconds: 220),
  //     pageBuilder: (_, __, ___) {
  //       return Center(
  //         child: Material(
  //           color: Colors.transparent,
  //           child: Dialog(
  //             insetPadding: const EdgeInsets.symmetric(horizontal: 24),
  //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  //             child: StatefulBuilder(builder: (ctx, setModalState) {
  //               Future<void> apply(int val) async {
  //                 final ok = await ApiService.updateSelectedOutlet(val);
  //                 if (!mounted) return;
  //                 if (ok) {
  //                   setModalState(() => selectedId = val);
  //                   setState(() {
  //                     _outlets = OutletModel(
  //                       message: _outlets!.message,
  //                       selectedOutletId: val,
  //                       outlets: list,
  //                     );
  //                   });
  //                   Navigator.pop(context);
  //                 }
  //               }

  //               return Container(
  //                 constraints: const BoxConstraints(maxHeight: 420),
  //                 padding: const EdgeInsets.all(16),
  //                 child: ListView.separated(
  //                   itemCount: list.length,
  //                   separatorBuilder: (_, __) => const Divider(),
  //                   itemBuilder: (_, i) {
  //                     final o = list[i];
  //                     final disabled = !o.isActive;

  //                     return InkWell(
  //                       onTap: disabled ? null : () => apply(o.idOutlet),
  //                       child: Opacity(
  //                         opacity: disabled ? 0.45 : 1.0,
  //                         child: Row(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             Expanded(
  //                               child: Column(
  //                                 crossAxisAlignment: CrossAxisAlignment.start,
  //                                 children: [
  //                                   _titleWithChip(o.namaOutlet, o.status),
  //                                   const SizedBox(height: 4),
  //                                   Text(o.alamatOutlet, style: const TextStyle(color: Colors.grey, fontSize: 13)),
  //                                 ],
  //                               ),
  //                             ),
  //                             Radio<int>(
  //                               value: o.idOutlet,
  //                               groupValue: selectedId,
  //                               onChanged: disabled ? null : (v) => apply(v!),
  //                               activeColor: Colors.orange,
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     );
  //                   },
  //                 ),
  //               );
  //             }),
  //           ),
  //         ),
  //       );
  //     },
  //     transitionBuilder: (_, a, __, child) {
  //       final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
  //       return FadeTransition(
  //         opacity: curved,
  //         child: ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved), child: child),
  //       );
  //     },
  //   );
  // }

  void _showOutletPicker() {
  if (_outlets == null) return;

  final list = _outlets!.outlets;
  int selectedId = _outlets!.selectedOutletId;

  final size = MediaQuery.of(context).size;
  final double maxDialogHeight = size.height * 0.60; // batas maksimal tinggi dialog

  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> apply(int val) async {
              final ok = await ApiService.updateSelectedOutlet(val);
              if (!mounted) return;
              if (ok) {
                setModalState(() => selectedId = val);
                setState(() {
                  _outlets = OutletModel(
                    message: _outlets!.message,
                    selectedOutletId: val,
                    outlets: list,
                  );
                });
                Navigator.pop(context);
              }
            }

            // ListView akan menyusut jika item sedikit, dan scroll jika melebihi max height
            final listView = ListView.separated(
              padding: const EdgeInsets.all(16),
              shrinkWrap: true,
              physics: list.length > 6
                  ? const BouncingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 16),
              itemBuilder: (_, i) {
                final o = list[i];
                final disabled = !o.isActive;
                return InkWell(
                  onTap: disabled ? null : () => apply(o.idOutlet),
                  child: Opacity(
                    opacity: disabled ? 0.45 : 1.0,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // kiri: nama + chip + alamat
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // nama + chip status di satu baris
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      o.namaOutlet,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _statusChip(o.status),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                o.alamatOutlet,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // kanan: radio
                        Radio<int>(
                          value: o.idOutlet,
                          groupValue: selectedId,
                          onChanged: disabled ? null : (v) => apply(v!),
                          activeColor: Colors.orange,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );

            return ConstrainedBox(
              constraints: BoxConstraints(
                // dialog menyusut mengikuti konten, tapi tak lebih dari 60% tinggi layar
                maxHeight: maxDialogHeight,
              ),
              child: list.length > 6
                  ? listView // banyak item -> scroll
                  : SingleChildScrollView(child: listView), // sedikit item -> wrap konten, no blank space
            );
          },
        ),
      );
    },
  );
}


  Widget _buildToggleButton(String label, String iconPath) {
    final bool isSelected = selectedMethod == label;
    return GestureDetector(
      onTap: () async {
        if (label == 'Delivery') {
          await _showDeliveryComingSoonDialog();
          return;
        }
        setState(() => selectedMethod = label);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: isSelected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(40)),
        child: Row(
          children: [
            Image.asset(iconPath, width: 16, height: 16, color: isSelected ? Colors.black : Colors.grey),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isSelected ? Colors.black : Colors.grey)),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeliveryComingSoonDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 80),
              padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
              ]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Uppss..', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  const Text('Saat ini fitur masih dalam pengembangan.\nTerimakasih!',
                      style: TextStyle(fontSize: 13, color: Colors.grey), textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Mengerti', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: SizedBox(height: 160, width: 160, child: Image.asset('assets/coming_soon.gif', fit: BoxFit.cover)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    final buka = status.toLowerCase() == 'buka';
    final bg = buka ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);
    final fg = buka ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

// helper .firstOrNull
extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}

