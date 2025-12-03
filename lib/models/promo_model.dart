// To parse this JSON data, do
//
//     final promoModel = promoModelFromJson(jsonString);

import 'dart:convert';

PromoModel promoModelFromJson(String str) => PromoModel.fromJson(json.decode(str));

String promoModelToJson(PromoModel data) => json.encode(data.toJson());

class PromoModel {
    bool success;
    List<Datum> data;

    PromoModel({
        required this.success,
        required this.data,
    });

    factory PromoModel.fromJson(Map<String, dynamic> json) => PromoModel(
        success: json["success"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    int idPromo;
    String namaPromo;
    int stokVoucher;
    String deskripsiPromo;
    String diskon;
    DateTime tglMulai;
    DateTime tglBerakhir;
    String jumlahBelanja;
    DateTime createdAt;
    DateTime updatedAt;

    Datum({
        required this.idPromo,
        required this.namaPromo,
        required this.stokVoucher,
        required this.deskripsiPromo,
        required this.diskon,
        required this.tglMulai,
        required this.tglBerakhir,
        required this.jumlahBelanja,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        idPromo: json["id_promo"],
        namaPromo: json["nama_promo"],
        stokVoucher: json["stok_voucher"],
        deskripsiPromo: json["deskripsi_promo"],
        diskon: json["diskon"],
        tglMulai: DateTime.parse(json["tgl_mulai"]),
        tglBerakhir: DateTime.parse(json["tgl_berakhir"]),
        jumlahBelanja: json["jumlah_belanja"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id_promo": idPromo,
        "nama_promo": namaPromo,
        "stok_voucher": stokVoucher,
        "deskripsi_promo": deskripsiPromo,
        "diskon": diskon,
        "tgl_mulai": tglMulai.toIso8601String(),
        "tgl_berakhir": tglBerakhir.toIso8601String(),
        "jumlah_belanja": jumlahBelanja,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
    };
}
