// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gozila_user/models/cart_model.dart' as cart;
import 'package:gozila_user/models/checkout_model.dart';
import 'package:gozila_user/models/outlet_model.dart';
import 'package:gozila_user/models/promo_model.dart';
import 'package:gozila_user/models/history_model.dart';

/// Ringkasan 1 pesanan untuk tampilan riwayat (UI lama/compact).
class OrderHistoryItem {
  final int idCheckout;
  final DateTime date; // tgl_pemesanan
  final String title; // nama produk pertama (atau "..., dll")
  final int total; // total rupiah = Σ(harga * qty)
  final String imageUrl; // gambar produk pertama

  OrderHistoryItem({
    required this.idCheckout,
    required this.date,
    required this.title,
    required this.total,
    required this.imageUrl,
  });
}

/// Hasil pemanggilan API apply/ganti voucher.
class ApplyVoucherResult {
  final bool ok;
  final String message;
  final Map<String, dynamic>? data;

  const ApplyVoucherResult({
    required this.ok,
    required this.message,
    this.data,
  });
}

class ApiService {
  // ====== KONSTANTA UTAMA ======
  static const baseUrl = "http://10.0.2.2:8000/api";
  static const _host = "http://10.0.2.2:8000"; // basis untuk /storage/...

  static final storage = FlutterSecureStorage();

  // ====== HELPERS JSON AMAN ======
  static Map<String, dynamic> _toMap(dynamic v) {
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  static List _toList(dynamic v) => v is List ? v : const [];

  // ========================= AUTH / PAYMENT =========================

  static Future<Map<String, dynamic>> createMidtransTransaction({
    required int totalAmount,
    required int idCheckout,
  }) async {
    final token = await storage.read(key: 'token');
    if (token == null) throw 'Token tidak tersedia';

    final uri = Uri.parse('$baseUrl/payments/pay');
    final res = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'metode_pembayaran': 'snap',
        'id_checkout': idCheckout,
        'total_bayar': totalAmount,
      }),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      final root = _toMap(jsonDecode(res.body));
      final data = _toMap(root['data'] ?? root);

      final snapToken =
          data['snap_token'] ?? data['token'] ?? data['snapToken'];
      final orderId =
          data['order_id'] ?? data['orderId'] ?? data['order_id_midtrans'];

      if (snapToken == null || orderId == null) {
        throw 'Response tidak lengkap: ${res.body}';
      }

      return {
        'snap_token': snapToken.toString(),
        'order_id': orderId.toString(),
        'raw': root,
      };
    } else {
      throw '${res.statusCode} • ${res.body}';
    }
  }

  static Future<bool> requestOtp(String telepon) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      body: {'telepon': telepon},
    );
    return response.statusCode == 200;
  }

  static Future<bool> verifyOtp(String telepon, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/input-otp'),
      body: {'telepon': telepon, 'kode_otp': otp},
    );

    if (response.statusCode == 200) {
      final root = _toMap(json.decode(response.body));
      final token = root['token']?.toString();
      if (token != null) {
        await storage.write(key: 'token', value: token);
        return true;
      }
    }
    return false;
  }

  static Future<void> logout() async {
    final token = await storage.read(key: 'token');
    if (token != null) {
      await http.post(Uri.parse('$baseUrl/logout'),
          headers: {'Authorization': 'Bearer $token'});
    }
    await storage.deleteAll();
  }

  // ========================= PROFILE =========================

  static Future<Map<String, dynamic>?> getProfile() async {
    final token = await storage.read(key: 'token');
    if (token == null) return null;

    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final root = _toMap(json.decode(response.body));
      final data = _toMap(root['data']);

      final prefs = await SharedPreferences.getInstance();
      prefs.setString('username', data['username']?.toString() ?? '');
      prefs.setString('profile_image', data['gambar_user']?.toString() ?? '');
      prefs.setString('email', data['email']?.toString() ?? '');
      prefs.setString('tgl_lahir', data['tgl_lahir']?.toString() ?? '');

      return data;
    }
    return null;
  }

  static Future<bool> updateProfile({
    String? username,
    String? email,
    String? tgl_lahir,
    File? gambar_user,
  }) async {
    final token = await storage.read(key: 'token');
    if (token == null) return false;

    final req =
        http.MultipartRequest('POST', Uri.parse('$baseUrl/profile/update'))
          ..headers['Authorization'] = 'Bearer $token';

    if (username != null) req.fields['username'] = username;
    if (email != null) req.fields['email'] = email;
    if (tgl_lahir != null) req.fields['tgl_lahir'] = tgl_lahir;
    if (gambar_user != null) {
      req.files.add(
          await http.MultipartFile.fromPath('gambar_user', gambar_user.path));
    }

    final res = await req.send();
    return res.statusCode == 200;
  }

  // ========================= CATEGORIES / PRODUCTS =========================

  static Future<List<Map<String, dynamic>>> fetchCategories() async {
    final token = await storage.read(key: 'token');

    final response = await http.get(
      Uri.parse('$baseUrl/kategoris'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final root = _toMap(jsonDecode(response.body));
      final list = _toList(root['data']);
      return List<Map<String, dynamic>>.from(
        list.map((e) => _toMap(e)),
      );
    } else {
      throw Exception('Gagal mengambil data kategori');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    final token = await storage.read(key: 'token');

    final response = await http.get(
      Uri.parse('$baseUrl/produk'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      final root = _toMap(jsonDecode(response.body));
      final list = _toList(root['data']);
      return List<Map<String, dynamic>>.from(
        list.map((e) => _toMap(e)),
      );
    } else {
      throw Exception('Gagal mengambil data produk');
    }
  }

  /// Ambil detail 1 produk (untuk Repeat Order membuka halaman detail).
  // static Future<Map<String, dynamic>?> fetchProductDetail(int idProduk) async {
  //   if (idProduk <= 0) return null;

  //   final token = await storage.read(key: 'token');
  //   final res = await http.get(
  //     Uri.parse('$baseUrl/produk/$idProduk'),
  //     headers: {
  //       if (token != null) 'Authorization': 'Bearer $token',
  //       'Accept': 'application/json',
  //     },
  //   );

  //   if (res.statusCode != 200) return null;

  //   final root = _toMap(jsonDecode(res.body));
  //   final data = _toMap(root['data'] ?? root);

  //   final file = (data['gambar_produk'] ?? '').toString();
  //   final imageUrl = imageUrlFromStorage(file);

  //   return {
  //     'id_produk'    : int.tryParse('${data['id_produk'] ?? 0}') ?? 0,
  //     'nama_produk'  : (data['nama_produk'] ?? 'Produk').toString(),
  //     'harga'        : int.tryParse('${data['harga'] ?? 0}') ?? 0,
  //     'gambar_produk': imageUrl,
  //     'keterangan'   : (data['keterangan'] ?? '').toString(),
  //     'waktu_tunggu' : int.tryParse('${data['waktu_tunggu'] ?? 0}') ?? 0,
  //   };
  // }

  static Future<Map<String, dynamic>?> fetchProductDetail(int idProduk) async {
    if (idProduk <= 0) return null;

    final token = await storage.read(key: 'token');
    final res = await http.get(
      Uri.parse('$baseUrl/produk/$idProduk'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
    if (res.statusCode != 200) return null;

    final root = jsonDecode(res.body);
    // data bisa langsung map, atau di dalam 'data', atau bahkan 'data': {'produk': {...}}
    Map<String, dynamic> data;
    if (root is Map &&
        root['data'] is Map &&
        (root['data'] as Map)['produk'] is Map) {
      data = Map<String, dynamic>.from((root['data'] as Map)['produk'] as Map);
    } else if (root is Map && root['data'] is Map) {
      data = Map<String, dynamic>.from(root['data'] as Map);
    } else if (root is Map) {
      data = Map<String, dynamic>.from(root);
    } else {
      data = <String, dynamic>{};
    }

    final file = (data['gambar_produk'] ?? data['image'] ?? '').toString();
    final imageUrl = imageUrlFromStorage(file);

    return {
      'id_produk': int.tryParse('${data['id_produk'] ?? data['id'] ?? 0}') ?? 0,
      'nama_produk':
          (data['nama_produk'] ?? data['title'] ?? 'Produk').toString(),
      'harga': int.tryParse('${data['harga'] ?? 0}') ?? 0,
      'gambar_produk': imageUrl,
      'keterangan': (data['keterangan'] ?? data['deskripsi'] ?? '').toString(),
      'waktu_tunggu': int.tryParse('${data['waktu_tunggu'] ?? 0}') ?? 0,
    };
  }

  // ========================= CART =========================

  static Future<List<cart.Datum>> fetchCartItems() async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/keranjang'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final cartItem = cart.cartItemFromJson(response.body);
      return cartItem.data;
    } else {
      throw Exception('Gagal memuat data keranjang');
    }
  }

  static Future<bool> addToCart(int idProduk, int jumlah) async {
    final token = await storage.read(key: 'token');
    final response = await http.post(
      Uri.parse('$baseUrl/keranjang'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      body: {
        'id_produk': idProduk.toString(),
        'jumlah_pesan': jumlah.toString()
      },
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  static Future<bool> updateCartItem(int idKeranjang, int newQty) async {
    final token = await storage.read(key: 'token');
    final response = await http.put(
      Uri.parse('$baseUrl/keranjang/$idKeranjang'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      body: {'jumlah_pesan': newQty.toString()},
    );
    return response.statusCode == 200;
  }

  static Future<int> getCartItemCount() async {
    try {
      final token = await storage.read(key: 'token');
      if (token == null) return 0;

      final res = await http.get(
        Uri.parse('$baseUrl/keranjang/count'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      );

      if (res.statusCode == 200) {
        final root = _toMap(jsonDecode(res.body));
        return (root['jumlah_item'] ?? 0) as int;
      }
      return 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<bool> deleteCartItem(int idKeranjang) async {
    final token = await storage.read(key: 'token');
    final res = await http.delete(
      Uri.parse('$baseUrl/keranjang/$idKeranjang'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
    return res.statusCode == 200;
  }

  // ========================= CHECKOUT =========================

  static Future<dynamic> createOrder({
    required int total,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final token = await storage.read(key: 'token');
      if (token == null) return false;

      final url = Uri.parse('$baseUrl/checkout');
      final res = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'total': total, 'order_items': items}),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        return jsonDecode(res.body);
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> checkout(
      {required int totalBayar}) async {
    try {
      final token = await storage.read(key: 'token');
      if (token == null) return null;

      final res = await http.post(
        Uri.parse('$baseUrl/checkout'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
        body: {'total_bayar': totalBayar.toString()},
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        return _toMap(jsonDecode(res.body));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<CheckoutModel?> fetchLatestCheckout() async {
    try {
      final token = await storage.read(key: 'token');
      if (token == null) return null;

      final res = await http.get(
        Uri.parse('$baseUrl/checkout'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      );

      if (res.statusCode == 200) {
        return checkoutModelFromJson(res.body);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Ambil **checkout aktif** dari server.
  static Future<CheckoutModel?> getCheckout() async {
    final token = await storage.read(key: 'token');
    if (token == null) return null;

    final res = await http.get(
      Uri.parse('$baseUrl/checkout'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (res.statusCode == 200) {
      try {
        final model = checkoutModelFromJson(res.body);
        if (model.data.pesanan.isEmpty) return null;
        return model;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  // ========================= OUTLET =========================

  static Future<OutletModel?> getOutlets() async {
    final token = await storage.read(key: 'token');
    if (token == null) return null;

    final res = await http.get(
      Uri.parse('$baseUrl/toko'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (res.statusCode == 200) {
      return outletModelFromJson(res.body);
    }
    return null;
  }

  static Future<bool> updateSelectedOutlet(int idOutlet) async {
    final token = await storage.read(key: 'token');
    if (token == null) return false;

    final res = await http.post(
      Uri.parse('$baseUrl/update-outlet/$idOutlet'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
    return res.statusCode == 200;
  }

  // ========================= PROMO / VOUCHER =========================

  static Future<PromoModel?> fetchPromosAktif() async {
    final token = await storage.read(key: 'token');
    if (token == null) return null;

    final res = await http.get(
      Uri.parse('$baseUrl/promos/aktif'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (res.statusCode == 200) {
      return promoModelFromJson(res.body);
    }
    return null;
  }

  static Future<ApplyVoucherResult> applyOrChangeVoucher(int idPromo) async {
    final token = await storage.read(key: 'token');
    if (token == null) {
      return const ApplyVoucherResult(
          ok: false, message: 'Token tidak ada', data: null);
    }

    try {
      final res = await http.post(
        Uri.parse('$baseUrl/checkout/voucher'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
        body: {'id_promo': idPromo.toString()},
      );

      Map<String, dynamic>? body;
      try {
        body = _toMap(jsonDecode(res.body));
      } catch (_) {
        body = null;
      }

      if (res.statusCode == 200) {
        return ApplyVoucherResult(
          ok: true,
          message: (body?['message'] ?? 'Voucher diterapkan').toString(),
          data: _toMap(body?['data']),
        );
      }

      final msg = (body?['message'] ??
              (res.statusCode == 401
                  ? 'Sesi berakhir. Silakan login lagi.'
                  : res.statusCode == 422
                      ? 'Anda belum memenuhi syarat minimal belanja'
                      : res.statusCode == 409
                          ? 'Voucher sudah tidak tersedia'
                          : 'Gagal menerapkan voucher'))
          .toString();

      return ApplyVoucherResult(ok: false, message: msg, data: null);
    } catch (e) {
      return ApplyVoucherResult(
          ok: false, message: 'Gagal menerapkan voucher: $e', data: null);
    }
  }

  static Future<ApplyVoucherResult> removeVoucher() async {
    final token = await storage.read(key: 'token');
    if (token == null) {
      return const ApplyVoucherResult(
          ok: false, message: 'Token tidak ada', data: null);
    }

    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/checkout/voucher'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      );

      Map<String, dynamic>? body;
      try {
        body = _toMap(jsonDecode(res.body));
      } catch (_) {
        body = null;
      }

      if (res.statusCode == 200) {
        return ApplyVoucherResult(
          ok: true,
          message: (body?['message'] ?? 'Voucher dihapus').toString(),
          data: _toMap(body?['data']),
        );
      }

      final msg = (body?['message'] ?? 'Gagal menghapus voucher').toString();
      return ApplyVoucherResult(ok: false, message: msg, data: null);
    } catch (e) {
      return ApplyVoucherResult(
          ok: false, message: 'Gagal menghapus voucher: $e', data: null);
    }
  }

  // ========================= PAYMENT (non-snap generic) =========================

  static Future<Map<String, dynamic>> createPayment({
    required String metodePembayaran, // 'dana' | 'gopay' | 'qris'
    required int totalBayar,
    required int idCheckout,
  }) async {
    final token = await storage.read(key: 'token');
    if (token == null) throw 'Token tidak tersedia';

    final uri = Uri.parse('$baseUrl/payments/pay');
    final res = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'metode_pembayaran': metodePembayaran,
        'total_bayar': totalBayar,
        'id_checkout': idCheckout,
      }),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return _toMap(jsonDecode(res.body));
    } else {
      throw '${res.statusCode} • ${res.body}';
    }
  }

  // ========================= HISTORY =========================

  /// Versi **model penuh** sesuai `HistoryModel` (dipakai di UI terbaru).
  static Future<HistoryModel?> fetchOrderHistoryModel() async {
    final token = await storage.read(key: 'token');
    if (token == null) return null;

    final res = await http.get(
      Uri.parse('$baseUrl/checkout/history'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (res.statusCode == 200) {
      return historyModelFromJson(res.body);
    }
    return null;
  }

  /// Versi **ringkas** untuk kompatibilitas UI lama.
  static Future<List<OrderHistoryItem>> getOrderHistory() async {
    final token = await storage.read(key: 'token');
    if (token == null) return <OrderHistoryItem>[];

    // coba endpoint yang tersedia – prioritaskan /checkout/history
    final candidates = <String>[
      '$baseUrl/checkout/history',
      '$baseUrl/orders/history',
      '$baseUrl/riwayat',
      '$baseUrl/riwayat-pesanan',
      '$baseUrl/pesanan/history',
    ];

    http.Response? ok;
    for (final url in candidates) {
      try {
        final res = await http.get(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json'
          },
        );
        if (res.statusCode == 200) {
          ok = res;
          break;
        }
      } catch (_) {/* lanjut ke kandidat berikutnya */}
    }

    if (ok == null) return <OrderHistoryItem>[];

    final root = _toMap(jsonDecode(ok.body));
    final list = _toList(root['data'] ?? root);

    final out = <OrderHistoryItem>[];
    String _img(String? file) => imageUrlFromStorage((file ?? '').toString());

    for (final raw in list) {
      final m = _toMap(raw);
      final c = _toMap(m['checkout']);

      final pesanans = _toList(
          m['pesanans'].toString() != '[]' ? m['pesanans'] : c['pesanans']);

      final idCheckout = int.tryParse('${c['id_checkout'] ?? 0}') ?? 0;

      // tanggal
      final tglStr = (c['tgl_pemesanan'])?.toString();
      final date = (tglStr != null)
          ? (DateTime.tryParse(tglStr)?.toLocal() ?? DateTime.now())
          : DateTime.now();

      int total = 0;
      String title = 'Pesanan';
      String imageUrl = _img(null);

      if (pesanans.isNotEmpty) {
        final first = _toMap(pesanans.first);
        final produk = _toMap(first['produk']);
        final nama = (produk['nama_produk'] ?? 'Produk').toString();

        title = (pesanans.length > 1) ? '$nama, dll' : nama;
        imageUrl = _img((produk['gambar_produk'] ?? '').toString());

        for (final it in pesanans) {
          final mm = _toMap(it);
          final pr = _toMap(mm['produk']);
          final h = int.tryParse('${pr['harga'] ?? 0}') ?? 0;
          final q = int.tryParse('${mm['jumlah_pesan'] ?? 1}') ?? 1;
          total += h * q;
        }
      }

      out.add(OrderHistoryItem(
        idCheckout: idCheckout,
        date: date,
        title: title,
        total: total,
        imageUrl: imageUrl,
      ));
    }

    out.sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  // ========================= UTIL =========================

  /// Bentuk URL gambar dari nama file di /storage/produk
  static String imageUrlFromStorage(String fileName) {
    if (fileName.isEmpty) return '$_host/storage/produk/default.jpg';
    if (fileName.startsWith('http')) return fileName;
    return '$_host/storage/produk/$fileName';
  }


  // ==============MEMANGGIL KONFIRMASI================
  static Future<bool> confirmMidtransStatus({
  required String orderId,
  String? clientStatus, // "success" / "pending" / "failed"
}) async {
  final token = await storage.read(key: 'token');
  if (token == null) return false;

  final res = await http.post(
    Uri.parse('$baseUrl/payments/confirm'),
    headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'order_id': orderId,
      if (clientStatus != null) 'client_status': clientStatus,
    }),
  );

  return res.statusCode >= 200 && res.statusCode < 300;
}


}
