// To parse this JSON data, do
//
//     final historyModel = historyModelFromJson(jsonString);

import 'dart:convert';

HistoryModel historyModelFromJson(String str) => HistoryModel.fromJson(json.decode(str));

String historyModelToJson(HistoryModel data) => json.encode(data.toJson());

class HistoryModel {
    String message;
    List<Datum> data;

    HistoryModel({
        required this.message,
        required this.data,
    });

    factory HistoryModel.fromJson(Map<String, dynamic> json) => HistoryModel(
        message: json["message"],
        // data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        data: (json["data"] as List? ?? [])
            .map((x) => Datum.fromJson(x))
            .toList(),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        // "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "data": data.map((x) => x.toJson()).toList(),
    };
}

class Datum {
    Checkout checkout;
    List<Pesanan> pesanans;

    Datum({
        required this.checkout,
        required this.pesanans,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        checkout: Checkout.fromJson(json["checkout"]),
        // pesanans: List<Pesanan>.from(json["pesanans"].map((x) => Pesanan.fromJson(x))),
        pesanans: (json["pesanans"] as List? ?? [])
            .map((x) => Pesanan.fromJson(x))
            .toList(),
    );

    Map<String, dynamic> toJson() => {
        "checkout": checkout.toJson(),
        // "pesanans": List<dynamic>.from(pesanans.map((x) => x.toJson())),
         "pesanans": pesanans.map((x) => x.toJson()).toList(),
    };
}

class Checkout {
    int idCheckout;
    DateTime tglPemesanan;
    String waktuDisplay;
    String statusPengambilan;
    int totalBayar;

    Checkout({
        required this.idCheckout,
        required this.tglPemesanan,
        required this.waktuDisplay,
        required this.statusPengambilan,
        required this.totalBayar,
    });

    // --- Tambahkan helper ini ---
  static DateTime _parseServerTimeToJakarta(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return DateTime.now();

    // normalisasi format "YYYY-MM-DD HH:mm:ss" -> ISO
    final norm = s.contains('T') ? s : s.replaceFirst(' ', 'T');

    try {
      final dt = DateTime.parse(norm); // bisa UTC / dengan offset / tanpa offset
      final hasExplicitOffset =
          RegExp(r'(Z|[+\-]\d{2}:\d{2})$').hasMatch(norm);

      if (dt.isUtc || hasExplicitOffset) {
        // Jika server memberi UTC/offset, cukup konversi ke lokal perangkat
        return dt.toLocal();
      } else {
        // String TANPA offset -> anggap ini waktu di server (WIB/UTC+7)
        // Sesuaikan ke WIB terlepas dari zona perangkat
        const wibOffset = Duration(hours: 7);
        final deviceOffset = DateTime.now().timeZoneOffset;
        final diff = wibOffset - deviceOffset;
        return dt.add(diff);
      }
    } catch (_) {
      return DateTime.now();
    }
  }

    // factory Checkout.fromJson(Map<String, dynamic> json) => Checkout(
    //     idCheckout: json["id_checkout"],
    //     tglPemesanan: DateTime.parse(json["tgl_pemesanan"]),
    //     waktuDisplay: json["waktu_display"],
    //     statusPengambilan: json["status_pengambilan"],
    //     totalBayar: json["total_bayar"],
    // );
    factory Checkout.fromJson(Map<String, dynamic> json) => Checkout(
        idCheckout: json["id_checkout"] ?? 0,
        tglPemesanan: DateTime.tryParse(json["tgl_pemesanan"] ?? '')?.toLocal() ??
            DateTime.now(),
        waktuDisplay: json["waktu_display"] ?? '',
        statusPengambilan: json["status_pengambilan"] ?? 'Ambil ditempat',
        totalBayar: (json["total_bayar"] is int)
            ? json["total_bayar"]
            : int.tryParse("${json["total_bayar"] ?? 0}") ?? 0,
      );

    // Map<String, dynamic> toJson() => {
    //     "id_checkout": idCheckout,
    //     "tgl_pemesanan": tglPemesanan.toIso8601String(),
    //     "waktu_display": waktuDisplay,
    //     "status_pengambilan": statusPengambilan,
    //     "total_bayar": totalBayar,
    // };
    Map<String, dynamic> toJson() => {
        "id_checkout": idCheckout,
        "tgl_pemesanan": tglPemesanan.toIso8601String(),
        "waktu_display": waktuDisplay,
        "status_pengambilan": statusPengambilan,
        "total_bayar": totalBayar,
      };
}

class Pesanan {
    int jumlahPesan;
    Produk produk;

    Pesanan({
        required this.jumlahPesan,
        required this.produk,
    });

    // factory Pesanan.fromJson(Map<String, dynamic> json) => Pesanan(
    //     jumlahPesan: json["jumlah_pesan"],
    //     produk: Produk.fromJson(json["produk"]),
    // );

    // Map<String, dynamic> toJson() => {
    //     "jumlah_pesan": jumlahPesan,
    //     "produk": produk.toJson(),
    // };
    factory Pesanan.fromJson(Map<String, dynamic> json) => Pesanan(
        jumlahPesan: (json["jumlah_pesan"] is int)
            ? json["jumlah_pesan"]
            : int.tryParse("${json["jumlah_pesan"] ?? 0}") ?? 0,
        produk: Produk.fromJson(json["produk"] ?? {}),
      );

  Map<String, dynamic> toJson() => {
        "jumlah_pesan": jumlahPesan,
        "produk": produk.toJson(),
      };
}

class Produk {
    int idProduk; 
    String namaProduk;
    int harga;
    String gambarProduk;
    String? keterangan; 
    int? waktuTunggu; 

    Produk({
        required this.idProduk,
        required this.namaProduk,
        required this.harga,
        required this.gambarProduk,
        this.keterangan,
        this.waktuTunggu,
    });

    // factory Produk.fromJson(Map<String, dynamic> json) => Produk(
    //     namaProduk: json["nama_produk"],
    //     harga: json["harga"],
    //     gambarProduk: json["gambar_produk"],
    // );

    // Map<String, dynamic> toJson() => {
    //     "nama_produk": namaProduk,
    //     "harga": harga,
    //     "gambar_produk": gambarProduk,
    // };
    factory Produk.fromJson(Map<String, dynamic> json) => Produk(
  // Ambil id dari id_produk | id | idProduct, lalu parse aman
  idProduk: (json['id_produk'] is int)
      ? json['id_produk']
      : int.tryParse('${json['id_produk'] ?? json['id'] ?? json['idProduct'] ?? 0}') ?? 0,

  namaProduk: (json['nama_produk'] ?? 'Produk').toString(),

  harga: (json['harga'] is int)
      ? json['harga']
      : int.tryParse('${json['harga'] ?? 0}') ?? 0,

  gambarProduk: (json['gambar_produk'] ?? json['image'] ?? '').toString(),

  // Beberapa backend pakai 'keterangan' / 'deskripsi'
  keterangan: (json.containsKey('keterangan') ? json['keterangan'] : json['deskripsi'])?.toString(),

  waktuTunggu: (json['waktu_tunggu'] is int)
      ? json['waktu_tunggu']
      : int.tryParse('${json['waktu_tunggu'] ?? 0}'),
);


  Map<String, dynamic> toJson() => {
        "id_produk": idProduk,
        "nama_produk": namaProduk,
        "harga": harga,
        "gambar_produk": gambarProduk,
        "keterangan": keterangan,
        "waktu_tunggu": waktuTunggu,
      };
}
