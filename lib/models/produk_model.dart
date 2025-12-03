// To parse this JSON data, do
//
//     final produkModel = produkModelFromJson(jsonString);

import 'dart:convert';

ProdukModel produkModelFromJson(String str) => ProdukModel.fromJson(json.decode(str));

String produkModelToJson(ProdukModel data) => json.encode(data.toJson());

class ProdukModel {
    String message;
    List<Datum> data;

    ProdukModel({
        required this.message,
        required this.data,
    });

    factory ProdukModel.fromJson(Map<String, dynamic> json) => ProdukModel(
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    int idProduk;
    String namaProduk;
    int harga;
    int waktuTunggu;
    String keterangan;
    String gambarProduk;
    bool produkTersedia;
    int jumlahSelesai;
    String kategori;

    Datum({
        required this.idProduk,
        required this.namaProduk,
        required this.harga,
        required this.waktuTunggu,
        required this.keterangan,
        required this.gambarProduk,
        required this.produkTersedia,
        required this.jumlahSelesai,
        required this.kategori,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        idProduk: json["id_produk"],
        namaProduk: json["nama_produk"],
        harga: json["harga"],
        waktuTunggu: json["waktu_tunggu"],
        keterangan: json["keterangan"],
        gambarProduk: json["gambar_produk"],
        produkTersedia: json["produk_tersedia"],
        jumlahSelesai: json["jumlah_selesai"],
        kategori: json["kategori"],
    );

    Map<String, dynamic> toJson() => {
        "id_produk": idProduk,
        "nama_produk": namaProduk,
        "harga": harga,
        "waktu_tunggu": waktuTunggu,
        "keterangan": keterangan,
        "gambar_produk": gambarProduk,
        "produk_tersedia": produkTersedia,
        "jumlah_selesai": jumlahSelesai,
        "kategori": kategori,
    };
}
