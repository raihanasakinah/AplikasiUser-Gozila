// import 'dart:convert';
// import 'package:gozila_user/models/cart_model.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// class CartService {
//   static const baseUrl = "http://10.0.2.2:8000/api";
//   static final storage = FlutterSecureStorage();

//   // 🔹 Ambil semua isi keranjang
//   // static Future<List<Map<String, dynamic>>> fetchCartItems() async {
//   //   final token = await storage.read(key: 'token');

//   //   final response = await http.get(
//   //     Uri.parse('$baseUrl/keranjang'),
//   //     headers: {
//   //       'Authorization': 'Bearer $token',
//   //       'Accept': 'application/json',
//   //     },
//   //   );

//   //   if (response.statusCode == 200) {
//   //     final data = jsonDecode(response.body);
//   //     return List<Map<String, dynamic>>.from(data['data']) ;
//   //   } else {
//   //     throw Exception('Gagal mengambil data keranjang');
//   //   }
//   // }
// //   static Future<List<CartItem>> fetchCartItems() async {
// //   final token = await storage.read(key: 'token');

// //   final response = await http.get(
// //     Uri.parse('$baseUrl/keranjang'),
// //     headers: {
// //       'Authorization': 'Bearer $token',
// //       'Accept': 'application/json',
// //     },
// //   );

// //   if (response.statusCode == 200) {
// //     final data = jsonDecode(response.body);
// //     final List<dynamic> items = data['data'];

// //     return items.map((item) => CartItem.fromServerJson(item)).toList();
// //   } else {
// //     throw Exception('Gagal mengambil data keranjang');
// //   }
// // }
// static Future<List<CartItem>> fetchCartItems() async {
//   final token = await storage.read(key: 'token');

//   final response = await http.get(
//     Uri.parse('$baseUrl/keranjang'),
//     headers: {
//       'Authorization': 'Bearer $token',
//       'Accept': 'application/json',
//     },
//   );

//   if (response.statusCode == 200) {
//     final data = jsonDecode(response.body);
//     final List items = data['data'];
//     return items.map((json) => CartItem.fromServerJson(json)).toList();
//   } else {
//     throw Exception('Gagal mengambil data keranjang');
//   }
// }




//   // 🔹 Hitung jumlah item di keranjang
//   static Future<int> getCartItemCount() async {
//     final token = await storage.read(key: 'token');

//     final response = await http.get(
//       Uri.parse('$baseUrl/keranjang/count'),
//       headers: {
//         'Authorization': 'Bearer $token',
//         'Accept': 'application/json',
//       },
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       return data['jumlah_item'] ?? 0; // ✅ Disesuaikan dengan Laravel
//     } else {
//       print('Gagal ambil jumlah item: ${response.body}');
//       return 0;
//     }
//   }

//   // 🔹 Tambah item ke keranjang
//   static Future<bool> addToCart(int idProduk, int jumlahPesan) async {
//     final token = await storage.read(key: 'token');

//     final response = await http.post(
//       Uri.parse('$baseUrl/keranjang'),
//       headers: {
//         'Authorization': 'Bearer $token',
//         'Accept': 'application/json',
//       },
//       body: {
//         'id_produk': idProduk.toString(),
//         'jumlah_pesan': jumlahPesan.toString(),
//       },
//     );

//     return response.statusCode == 201;
//   }

//   // 🔹 Update jumlah pesan di item keranjang
//   static Future<bool> updateCartItem(int idKeranjang, int jumlahPesan) async {
//     final token = await storage.read(key: 'token');

//     final response = await http.put(
//       Uri.parse('$baseUrl/keranjang/$idKeranjang'),
//       headers: {
//         'Authorization': 'Bearer $token',
//         'Accept': 'application/json',
//       },
//       body: {
//         'jumlah_pesan': jumlahPesan.toString(),
//       },
//     );

//     return response.statusCode == 200;
//   }

//   // 🔹 Hapus item dari keranjang
//   static Future<bool> deleteCartItem(int idKeranjang) async {
//     final token = await storage.read(key: 'token');

//     final response = await http.delete(
//       Uri.parse('$baseUrl/keranjang/$idKeranjang'),
//       headers: {
//         'Authorization': 'Bearer $token',
//         'Accept': 'application/json',
//       },
//     );

//     return response.statusCode == 200;
//   }
// }
