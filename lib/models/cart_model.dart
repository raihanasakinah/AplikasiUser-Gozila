// class CartItem {
//   final int? idKeranjang;
//   final String imageUrl;
//   final String name;
//   final String description;
//   final int price;
//   int quantity;

//   CartItem({
//     this.idKeranjang,
//     required this.imageUrl,
//     required this.name,
//     required this.description,
//     required this.price,
//     required this.quantity,
//   });

//   factory CartItem.fromJson(Map<String, dynamic> json) {
//     return CartItem(
//       imageUrl: json['imageUrl'],
//       name: json['name'],
//       description: json['description'],
//       price: json['price'],
//       quantity: json['quantity'],
//     );
//   }

//   // factory CartItem.fromServerJson(Map<String, dynamic> json) {
//   // final produk = json['produk'];
//   // return CartItem(
//   //   imageUrl: 'http://10.0.2.2:8000/storage/${produk['gambar']}',
//   //   name: produk['nama_produk'],
//   //   description: produk['deskripsi_produk'] ?? '',
//   //   price: produk['harga'],
//   //   quantity: json['jumlah_pesan'],
//   // );

//    // 🟢 Digunakan untuk parsing dari API Laravel
//   // factory CartItem.fromServerJson(Map<String, dynamic> json) {
//   //   final produk = json['produk'];
//   //   return CartItem(
//   //     idKeranjang: json['id_keranjang'],
//   //     imageUrl: produk['gambar_produk'],
//   //     name: produk['nama_produk'],
//   //     description: produk['deskripsi_produk'] ?? '',
//   //     price: produk['harga'],
//   //     quantity: json['jumlah_pesan'],
//   //   );
//   // }
//   factory CartItem.fromServerJson(Map<String, dynamic> json) {
//   final produk = json['produk'];
//   if (produk == null) {
//     throw Exception('Produk null di keranjang item');
//   }

//   return CartItem(
//     idKeranjang: json['id_keranjang'],
//     // imageUrl: produk['gambar_produk'],
//     imageUrl: 'http://10.0.2.2:8000/storage/${produk['gambar_produk']}',
//     name: produk['nama_produk'],
//     description: produk['keterangan'] ?? '',
//     // price: produk['harga'],
//     price: int.parse(produk['harga'].toString()),
//     quantity: json['jumlah_pesan'],
//   );
// }


// }


  // Map<String, dynamic> toJson() {
  //   return {
  //     'imageUrl': imageUrl,
  //     'name': name,
  //     'description': description,
  //     'price': price,
  //     'quantity': quantity,
  //   };
  // }


// To parse this JSON data, do

//     final cartItem = cartItemFromJson(jsonString);




// baru
import 'dart:convert';

CartItem cartItemFromJson(String str) => CartItem.fromJson(json.decode(str));

String cartItemToJson(CartItem data) => json.encode(data.toJson());

class CartItem {
    String message;
    List<Datum> data;

    CartItem({
        required this.message,
        required this.data,
    });

    factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    int idKeranjang;
    int idUser;
    int idProduk;
    int jumlahPesan;
    DateTime createdAt;
    DateTime updatedAt;
    Produk produk;

    Datum({
        required this.idKeranjang,
        required this.idUser,
        required this.idProduk,
        required this.jumlahPesan,
        required this.createdAt,
        required this.updatedAt,
        required this.produk,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        idKeranjang: json["id_keranjang"],
        idUser: json["id_user"],
        idProduk: json["id_produk"],
        jumlahPesan: json["jumlah_pesan"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        produk: Produk.fromJson(json["produk"]),
    );

    Map<String, dynamic> toJson() => {
        "id_keranjang": idKeranjang,
        "id_user": idUser,
        "id_produk": idProduk,
        "jumlah_pesan": jumlahPesan,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "produk": produk.toJson(),
    };
}

class Produk {
    int idProduk;
    String namaProduk;
    String gambarProduk;
    String keterangan;
    String harga;

    Produk({
        required this.idProduk,
        required this.namaProduk,
        required this.gambarProduk,
        required this.keterangan,
        required this.harga,
    });

    factory Produk.fromJson(Map<String, dynamic> json) => Produk(
        idProduk: json["id_produk"],
        namaProduk: json["nama_produk"],
        gambarProduk: json["gambar_produk"],
        keterangan: json["keterangan"],
        harga: json["harga"],
    );

    Map<String, dynamic> toJson() => {
        "id_produk": idProduk,
        "nama_produk": namaProduk,
        "gambar_produk": gambarProduk,
        "keterangan": keterangan,
        "harga": harga,
    };
}
