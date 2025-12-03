import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gozila_user/components/bottom_navigation.dart';
import 'package:gozila_user/screen_page/landing_page2.dart';
import 'package:gozila_user/services/api_service.dart'; // pastikan ini ada
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _phoneNumber = '';
  String? _birthday;
  String? profileUrl;
  File? _profileImage;

  final TextEditingController _nicknameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPhoneNumber();
    _loadProfileFromApi();
  }

  Future<void> _loadPhoneNumber() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _phoneNumber = prefs.getString('phone_number') ?? '';
    });
  }

  // Future<void> _loadProfileFromApi() async {
  //   final profile = await ApiService.getProfile();
  //   if (profile != null) {
  //     setState(() {
  //       _nicknameController.text = profile['username'] ?? '';
  //       _emailController.text = profile['email'] ?? '';
  //       _birthday = profile['tgl_lahir'];
  //       profileUrl = profile['gambar_user'];
  //     });
  //   }
  // }
  Future<void> _loadProfileFromApi() async {
    final profile = await ApiService.getProfile();
    if (profile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', profile['username'] ?? '');
      await prefs.setString('profile_image', profile['gambar_user'] ?? '');

      setState(() {
        _nicknameController.text = profile['username'] ?? '';
        _emailController.text = profile['email'] ?? '';
        _birthday = profile['tgl_lahir'];
        profileUrl = profile['gambar_user'];
      });
    }
  }

  Future<void> _pickBirthday() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthday =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfileData() async {
    bool success = await ApiService.updateProfile(
      username: _nicknameController.text,
      email: _emailController.text,
      tgl_lahir: _birthday,
      gambar_user: _profileImage,
    );

    // if (success) {
    //   _showSuccessDialog();
    // } else {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text('Gagal menyimpan profil')),
    //   );
    // }
    if (success) {
      // simpan data terbaru ke SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', _nicknameController.text);
      if (_profileImage != null) {
        await prefs.setString('profile_image', _profileImage!.path);
      } else if (profileUrl != null) {
        await prefs.setString('profile_image', profileUrl!);
      }

      _showSuccessDialog();
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('phone_number');

    Navigator.pushNamedAndRemoveUntil(context, '/landing', (route) => false);
  }

//   Future<void> _confirmLogout() async {
//   final confirmed = await showDialog(
//     context: context,
//     builder: (_) => AlertDialog(
//       title: Text('Logout'),
//       content: Text('Yakin ingin logout?'),
//       actions: [
//         TextButton(
//           child: Text('Batal'),
//           onPressed: () => Navigator.pop(context, false),
//         ),
//         TextButton(
//           child: Text('Logout'),
//           onPressed: () => Navigator.pop(context, true),
//         ),
//       ],
//     ),
//   );

//   if (confirmed == true) {
//     handleLogout(context);
//   }
// }
  Future<void> _showLogoutDialog() async {
    final confirmed = await showDialog(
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
                    "Keluar dari akun?",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Kamu yakin ingin logout dari akun ini?",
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
                            "Batal aja",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            "Logout",
                            style: TextStyle(fontSize: 12, color: Colors.white),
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
                  'assets/logout.gif',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      handleLogout(context);
    }
  }

//   void handleLogout(BuildContext context) async {
//   print("Mulai logout...");
//   await ApiService.logout();
//   print("Logout selesai, pindah ke login screen");

//   Navigator.pushAndRemoveUntil(
//     context,
//     MaterialPageRoute(builder: (_) => LandingPage2()),
//     (route) => false,
//   );
// }
  void handleLogout(BuildContext context) async {
    print("🔴 handleLogout dipanggil");
    await ApiService.logout();
    print("🟢 Selesai logout dari server, hapus token dan redirect");

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LandingPage2()),
      (route) => false,
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 40),
              padding: const EdgeInsets.only(
                  top: 60, left: 20, right: 20, bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    "Berhasil!",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Data berhasil disimpan",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: ClipOval(
                child: SizedBox(
                  height: 80,
                  width: 80,
                  child: Image.asset(
                    'assets/success_anim.gif',
                    fit: BoxFit.cover,
                  ),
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
    ImageProvider imageProvider;
    if (_profileImage != null) {
      imageProvider = FileImage(_profileImage!);
    } else if (profileUrl != null && profileUrl!.isNotEmpty) {
      imageProvider = NetworkImage(profileUrl!);
    } else {
      imageProvider = AssetImage('assets/profile_default.jpg');
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(90),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: Image.asset(
                      'assets/Back.png',
                      width: 24,
                      height: 24,
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => BottomNavigationPage()),
                      );
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'My Profile',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Opacity(opacity: 0, child: Icon(Icons.arrow_back)),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: imageProvider,
                    backgroundColor: Colors.grey.shade300,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade300,
                        ),
                        child: Icon(Icons.camera_alt, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
            buildLabel("Username *"),
            buildTextField(_nicknameController, "Enter your username"),
            buildLabel("Email *"),
            buildTextField(_emailController, "Enter your email"),
            buildLabel("Birthday"),
            buildBirthdayPicker(),
            buildLabel("Phone Number"),
            buildStaticField(_phoneNumber ?? ""),
            SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _showLogoutDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child:
                        Text("Logout", style: TextStyle(color: Colors.white)),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveProfileData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child:
                        Text("Simpan", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Text(text, style: TextStyle(fontSize: 14)),
      ),
    );
  }

  Widget buildStaticField(String value) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Text(
        value,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller, String hintText) {
    return Container(
      padding: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
        ),
        style: TextStyle(fontSize: 16),
      ),
    );
  }

  Widget buildBirthdayPicker() {
    return GestureDetector(
      onTap: _pickBirthday,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _birthday ?? "Select your birthday",
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            Icon(Icons.calendar_today, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
