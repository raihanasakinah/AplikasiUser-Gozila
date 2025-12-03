import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gozila_user/screen_page/landing_page2.dart';
// import halaman login nanti di sini
// import 'login_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bg_gozila2.png', // gambar corndog sesuai gambar Anda
            fit: BoxFit.cover,
          ),

          // Layer gradasi gelap dari bawah
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Color.fromRGBO(0, 0, 0, 0.85), // sangat gelap di bawah
                  Color.fromRGBO(0, 0, 0, 0.36),
                  Color.fromRGBO(0, 0, 0, 0.3),
                  Color.fromRGBO(0, 0, 0, 0.05),
                  Colors.transparent, // transparan penuh di atas
                ],
                stops: [0.0, 0.2, 0.4, 0.7, 1.0],
              ),
            ),
          ),

          // Konten text dan tombol
          Positioned(
            bottom: 80,
            left: 24,
            right: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'Lapar',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    children: [
                      TextSpan(
                        text: '? Pesan Corndog Kesukaanmu Sekarang!',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Nikmati kemudahan memesan corndog favorit Anda',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: Arahkan ke halaman login
                      // Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginPage()));
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LandingPage2()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Lanjutkan',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
