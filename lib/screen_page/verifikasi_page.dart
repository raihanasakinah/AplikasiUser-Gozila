import 'package:flutter/material.dart';
// import 'package:gozila_user/screen_page/page_profile.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'otp_input_page.dart'; // halaman OTP input setelah kirim

class VerifikasiPage extends StatelessWidget {
  final String phoneNumber;

  const VerifikasiPage({super.key, required this.phoneNumber});

  Future<void> _sendOtp(BuildContext context, String method) async {
    final uri = Uri.parse('https://yourapi.com/send-otp'); // Ganti dengan URL backend kamu

    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone': phoneNumber,
          'via': method, // "sms" atau "wa"
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final success = result['success'] ?? false;

        if (success) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OTPInputPage(phoneNumber: phoneNumber),
            ),
          );
        } else {
          _showError(context, result['message'] ?? 'Gagal mengirim OTP.');
        }
      } else {
        _showError(context, 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      _showError(context, 'Terjadi kesalahan: $e');
    }
  }

  void _showError(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Gagal"),
        content: Text(message),
        actions: [
          TextButton(
            // onPressed: () => Navigator.pop(context),
            onPressed: () {
              Navigator.pushReplacement(
                        context,
                        // MaterialPageRoute(builder: (context) => ProfilePage()),
                        MaterialPageRoute(builder: (context) => OTPInputPage(phoneNumber: '+6281267398463',)),
                      );
            },
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Custom AppBar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    offset: Offset(0, 2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Verifikasi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Verifikasi via SMS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: OutlinedButton(
                onPressed: () => _sendOtp(context, 'sms'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.orange),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                ),
                child: Row(
                  children: [
                    Image.asset('assets/sms.png', width: 24, height: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Verifikasi dengan SMS",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black)),
                          const SizedBox(height: 4),
                          Text("ke $phoneNumber",
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Verifikasi via WhatsApp
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OutlinedButton(
                onPressed: () => _sendOtp(context, 'wa'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.orange),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                ),
                child: Row(
                  children: [
                    Image.asset('assets/wa.png', width: 24, height: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Verifikasi dengan WhatsApp",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black)),
                          const SizedBox(height: 4),
                          Text("ke $phoneNumber",
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
