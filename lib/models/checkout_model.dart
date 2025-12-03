// To parse this JSON data, do
//
//     final checkoutModel = checkoutModelFromJson(jsonString);

import 'dart:convert';

CheckoutModel checkoutModelFromJson(String str) => CheckoutModel.fromJson(json.decode(str));

String checkoutModelToJson(CheckoutModel data) => json.encode(data.toJson());

class CheckoutModel {
    String message;
    Data data;

    CheckoutModel({
        required this.message,
        required this.data,
    });

    factory CheckoutModel.fromJson(Map<String, dynamic> json) => CheckoutModel(
        message: json["message"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data.toJson(),
    };
}

class Data {
    Checkout checkout;
    List<Pesanan> pesanan;
    int waktuEstimasiAwal;
    int waktuEstimasiPalingLama;

    Data({
        required this.checkout,
        required this.pesanan,
        required this.waktuEstimasiAwal,
        required this.waktuEstimasiPalingLama,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        checkout: Checkout.fromJson(json["checkout"]),
        pesanan: List<Pesanan>.from(json["pesanan"].map((x) => Pesanan.fromJson(x))),
        waktuEstimasiAwal: json["waktu_estimasi_awal"],
        waktuEstimasiPalingLama: json["waktu_estimasi_paling_lama"],
    );

    Map<String, dynamic> toJson() => {
        "checkout": checkout.toJson(),
        "pesanan": List<dynamic>.from(pesanan.map((x) => x.toJson())),
        "waktu_estimasi_awal": waktuEstimasiAwal,
        "waktu_estimasi_paling_lama": waktuEstimasiPalingLama,
    };
}

class Checkout {
    int idCheckout;
    int idUser;
    int idOutlet;
    dynamic idPromo;
    String hargaSebelumDiskon;
    dynamic hargaSetelahDiskon;
    DateTime tglPemesanan;
    dynamic idStatus;
    DateTime createdAt;
    DateTime updatedAt;
    int ispaid;
    dynamic expTime;
    List<Pesanan> pesanans;

    Checkout({
        required this.idCheckout,
        required this.idUser,
        required this.idOutlet,
        required this.idPromo,
        required this.hargaSebelumDiskon,
        required this.hargaSetelahDiskon,
        required this.tglPemesanan,
        required this.idStatus,
        required this.createdAt,
        required this.updatedAt,
        required this.ispaid,
        required this.expTime,
        required this.pesanans,
    });

    factory Checkout.fromJson(Map<String, dynamic> json) => Checkout(
        idCheckout: json["id_checkout"],
        idUser: json["id_user"],
        idOutlet: json["id_outlet"],
        idPromo: json["id_promo"],
        hargaSebelumDiskon: json["harga_sebelum_diskon"],
        hargaSetelahDiskon: json["harga_setelah_diskon"],
        tglPemesanan: DateTime.parse(json["tgl_pemesanan"]),
        idStatus: json["id_status"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        ispaid: json["ispaid"],
        expTime: json["exp_time"],
        pesanans: List<Pesanan>.from(json["pesanans"].map((x) => Pesanan.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id_checkout": idCheckout,
        "id_user": idUser,
        "id_outlet": idOutlet,
        "id_promo": idPromo,
        "harga_sebelum_diskon": hargaSebelumDiskon,
        "harga_setelah_diskon": hargaSetelahDiskon,
        "tgl_pemesanan": tglPemesanan.toIso8601String(),
        "id_status": idStatus,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "ispaid": ispaid,
        "exp_time": expTime,
        "pesanans": List<dynamic>.from(pesanans.map((x) => x.toJson())),
    };
}

class Pesanan {
    int idPesanan;
    int idProduk;
    int idCheckout;
    int jumlahPesan;
    DateTime createdAt;
    DateTime updatedAt;
    Produk produk;

    Pesanan({
        required this.idPesanan,
        required this.idProduk,
        required this.idCheckout,
        required this.jumlahPesan,
        required this.createdAt,
        required this.updatedAt,
        required this.produk,
    });

    factory Pesanan.fromJson(Map<String, dynamic> json) => Pesanan(
        idPesanan: json["id_pesanan"],
        idProduk: json["id_produk"],
        idCheckout: json["id_checkout"],
        jumlahPesan: json["jumlah_pesan"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        produk: Produk.fromJson(json["produk"]),
    );

    Map<String, dynamic> toJson() => {
        "id_pesanan": idPesanan,
        "id_produk": idProduk,
        "id_checkout": idCheckout,
        "jumlah_pesan": jumlahPesan,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "produk": produk.toJson(),
    };
}

class Produk {
    int idProduk;
    String namaProduk;
    String harga;
    int waktuTunggu;
    String gambarProduk;
    int idKategori;
    String keterangan;
    int jumlahSelesai;
    int produkTersedia;
    DateTime createdAt;
    DateTime updatedAt;

    Produk({
        required this.idProduk,
        required this.namaProduk,
        required this.harga,
        required this.waktuTunggu,
        required this.gambarProduk,
        required this.idKategori,
        required this.keterangan,
        required this.jumlahSelesai,
        required this.produkTersedia,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Produk.fromJson(Map<String, dynamic> json) => Produk(
        idProduk: json["id_produk"],
        namaProduk: json["nama_produk"],
        harga: json["harga"],
        waktuTunggu: json["waktu_tunggu"],
        gambarProduk: json["gambar_produk"],
        idKategori: json["id_kategori"],
        keterangan: json["keterangan"],
        jumlahSelesai: json["jumlah_selesai"],
        produkTersedia: json["produk_tersedia"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id_produk": idProduk,
        "nama_produk": namaProduk,
        "harga": harga,
        "waktu_tunggu": waktuTunggu,
        "gambar_produk": gambarProduk,
        "id_kategori": idKategori,
        "keterangan": keterangan,
        "jumlah_selesai": jumlahSelesai,
        "produk_tersedia": produkTersedia,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
    };
}
