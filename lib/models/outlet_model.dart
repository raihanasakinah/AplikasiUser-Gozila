// // To parse this JSON data, do
// //
// //     final outletModel = outletModelFromJson(jsonString);

// import 'dart:convert';

// OutletModel outletModelFromJson(String str) => OutletModel.fromJson(json.decode(str));

// String outletModelToJson(OutletModel data) => json.encode(data.toJson());

// class OutletModel {
//     String message;
//     int selectedOutletId;
//     List<Outlet> outlets;

//     OutletModel({
//         required this.message,
//         required this.selectedOutletId,
//         required this.outlets,
//     });

//     factory OutletModel.fromJson(Map<String, dynamic> json) => OutletModel(
//         message: json["message"],
//         selectedOutletId: json["selected_outlet_id"],
//         outlets: List<Outlet>.from(json["outlets"].map((x) => Outlet.fromJson(x))),
//     );

//     Map<String, dynamic> toJson() => {
//         "message": message,
//         "selected_outlet_id": selectedOutletId,
//         "outlets": List<dynamic>.from(outlets.map((x) => x.toJson())),
//     };
// }

// class Outlet {
//     int idOutlet;
//     String namaOutlet;
//     String alamatOutlet;
//     int isActive;
//     DateTime createdAt;
//     DateTime updatedAt;

//     Outlet({
//         required this.idOutlet,
//         required this.namaOutlet,
//         required this.alamatOutlet,
//         required this.isActive,
//         required this.createdAt,
//         required this.updatedAt,
//     });

//     factory Outlet.fromJson(Map<String, dynamic> json) => Outlet(
//         idOutlet: json["id_outlet"],
//         namaOutlet: json["nama_outlet"],
//         alamatOutlet: json["alamat_outlet"],
//         isActive: json["is_active"],
//         createdAt: DateTime.parse(json["created_at"]),
//         updatedAt: DateTime.parse(json["updated_at"]),
//     );

//     Map<String, dynamic> toJson() => {
//         "id_outlet": idOutlet,
//         "nama_outlet": namaOutlet,
//         "alamat_outlet": alamatOutlet,
//         "is_active": isActive,
//         "created_at": createdAt.toIso8601String(),
//         "updated_at": updatedAt.toIso8601String(),
//     };
// }


// semua outlet
// To parse this JSON data, do
//
//     final outletModel = outletModelFromJson(jsonString);

import 'dart:convert';

OutletModel outletModelFromJson(String str) => OutletModel.fromJson(json.decode(str));

String outletModelToJson(OutletModel data) => json.encode(data.toJson());

class OutletModel {
    String message;
    int selectedOutletId;
    List<Outlet> outlets;

    OutletModel({
        required this.message,
        required this.selectedOutletId,
        required this.outlets,
    });

    factory OutletModel.fromJson(Map<String, dynamic> json) => OutletModel(
        message: json["message"],
        selectedOutletId: json["selected_outlet_id"],
        outlets: List<Outlet>.from(json["outlets"].map((x) => Outlet.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "selected_outlet_id": selectedOutletId,
        "outlets": List<dynamic>.from(outlets.map((x) => x.toJson())),
    };
}

class Outlet {
    int idOutlet;
    String namaOutlet;
    String alamatOutlet;
    bool isActive;
    String status;
    DateTime createdAt;
    DateTime updatedAt;

    Outlet({
        required this.idOutlet,
        required this.namaOutlet,
        required this.alamatOutlet,
        required this.isActive,
        required this.status,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Outlet.fromJson(Map<String, dynamic> json) => Outlet(
        idOutlet: json["id_outlet"],
        namaOutlet: json["nama_outlet"],
        alamatOutlet: json["alamat_outlet"],
        isActive: json["is_active"],
        status: json["status"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id_outlet": idOutlet,
        "nama_outlet": namaOutlet,
        "alamat_outlet": alamatOutlet,
        "is_active": isActive,
        "status": status,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
    };
}
