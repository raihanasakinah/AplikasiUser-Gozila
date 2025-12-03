import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:gozila_user/screen_page/checkout_page.dart';
import 'package:gozila_user/services/api_service.dart';
// import 'package:gozila_user/services/cart_service.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'package:gozila_user/screen_page/page_beranda.dart';
import '../models/cart_model.dart';
import 'package:intl/intl.dart';
// import 'dart:convert';

class CartPage extends StatefulWidget {
  // const CartPage({super.key});
  final CartItem? newItem;

  const CartPage({Key? key, this.newItem}) : super(key: key);
  

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  // List<CartItem> cartItems = [];
  List<Datum> cartItems = [];
  bool _isLoading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadCartFromServer();
    // _loadCartFromPrefs().then((_) {
    //   if (widget.newItem != null) {
    //     setState(() {
    //       cartItems.add(widget.newItem!);
    //     });
    //     _saveCartToPrefs(); // simpan keranjang setelah menambah item
    //   }
    // });
  }

// Future<void> _loadCartFromServer() async {
//   try {
//     final items = await CartService.fetchCartItems();
//     setState(() {
//       cartItems = items;
//       _isLoading = false;
//     });
//   } catch (e) {
//     print("Error: $e");
//     setState(() => _isLoading = false);
//   }
// }
// Future<void> _loadCartFromServer() async {
//   try {
//     final items = await CartService.fetchCartItems();

//     for (var item in items) {
//       print('📦 Item loaded: ${item.name} x ${item.quantity}');
//     }

//     setState(() {
//       cartItems = items;
//       _isLoading = false;
//     });
//   } catch (e) {
//     print("❌ Error load cart: $e");
//     setState(() => _isLoading = false);
//   }
// }
// Future<void> _loadCartFromServer() async {
//   try {
//     final items = await CartService.fetchCartItems();
//     setState(() {
//       cartItems = items;
//       _isLoading = false;
//     });
//   } catch (e) {
//     print("❌ Error load cart: $e");
//     setState(() => _isLoading = false);
//   }
// }

//baru
  Future<void> _loadCartFromServer() async {
    try {
      final items = await ApiService.fetchCartItems();

      // 🔍 Debug log untuk memastikan data dari API benar
    print("🔁 Jumlah item dari API: ${items.length}");
    for (var item in items) {
      print("➡️ ${item.produk.namaProduk} | Jumlah: ${item.jumlahPesan} | Harga: ${item.produk.harga}");
    }

      setState(() {
        cartItems = items;
        _isLoading = false;
      });

      print("💰 Total setelah load: ${getTotalPrice()}");
    } catch (e) {
      print("❌ Error loading cart: $e");
      setState(() => _isLoading = false);
    }
  }

  // Future<void> _saveCartCount() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   prefs.setInt('cart_count', cartItems.length);
  // }

//   Future<void> _saveCartToPrefs() async {
//   final prefs = await SharedPreferences.getInstance();
//   List<String> cartJson = cartItems.map((item) => jsonEncode(item.toJson())).toList();
//   await prefs.setStringList('cart_items', cartJson);
//   await prefs.setInt('cart_count', cartItems.length);
// }

//   Future<void> _loadCartFromPrefs() async {
//   final prefs = await SharedPreferences.getInstance();
//   List<String>? cartJson = prefs.getStringList('cart_items');

//   if (cartJson != null) {
//     setState(() {
//       cartItems = cartJson.map((item) => CartItem.fromJson(jsonDecode(item))).toList();
//     });
//   }
// }

  // 6 agus
  // int getTotalPrice() {
  //   int total = 0;
  //   for (var item in cartItems) {
  //     total += item.price * item.quantity;
  //   }
  //   return total;
  // }

  // int getTotalPrice() {
  //   int total = 0;
  //   for (var item in cartItems) {
  //     int harga = int.tryParse(item.produk.harga) ?? 0;
  //     total += harga * item.jumlahPesan;
  //   }
  //   return total;
  // }

//   int getTotalPrice() {
//   int total = 0;
//   for (var item in cartItems) {
//     int harga = int.tryParse(item.produk.harga) ?? 0;
//     int qty = item.jumlahPesan;
//     print("🧾 ${item.produk.namaProduk} | Harga: $harga | Qty: $qty");
//     total += harga * qty;
//   }
//   print("💰 Total Harga: $total");
//   return total;
// }
// int getTotalPrice() {
//   int total = 0;
//   for (var item in cartItems) {
//     final hargaString = item.produk.harga;
//     // final harga = int.tryParse(hargaString.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
//     final harga = int.tryParse(hargaString.replaceAll('.', '')) ?? 0;

//     final qty = item.jumlahPesan;

//     print("🧾 ${item.produk.namaProduk} | Harga: $harga | Qty: $qty");

//     total += harga * qty;
//   }

//   print("💰 Total Harga: $total");
//   return total;
// }


int getTotalPrice() {
  int total = 0;

  for (var item in cartItems) {
    final hargaString = item.produk.harga; // "8000.00"
    final harga = (double.tryParse(hargaString) ?? 0).toInt(); // -> 8000

    final qty = item.jumlahPesan;

    print("🧾 ${item.produk.namaProduk} | Harga: $harga | Qty: $qty");

    total += harga * qty;
  }

  print("💰 Total Harga: $total");
  return total;
}


  String formatCurrency(int number) {
    final formatter = NumberFormat("#,##0", "id_ID");
    return formatter.format(number);
  }

  // void _decreaseQuantity(int index) async {
  //   if (cartItems[index].quantity > 1) {
  //     setState(() {
  //       cartItems[index].quantity--;
  //     });
  //     _saveCartToPrefs();
  //   } else {
  //     bool confirm = await _showDeleteDialog();
  //     if (confirm) {
  //       setState(() {
  //         cartItems.removeAt(index);
  //       });
  //       _saveCartToPrefs();
  //     }
  //   }
  // }

  /// Kirim total + item ke backend
//   Future<void> _checkout() async {
//   if (_submitting) return;
//   setState(() => _submitting = true);

//   try {
//     final total = getTotalPrice();

//     final items = cartItems.map((it) {
//       final hargaInt = (double.tryParse(it.produk.harga) ?? 0).toInt();
//       return {
//         'produk_id': it.produk.idProduk,
//         'jumlah': it.jumlahPesan,          // samakan key kalau backend minta 'jumlah'
//         'harga': hargaInt,
//         'subtotal': hargaInt * it.jumlahPesan,
//       };
//     }).toList();

//     // kirim ke API
//     final ok = await ApiService.createOrder(
//       total: total,
//       items: items, // <- perhatikan nama param: 'items'
//     );

//     if (!mounted) return;

//     if (ok == true || ok is Map) { // tergantung return ApiService, anggap sukses
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Checkout berhasil')),
//       );
//       // TODO: navigasi atau kosongkan keranjang
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Checkout gagal, coba lagi')),
//       );
//     }
//   } catch (e) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Error: $e')),
//     );
//   } finally {
//     if (mounted) setState(() => _submitting = false);
//   }
// } // <<< JANGAN LUPA penutup ini!
// Future<void> _checkout() async {
//   if (_submitting) return;
//   setState(() => _submitting = true);

//   try {
//     final total = getTotalPrice();

//     // kirim total_bayar ke API (items tidak perlu)
//     final res = await ApiService.checkout(totalBayar: total);

//     if (!mounted) return;

//     if (res != null) {
//       final awal = res['waktu_estimasi_awal'];
//       final lama = res['waktu_estimasi_paling_lama'];

//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   SnackBar(content: Text('Checkout berhasil. Estimasi $awal–$lama menit')),
//       // );
//       ScaffoldMessenger.of(context).showSnackBar(
//   SnackBar(
//     content: Row(
//       children: [
//         const Icon(Icons.check_circle, color: Colors.white, size: 18),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             'Checkout berhasil. Estimasi $awal–$lama menit',
//             style: const TextStyle(color: Colors.white),
//           ),
//         ),
//       ],
//     ),
//     backgroundColor: const Color(0xFF4CAF50), // hijau solid
//     behavior: SnackBarBehavior.floating,
//     margin: const EdgeInsets.only(
//       bottom: 80, // biar ngga nabrak footer
//       left: 16,
//       right: 16,
//     ),
//     shape: RoundedRectangleBorder(
//       borderRadius: BorderRadius.circular(16), // membulat
//     ),
//     duration: const Duration(seconds: 2),
//     elevation: 4,
//   ),
// );


//       // TODO: Arahkan ke halaman checkout / pembayaran, atau kosongkan state keranjang
//       // Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutPage()));
//     } else {
//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   const SnackBar(content: Text('Checkout gagal, coba lagi')),
//       // );
//       ScaffoldMessenger.of(context).showSnackBar(
//   SnackBar(
//     content: Row(
//       children: const [
//         Icon(Icons.error, color: Colors.white, size: 18),
//         SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             'Checkout gagal, coba lagi',
//             style: TextStyle(color: Colors.white),
//           ),
//         ),
//       ],
//     ),
//     backgroundColor: Colors.red,
//     behavior: SnackBarBehavior.floating,
//     margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
//     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//     duration: const Duration(seconds: 2),
//     elevation: 4,
//   ),
// );

//     }
//   } catch (e) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Error: $e')),
//     );
//   } finally {
//     if (mounted) setState(() => _submitting = false);
//   }
// }


Future<void> _checkout() async {
  if (_submitting) return;
  setState(() => _submitting = true);

  try {
    final total = getTotalPrice();

    final res = await ApiService.checkout(totalBayar: total);
    if (!mounted) return;

    if (res != null) {
      final awal = res['waktu_estimasi_awal'];
      final lama = res['waktu_estimasi_paling_lama'];

      // ✅ SnackBar sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Checkout berhasil. Estimasi $awal–$lama menit',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF4CAF50),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          duration: const Duration(seconds: 2),
          elevation: 4,
        ),
      );

      // Biar SnackBar sempat muncul dikit
      await Future.delayed(const Duration(milliseconds: 300));

      // ⛳️ Pindah ke halaman CheckoutPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const CheckoutPage()),
      );
    } else {
      // ❌ SnackBar gagal
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.error, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Checkout gagal, coba lagi',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          duration: const Duration(seconds: 2),
          elevation: 4,
        ),
      );
    }
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Error: $e', style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
        elevation: 4,
      ),
    );
  } finally {
    if (mounted) setState(() => _submitting = false);
  }
}


  Future<bool> _showDeleteDialog() async {
    return await showDialog(
      context: context,
      barrierDismissible: false,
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
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Hapus corndog kesayangan?",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Kamu yakin mau ilangkan camilan renyah nan juara ini?",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.grey.shade300,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text(
                            "Gak jadi, aku sayang!",
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            "Yakin, buang aja!",
                            style: TextStyle(fontSize: 11, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: SizedBox(
                height: 120,
                width: 120,
                child: Image.asset(
                  'assets/warning.gif',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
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
                          icon: Image.asset('assets/Back.png',
                              width: 24, height: 24),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Keranjang',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  // Cart Items
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        final produk = item.produk;
                        // final hargaInt = int.tryParse(produk.harga) ?? 0;
                        final hargaDouble = double.tryParse(produk.harga) ?? 0;
                        final hargaInt = hargaDouble.toInt();

                        final String imageUrl = 'http://10.0.2.2:8000/storage/produk/${produk.gambarProduk}';

                        return Slidable(
                          key: ValueKey(item.idKeranjang),
                          endActionPane: ActionPane(
                            motion: const DrawerMotion(),
                            extentRatio: 0.25,
                            children: [
                              SlidableAction(
                                onPressed: (context) async {
                                  bool confirm = await _showDeleteDialog();
                                  if (confirm) {
                                    final success =
                                        await ApiService.deleteCartItem(
                                            item.idKeranjang);
                                    if (success) {
                                      setState(() => cartItems.removeAt(index));
                                    }
                                  }
                                },
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                                icon: Icons.delete,
                                label: 'Hapus',
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ],
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 2,
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: Image.network(
                                    imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                    return Image.asset(
                                      'assets/default.jpg',
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    );
                                  }
                                  ),
                                  // child: Image.network(
                                  //   'http://10.0.2.2:8000/storage/${produk.gambarProduk}',
                                  //   width: 60,
                                  //   height: 60,
                                  //   fit: BoxFit.cover,
                                  // ),

                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        produk.namaProduk,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        produk.keterangan,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Rp ${formatCurrency(hargaInt)}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () async {
                                          if (item.jumlahPesan  > 1) {
                                            final newQty = item.jumlahPesan  - 1;
                                            final success = await ApiService
                                                .updateCartItem(
                                                    item.idKeranjang, newQty);
                                            // if (success) {
                                            //   setState(
                                            //       () => item.jumlahPesan  = newQty);
                                            // }
                                            if (success) {
                                              setState(() {
                                                item.jumlahPesan = newQty;
                                              });
                                            }

                                          } else {
                                            bool confirm = await _showDeleteDialog();
                                            if (confirm) {
                                              final success = await ApiService.deleteCartItem(item.idKeranjang);
                                              if (success) {
                                                setState(() => cartItems.removeAt(index));
                                              }
                                            }
                                          }
                                        },
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFFFFE5B4),
                                          ),
                                          child: const Icon(Icons.remove,
                                              size: 16, color: Colors.orange),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        item.jumlahPesan .toString(),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: () async {
                                          final newQty = item.jumlahPesan  + 1;
                                          final success =
                                              await ApiService.updateCartItem(
                                                  item.idKeranjang, newQty);
                                          if (success) {
                                            setState(
                                                () => item.jumlahPesan  = newQty);
                                          }
                                        },
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFFFFE5B4),
                                          ),
                                          child: const Icon(Icons.add,
                                              size: 16, color: Colors.orange),
                                        ),
                                      ),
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

                  // Total & Checkout
                  Container( 
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 4)
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Rp ${formatCurrency(getTotalPrice())}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  // Padding(
                  //   padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  //   child: SizedBox(
                  //     width: double.infinity,
                  //     height: 50,
                  //     child: ElevatedButton(
                  //       style: ElevatedButton.styleFrom(
                  //         backgroundColor: Colors.orange,
                  //         shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(24),
                  //         ),
                  //       ),
                  //       onPressed: () {
                  //         Navigator.push(
                  //           context,
                  //           MaterialPageRoute(
                  //               builder: (context) => const CheckoutPage()),
                  //         );
                  //       },
                  //       child: const Text(
                  //         'Checkout',
                  //         style: TextStyle(fontSize: 16, color: Colors.white),
                  //       ),
                  //     ),
                  //   ),
                  // )
                  // Total & Checkout (potongan yang sudah ada)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: _submitting ? null : _checkout,   // <<-- panggil _checkout
                          child: _submitting
                              ? const SizedBox(
                                  width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Checkout', style: TextStyle(fontSize: 16, color: Colors.white)),
                        ),
                      ),
                    ),

                ],
              ),
            ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: Colors.white,
  //     body: SafeArea(
  //       child: Column(
  //         children: [
  //           // AppBar
  //           Container(
  //             width: double.infinity,
  //             decoration: const BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.only(
  //                 bottomLeft: Radius.circular(24),
  //                 bottomRight: Radius.circular(24),
  //               ),
  //               boxShadow: [
  //                 BoxShadow(
  //                   color: Colors.black12,
  //                   offset: Offset(0, 4),
  //                   blurRadius: 10,
  //                 ),
  //               ],
  //             ),
  //             padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
  //             child: Row(
  //               children: [
  //                 IconButton(
  //                   icon: Image.asset('assets/Back.png', width: 24, height: 24),
  //                   onPressed: () {
  //                     // Navigator.pushAndRemoveUntil(
  //                     //   context,
  //                     //   MaterialPageRoute(builder: (context) => const HomePage()),
  //                     //   (route) => false,
  //                     // );
  //                     Navigator.pop(context);
  //                   },
  //                 ),
  //                 const Expanded(
  //                   child: Center(
  //                     child: Text(
  //                       'Keranjang',
  //                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
  //                     ),
  //                   ),
  //                 ),
  //                 const SizedBox(width: 48),
  //               ],
  //             ),
  //           ),

  //           // Cart Items
  //           Expanded(
  //             child: ListView.builder(
  //               padding: const EdgeInsets.all(16),
  //               itemCount: cartItems.length,
  //               itemBuilder: (context, index) {
  //                 final item = cartItems[index];
  //                 return Slidable(
  //                   key: ValueKey(item.name),
  //                   endActionPane: ActionPane(
  //                     motion: const DrawerMotion(),
  //                     extentRatio: 0.25,
  //                     children: [
  //                       SlidableAction(
  //                         onPressed: (context) async {
  //                           bool confirm = await _showDeleteDialog();
  //                           if (confirm) {
  //                             setState(() {
  //                               cartItems.removeAt(index);
  //                             });
  //                             _saveCartToPrefs();
  //                           }
  //                         },
  //                         backgroundColor: Colors.red,
  //                         foregroundColor: Colors.white,
  //                         icon: Icons.delete,
  //                         label: 'Hapus',
  //                         borderRadius: BorderRadius.circular(16),
  //                       ),
  //                     ],
  //                   ),
  //                   child: Container(
  //                     margin: const EdgeInsets.only(bottom: 16),
  //                     padding: const EdgeInsets.all(12),
  //                     decoration: BoxDecoration(
  //                       color: Colors.white,
  //                       borderRadius: BorderRadius.circular(16),
  //                       boxShadow: [
  //                         BoxShadow(
  //                           color: Colors.grey.withOpacity(0.1),
  //                           spreadRadius: 2,
  //                           blurRadius: 6,
  //                         ),
  //                       ],
  //                     ),
  //                     child: Row(
  //                       children: [
  //                         ClipOval(
  //                           child: Image.network(
  //                             item.imageUrl,
  //                             width: 60,
  //                             height: 60,
  //                             fit: BoxFit.cover,
  //                           ),
  //                         ),
  //                         const SizedBox(width: 12),
  //                         Expanded(
  //                           child: Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               Text(
  //                                 item.name,
  //                                 style: const TextStyle(
  //                                   fontSize: 16,
  //                                   fontWeight: FontWeight.bold,
  //                                 ),
  //                               ),
  //                               Text(
  //                                 item.description,
  //                                 style: const TextStyle(
  //                                   fontSize: 12,
  //                                   color: Colors.grey,
  //                                 ),
  //                               ),
  //                               const SizedBox(height: 4),
  //                               Text(
  //                                 'Rp ${formatCurrency(item.price)}',
  //                                 style: const TextStyle(fontWeight: FontWeight.bold),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                         Container(
  //                           padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
  //                           decoration: BoxDecoration(
  //                             color: Colors.orange.withOpacity(0.08),
  //                             borderRadius: BorderRadius.circular(30),
  //                           ),
  //                           child: Row(
  //                             children: [
  //                               GestureDetector(
  //                                 onTap: () => _decreaseQuantity(index),
  //                                 child: Container(
  //                                   width: 28,
  //                                   height: 28,
  //                                   decoration: const BoxDecoration(
  //                                     shape: BoxShape.circle,
  //                                     color: Color(0xFFFFE5B4),
  //                                   ),
  //                                   child: const Icon(Icons.remove, size: 16, color: Colors.orange),
  //                                 ),
  //                               ),
  //                               const SizedBox(width: 8),
  //                               Text(
  //                                 item.quantity.toString(),
  //                                 style: const TextStyle(fontWeight: FontWeight.w500),
  //                               ),
  //                               const SizedBox(width: 8),
  //                               GestureDetector(
  //                                 onTap: () {
  //                                   setState(() {
  //                                     item.quantity++;
  //                                   });
  //                                   _saveCartToPrefs();
  //                                 },
  //                                 child: Container(
  //                                   width: 28,
  //                                   height: 28,
  //                                   decoration: const BoxDecoration(
  //                                     shape: BoxShape.circle,
  //                                     color: Color(0xFFFFE5B4),
  //                                   ),
  //                                   child: const Icon(Icons.add, size: 16, color: Colors.orange),
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 );
  //               },
  //             ),
  //           ),

  //           // Total & Checkout
  //           Container(
  //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
  //             decoration: const BoxDecoration(
  //               color: Colors.white,
  //               boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
  //             ),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 const Text(
  //                   'Total',
  //                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //                 ),
  //                 Text(
  //                   'Rp ${formatCurrency(getTotalPrice())}',
  //                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
  //             child: SizedBox(
  //               width: double.infinity,
  //               height: 50,
  //               child: ElevatedButton(
  //                 style: ElevatedButton.styleFrom(
  //                   backgroundColor: Colors.orange,
  //                   shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(24),
  //                   ),
  //                 ),
  //                 onPressed: () {
  //                   Navigator.push(
  //                     context,
  //                     MaterialPageRoute(builder: (context) => const CheckoutPage()),
  //                   );
  //                 },
  //                 child: const Text(
  //                   'Checkout',
  //                   style: TextStyle(fontSize: 16, color: Colors.white),
  //                 ),
  //               ),
  //             ),
  //           )
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
