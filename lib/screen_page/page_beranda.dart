import 'package:flutter/material.dart';
import 'package:gozila_user/screen_page/cart_page.dart';
import 'package:gozila_user/screen_page/page_detailmenu.dart';
// import 'package:gozila_user/services/cart_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:intl/intl.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
import 'page_profile.dart';
// import 'page_detailmenu.dart';
import 'package:gozila_user/services/api_service.dart';

String formatRupiah(int angka) {
  return "Rp ${angka.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? nickname;
  String? phone_number;
  String? profile_image;
  int cartItemCount = 0;

  List<Map<String, dynamic>> kategoris = [];
  int selectedKategoriIndex = 0;
  List<Map<String, dynamic>> semuaProduk = [];

  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  final currencyFormatter =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final ScrollController _menuBaruController = ScrollController();
  final ScrollController _rekomendasiController = ScrollController();

  // variabel baru
  // List<dynamic> menuBaru = [];
  // List<dynamic> rekomendasi = [];
  // List<dynamic> semuaMenu = [];

  

  @override
  void initState() {
    super.initState();
    loadUserData();
    // loadCartCount();
    loadCartCountFromAPI();
    fetchKategoris();
    fetchProduk(); // ← untuk fetch produk dari API
    refreshCartCount();
  }

  @override
  void dispose() {
    _menuBaruController.dispose();
    _rekomendasiController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshCartCount() async {
  final count = await ApiService.getCartItemCount();
  setState(() {
    cartItemCount = count;
  });
}

  // method untuk fetch kategori

  Future<void> fetchKategoris() async {
    try {
      final data = await ApiService.fetchCategories();
      print("Dapat kategori: $data");
      setState(() {
        kategoris = data;
      });
    } catch (e) {
      print("Error fetch kategori: $e");
    }
  }

// method untuk fetch menu
//   Future<void> fetchMenus() async {
//   try {
//     final baruRes = await http.get(Uri.parse('http://127.0.0.1:8000/api/produk/menu-baru'));
//     final rekomRes = await http.get(Uri.parse('http://127.0.0.1:8000/api/produk/rekomendasi'));
//     final allRes = await http.get(Uri.parse('http://127.0.0.1:8000/api/produk/all'));

//     if (baruRes.statusCode == 200 &&
//         rekomRes.statusCode == 200 &&
//         allRes.statusCode == 200) {
//       setState(() {
//         menuBaru = json.decode(baruRes.body);
//         rekomendasi = json.decode(rekomRes.body);
//         semuaMenu = json.decode(allRes.body);
//       });
//     }
//   } catch (e) {
//     print("Gagal fetch produk: $e");
//   }
// }

  Future<void> fetchProduk() async {
    // try {
    //   final produkList = await ApiService.fetchProducts(); // kita buat method ini nanti
    //   setState(() {
    //     semuaProduk = produkList;
    //   });
    // } catch (e) {
    //   print("Gagal fetch produk: $e");
    // }
    try {
      final produkList = await ApiService.fetchProducts();

      // 👉 Tambahkan ini untuk debug isi produk
      if (produkList.isNotEmpty) {
        print("Sample Produk: ${produkList.first}");
      } else {
        print("Produk kosong.");
      }

      setState(() {
        semuaProduk = produkList;
      });
    } catch (e) {
      print("Gagal fetch produk: $e");
    }
  }

  // Future<void> loadUserData() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     nickname = prefs.getString('username');
  //     phone_number = prefs.getString('phone_number');
  //     profile_image = prefs.getString('profile_image');
  //   });
  // }
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedUsername = prefs.getString('username');
    final savedPhone = prefs.getString('phone_number');
    final savedProfileImage = prefs.getString('profile_image');

    setState(() {
      nickname = (savedUsername != null && savedUsername.isNotEmpty)
          ? savedUsername
          : savedPhone;
      phone_number = savedPhone;
      profile_image = savedProfileImage;
    });
  }

  // Future<void> loadCartCount() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     cartItemCount = prefs.getInt('cart_count') ?? 0;
  //   });
  // }

  Future<void> loadCartCountFromAPI() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    try {
      final count = await ApiService.getCartItemCount();
      print("💬 Jumlah item di keranjang: $count");

      setState(() {
        cartItemCount = count;
      });
    } catch (e) {
      print('Error ambil jumlah keranjang: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = (nickname != null && nickname!.isNotEmpty)
        ? nickname
        : (phone_number ?? 'Guest');

    // final selectedKategoriId = kategoris[selectedKategoriIndex]['id_kategori'];

    // ✅ Tambahkan pengecekan jika list kategoris masih kosong
    if (kategoris.isEmpty || selectedKategoriIndex >= kategoris.length) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
// final filteredProduk = semuaProduk
//     .where((p) => p['kategori'] == selectedKategoriId)
//     .toList();
    // final filteredProduk = selectedKategoriId != null
    //     ? semuaProduk
    //         .where((p) =>
    //             p['kategori'] ==
    //             kategoris[selectedKategoriIndex]['nama_kategori'])
    //         .toList()
    //     : semuaProduk;
    final filteredProduk = semuaProduk.where((p) {
      final matchKategori =
          p['kategori'] == kategoris[selectedKategoriIndex]['nama_kategori'];
      final matchSearch = p['nama_produk'].toLowerCase().contains(searchQuery);
      return matchKategori && matchSearch;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      text: 'Hello, ',
                      style: TextStyle(color: Colors.black, fontSize: 20),
                      children: [
                        TextSpan(
                          text: displayName,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      // GestureDetector(
                      //   onTap: () async {
                      //     // Navigasi ke halaman keranjang
                      //     await Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //           builder: (_) => CartPage()), // halaman tujuan
                      //     );
                      //     loadCartCountFromAPI(); // refresh count setelah kembali
                      //   },
                      //   child: Stack(
                      //     children: [
                      //       Icon(Icons.shopping_cart_outlined, size: 28),
                      //       if (cartItemCount > 0)
                      //         Positioned(
                      //           top: 0,
                      //           right: 0,
                      //           child: CircleAvatar(
                      //             radius: 8,
                      //             backgroundColor: Colors.red,
                      //             child: Text(
                      //               cartItemCount.toString(),
                      //               style: TextStyle(
                      //                   color: Colors.white, fontSize: 10),
                      //             ),
                      //           ),
                      //         ),
                      //     ],
                      //   ),
                      // ),
                      GestureDetector(
  onTap: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CartPage()),
    );
    loadCartCountFromAPI(); // <-- refresh jumlah setelah kembali
  },
  child: Stack(
    clipBehavior: Clip.none,
    children: [
      Icon(Icons.shopping_cart_outlined, size: 28),
      if (cartItemCount > 0)
  Positioned(
    top: 0,
    right: 0,
    child: Container(
      padding: EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1),
      ),
      constraints: BoxConstraints(minWidth: 16, minHeight: 16),
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: 300),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Text(
          '$cartItemCount',
          key: ValueKey<int>(cartItemCount),
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  ),

    ],
  ),
),

                      SizedBox(width: 10),
                      GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ProfilePage()),
                          );
                          loadUserData();
                        },
                        child: CircleAvatar(
                          radius: 18,
                          // backgroundImage: profile_image != null &&
                          //         profile_image!.isNotEmpty
                          //     ? FileImage(File(profile_image!))
                          //     : AssetImage('assets/profile_default.jpg')
                          //         as ImageProvider,
                          backgroundImage: (profile_image != null &&
                                  profile_image!.isNotEmpty)
                              ? (profile_image!.startsWith('http')
                                  ? NetworkImage(profile_image!)
                                  : FileImage(File(profile_image!))
                                      as ImageProvider)
                              : AssetImage('assets/profile_default.jpg'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text("Mau makan apa hari ini?"),
              SizedBox(height: 15),

              // Search
              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: "Cari makanan...",
                  suffixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 16,),
                  fillColor: Colors.grey.shade200,
                  filled: true,
                ),
              ),

              SizedBox(height: 20),

              // Chips kategori
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(kategoris.length, (index) {
                    final kategori = kategoris[index];
                    final isSelected = selectedKategoriIndex == index;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedKategoriIndex = index;
                          });
                        },
                        child: categoryChip(
                          kategori['nama_kategori'],
                          kategori['gambar_kategori'],
                          isSelected,
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // SingleChildScrollView(
              //   scrollDirection: Axis.horizontal,
              //   child: Row(
              //     children: List.generate(kategoris.length, (index) {
              //       final kategori = kategoris[index];
              //       final isSelected = selectedKategoriIndex == index;

              //       return Padding(
              //         padding: const EdgeInsets.only(right: 8),
              //         child: GestureDetector(
              //           onTap: () {
              //             setState(() {
              //               selectedKategoriIndex = index;
              //             });
              //           },
              //           child: categoryChip(
              //             kategori['nama_kategori'],
              //             kategori['gambar_kategori'],
              //             isSelected,
              //           ),
              //         ),
              //       );
              //     }),
              //   ),
              // ),

              SizedBox(height: 30),

              // Chips dinamis dari database
              // SingleChildScrollView(
              //   scrollDirection: Axis.horizontal,
              //   child: Row(
              //     children: List.generate(kategoris.length, (index) {
              //       final kategori = kategoris[index];
              //       return Padding(
              //         padding: const EdgeInsets.only(right: 8.0),
              //         child: categoryChip(
              //           kategori['nama_kategori'],
              //           kategori['gambar_kategori'],
              //           selectedKategoriIndex == index,
              //           () {
              //             setState(() => selectedKategoriIndex = index);
              //           },
              //         ),
              //       );
              //     }),
              //   ),
              // ),
              // SizedBox(height: 30),

//               sectionTitle("Menu Baru"),
//               SizedBox(height: 300, // Sesuaikan tinggi container
//   child: GridView.count(
//     scrollDirection: Axis.horizontal,
//     crossAxisCount: 2,
//     childAspectRatio: 0.75,
//     mainAxisSpacing: 10,
//     crossAxisSpacing: 10,
//     children: filteredProduk.map((produk) => menuCard(produk)).toList(),
//   ),
// ),

//               SizedBox(height: 30),

//               sectionTitle("Rekomendasi"),
// SizedBox(height: 300,
//   child: GridView.count(
//     scrollDirection: Axis.horizontal,
//     crossAxisCount: 2,
//     childAspectRatio: 0.75,
//     mainAxisSpacing: 10,
//     crossAxisSpacing: 10,
//     children: semuaProduk
//         .where((p) => (p['jumlah_selesai'] ?? 0) > 10)
//         .map((p) => menuCard(p))
//         .toList(),
//   ),
// ),
// === Section Menu Baru ===
              // sectionTitle("Menu Baru"),
              // SizedBox(height: 16),
              // SizedBox(
              //   height: 290,
              //   child: ListView.builder(
              //     scrollDirection: Axis.horizontal,
              //     itemCount: filteredProduk.length,
              //     itemBuilder: (context, index) {
              //       return SizedBox(
              //         width: 170,
              //         child: Padding(
              //           padding: const EdgeInsets.only(right: 14),
              //           child: menuCard(filteredProduk[index]),
              //         ),
              //       );
              //     },
              //   ),
              // ),
              // === Section Menu Baru ===
              sectionTitle("Menu Baru", () {
                _menuBaruController.animateTo(
                  _menuBaruController.position.maxScrollExtent,
                  duration: Duration(milliseconds: 500),
                  curve: Curves.easeOut,
                );
              }),
              SizedBox(height: 16),
              SizedBox(
                height: 290,
                child: ListView.builder(
                  controller: _menuBaruController,
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredProduk.length,
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: 170,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: menuCard(filteredProduk[index]),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 30),

// === Section Rekomendasi ===
// === Section Rekomendasi ===
              sectionTitle("Rekomendasi", () {
                _rekomendasiController.animateTo(
                  _rekomendasiController.position.maxScrollExtent,
                  duration: Duration(milliseconds: 500),
                  curve: Curves.easeOut,
                );
              }),
              SizedBox(height: 16),
              SizedBox(
                height: 290,
                child: ListView.builder(
                  controller: _rekomendasiController,
                  scrollDirection: Axis.horizontal,
                  itemCount: semuaProduk
                      .where((p) => (p['jumlah_selesai'] ?? 0) > 10)
                      .length,
                  itemBuilder: (context, index) {
                    final rekomProduk = semuaProduk
                        .where((p) => (p['jumlah_selesai'] ?? 0) > 10)
                        .toList()[index];
                    return SizedBox(
                      width: 170,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: menuCard(rekomProduk),
                      ),
                    );
                  },
                ),
              ),
              // sectionTitle("Rekomendasi"),
              // SizedBox(height: 16),
              // SizedBox(
              //   height: 270,
              //   child: ListView.builder(
              //     scrollDirection: Axis.horizontal,
              //     itemCount: semuaProduk
              //         .where((p) => (p['jumlah_selesai'] ?? 0) > 10)
              //         .length,
              //     itemBuilder: (context, index) {
              //       final rekomProduk = semuaProduk
              //           .where((p) => (p['jumlah_selesai'] ?? 0) > 10)
              //           .toList()[index];

              //       return SizedBox(
              //         width: 170,
              //         child: Padding(
              //           padding: const EdgeInsets.only(right: 14),
              //           child: menuCard(rekomProduk),
              //         ),
              //       );
              //     },
              //   ),
              // ),

              // Row(
              //   children: [
              //     Expanded(child: menuCard("assets/corndog1.jpg")),
              //     SizedBox(width: 10),
              //     Expanded(child: menuCard("assets/corndog2.jpg")),
              //   ],
              // ),
              // SizedBox(height: 30),

              // sectionTitle("Rekomendasi"),
              // SizedBox(height: 30),
              // Row(
              //   children: [
              //     Expanded(child: menuCard("assets/corndog1.jpg")),
              //     SizedBox(width: 10),
              //     Expanded(child: menuCard("assets/corndog2.jpg")),
              //   ],
              // ),
              // SizedBox(height: 30),

              // sectionTitle("Semua menu"),
              // SizedBox(height: 30),
              // Row(
              //   children: [
              //     Expanded(child: menuCard("assets/corndog1.jpg")),
              //     SizedBox(width: 10),
              //     Expanded(child: menuCard("assets/corndog2.jpg")),
              //   ],
              // ),

              // sectionTitle("Menu Baru"),
              // SizedBox(height: 10),
              // menuList(menuBaru),

              // sectionTitle("Rekomendasi"),
              // SizedBox(height: 10),
              // menuList(rekomendasi),

              // sectionTitle("Semua Menu"),
              // SizedBox(height: 10),
              // menuList(semuaMenu),
            ],
          ),
        ),
      ),
    );
  }

  // Section title dengan callback scroll
  Widget sectionTitle(String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.orange,
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        InkWell(
          onTap: onTap,
          child: Text(
            "Lihat Menu >",
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  // Widget categoryChip(String label, String imagePath, bool isSelected) {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //     decoration: BoxDecoration(
  //       color: isSelected ? Colors.orange : Colors.white,
  //       borderRadius: BorderRadius.circular(20),
  //       border: Border.all(color: Colors.grey.shade300),
  //     ),
  //     child: Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         CircleAvatar(
  //           backgroundImage: AssetImage(imagePath),
  //           radius: 12,
  //         ),
  //         SizedBox(width: 6),
  //         Text(
  //           label,
  //           style: TextStyle(
  //             color: isSelected ? Colors.white : Colors.black,
  //             fontSize: 13,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget categoryChip(String label, String imageUrl, bool isSelected) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? Colors.orange : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(imageUrl),
            radius: 12,
          ),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // Widget categoryChip(String label, String imageFileName, bool isSelected, VoidCallback onTap) {
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Container(
  //       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //       decoration: BoxDecoration(
  //         color: isSelected ? Colors.orange : Colors.white,
  //         borderRadius: BorderRadius.circular(20),
  //         border: Border.all(color: Colors.grey.shade300),
  //       ),
  //       child: Row(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           CircleAvatar(
  //             backgroundImage: NetworkImage(
  //               'http://127.0.0.1:8000/storage/kategori/$imageFileName',
  //             ),
  //             radius: 12,
  //           ),
  //           SizedBox(width: 6),
  //           Text(
  //             label,
  //             style: TextStyle(
  //               color: isSelected ? Colors.white : Colors.black,
  //               fontSize: 13,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  //   Widget menuList(List<dynamic> items) {
  //   return items.isEmpty
  //       ? Text("Tidak ada data.")
  //       : SingleChildScrollView(
  //           scrollDirection: Axis.horizontal,
  //           child: Row(
  //             children: items.map((produk) {
  //               return Padding(
  //                 padding: const EdgeInsets.only(right: 10),
  //                 child: menuCard(produk),
  //               );
  //             }).toList(),
  //           ),
  //         );
  // }

  // Widget menuCard(String imagePath) {
  //   return GestureDetector(
  //     onTap: () {
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (_) => const MenuDetailPage(
  //               // imageUrl: 'assets/corndog1.jpg',
  //               // name: 'Corndog Mozarella',
  //               // description: 'Lorem ipsum dolor sit amet...',
  //               // price: 13000,
  //               ),
  //         ),
  //       );
  //     },
  //     child: Stack(
  //       clipBehavior: Clip.none,
  //       children: [
  //         Container(
  //           margin: EdgeInsets.only(top: 40),
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(16),
  //             boxShadow: [
  //               BoxShadow(
  //                 color: Colors.black12,
  //                 blurRadius: 6,
  //                 offset: Offset(0, 3),
  //               ),
  //             ],
  //           ),
  //           padding: EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 16),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Center(
  //                 child: Column(
  //                   children: [
  //                     Text(
  //                       "Corndog Mozarella",
  //                       style: TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 16,
  //                       ),
  //                       textAlign: TextAlign.center,
  //                     ),
  //                     SizedBox(height: 4),
  //                     Text(
  //                       "Original Mozarella",
  //                       style: TextStyle(
  //                         color: Colors.grey,
  //                         fontSize: 13,
  //                       ),
  //                       textAlign: TextAlign.center,
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               SizedBox(height: 12),
  //               Divider(color: Colors.grey.shade300, thickness: 1),
  //               SizedBox(height: 12),
  //               Center(
  //                 child: Column(
  //                   children: [
  //                     Text(
  //                       "Rp 13.000",
  //                       style: TextStyle(
  //                         color: Colors.black,
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 18,
  //                       ),
  //                     ),
  //                     SizedBox(height: 8),
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.center,
  //                       children: [
  //                         _smallIconButton(Icons.remove),
  //                         SizedBox(width: 8),
  //                         Text("1", style: TextStyle(fontSize: 14)),
  //                         SizedBox(width: 8),
  //                         _smallIconButton(Icons.add),
  //                       ],
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //         Positioned(
  //           top: 0,
  //           left: 40,
  //           right: 40,
  //           child: CircleAvatar(
  //             radius: 40,
  //             backgroundImage: AssetImage(imagePath),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget menuCard(Map<String, dynamic> produk) {
    final String imageUrl = produk['gambar_produk'];
    final bool tersedia = produk['produk_tersedia'] == true;

    Widget cardContent = Opacity(
      opacity: tersedia ? 1.0 : 0.5,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 240,
            width: 180,
            margin: EdgeInsets.only(top: 50),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 40),
                Text(
                  produk['nama_produk'],
                  style: TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Text(
                  produk['keterangan'] ?? '',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),

                // ⬇ Tambahkan Spacer di sini untuk dorong harga ke bawah
                Spacer(),

                Divider(color: Colors.grey.shade300, thickness: 1),
                SizedBox(height: 8),
                Text(
                  formatRupiah(produk['harga']),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),

                tersedia
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _smallIconButton(Icons.remove),
                          SizedBox(width: 8),
                          Text("1", style: TextStyle(fontSize: 14)),
                          SizedBox(width: 8),
                          _smallIconButton(Icons.add),
                        ],
                      )
                    : Text("Out of stock", style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 30,
            right: 30,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white,
              backgroundImage: NetworkImage(imageUrl),
            ),
          ),

//           // ✅ Badge Best Seller (berlaku di semua tempat)
// if ((produk['jumlah_selesai'] ?? 0) > 10)
//   Positioned(
//     top: 8,
//     left: 8,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: Colors.red,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: const Text(
//         "Best Seller",
//         style: TextStyle(
//           color: Colors.white,
//           fontSize: 10,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     ),
//   ),
// ✅ Badge Best Seller dengan ikon jempol
if ((produk['jumlah_selesai'] ?? 0) > 10)
  Positioned(
    top: 8,
    left: 8,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(
            Icons.thumb_up,
            color: Colors.white,
            size: 12,
          ),
          SizedBox(width: 4),
          Text(
            "Best Seller",
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  ),


        ],
      ),
    );

    // ⛳️ Wrap only if produk tersedia
    return tersedia
        ? GestureDetector(
            onTap: () {
              if (tersedia) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MenuDetailPage(
                      produk: produk,
                      // onCartChanged: loadCartCountFromAPI,
                      onCartChanged: refreshCartCount,
                    ),
                  ),
                );
              }
            },
            child: cardContent,
          )
        : cardContent;
  }

  //   Widget menuCard(dynamic produk) {
  //   String imageUrl = 'http://127.0.0.1:8000/storage/produk/${produk['gambar_produk']}';
  //   return GestureDetector(
  //     onTap: () {
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (_) => MenuDetailPage(
  //             // kirim data jika dibutuhkan
  //           ),
  //         ),
  //       );
  //     },
  //     child: Stack(
  //       clipBehavior: Clip.none,
  //       children: [
  //         Container(
  //           width: 160,
  //           margin: EdgeInsets.only(top: 40),
  //           decoration: BoxDecoration(
  //             color: Colors.white,
  //             borderRadius: BorderRadius.circular(16),
  //             boxShadow: [
  //               BoxShadow(
  //                 color: Colors.black12,
  //                 blurRadius: 6,
  //                 offset: Offset(0, 3),
  //               ),
  //             ],
  //           ),
  //           padding: EdgeInsets.only(top: 50, left: 12, right: 12, bottom: 16),
  //           child: Column(
  //             children: [
  //               Text(
  //                 produk['nama_produk'],
  //                 style: TextStyle(fontWeight: FontWeight.bold),
  //                 textAlign: TextAlign.center,
  //               ),
  //               SizedBox(height: 4),
  //               Text(
  //                 produk['deskripsi'] ?? '',
  //                 style: TextStyle(color: Colors.grey, fontSize: 12),
  //                 textAlign: TextAlign.center,
  //                 maxLines: 2,
  //               ),
  //               SizedBox(height: 10),
  //               Text(
  //                 "Rp ${produk['harga']}",
  //                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //               ),
  //             ],
  //           ),
  //         ),
  //         Positioned(
  //           top: 0,
  //           left: 20,
  //           right: 20,
  //           child: CircleAvatar(
  //             radius: 40,
  //             backgroundImage: NetworkImage(imageUrl),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _smallIconButton(IconData icon) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: Colors.orange,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          icon,
          size: 14,
          color: Colors.white,
        ),
      ),
    );
  }
}
