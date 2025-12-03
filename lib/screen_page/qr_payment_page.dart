import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class QRPaymentPage extends StatelessWidget {
  final int totalAmount;
  final String? orderId;
  final String? qrImageUrl; // actions[name=generate-qr-code].url
  final String? qrString;   // response.qr_string (opsional)

  const QRPaymentPage({
    super.key,
    required this.totalAmount,
    this.orderId,
    this.qrImageUrl,
    this.qrString,
  });

  String formatCurrency(int amount) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          // … AppBar & kartu outlet milikmu tetap
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Image.asset('assets/qris.png', height: 60),
                  const SizedBox(height: 16),

                  if (qrImageUrl != null)
                    Image.network(qrImageUrl!, width: 180, height: 180, fit: BoxFit.contain)
                  else
                    Image.asset('assets/qr_image.png', width: 180, height: 180, fit: BoxFit.contain),

                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 3))],
                    ),
                    child: Text(formatCurrency(totalAmount),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.black87)),
                  ),
                  if (orderId != null) ...[
                    const SizedBox(height: 8),
                    Text('Order ID: $orderId', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ],
              ),
            ),
          ),
          // … tombol aksi milikmu tetap
        ],
      ),
    );
  }
}
