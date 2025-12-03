import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:gozila_user/screen_page/qr_payment_page.dart';
import 'package:gozila_user/services/api_service.dart';

class PaymentPage extends StatefulWidget {
  final int totalAmount;
  final int idCheckout;

  const PaymentPage({
    super.key,
    required this.totalAmount,
    required this.idCheckout,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String selectedMethod = 'QRIS';
  bool _loading = false;

  // hanya metode yang didukung controller: dana, gopay, qris
  final List<Map<String, String>> paymentMethods = [
    {'name': 'Gopay', 'icon': 'assets/gopay.png', 'code': 'gopay'},
    {'name': 'DANA',  'icon': 'assets/dana.png',  'code': 'dana'},
    {'name': 'QRIS',  'icon': 'assets/qris.png',  'code': 'qris'},
  ];

  String _selectedCode() =>
      paymentMethods.firstWhere((m) => m['name'] == selectedMethod)['code']!;

  // ===== helper format rupiah =====
  String _rp(num n) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(n);

  Future<void> _bayar() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.createPayment(
        metodePembayaran: _selectedCode(),
        totalBayar: widget.totalAmount,
        idCheckout: widget.idCheckout,
      );

      final data = res['data'] as Map<String, dynamic>? ?? {};
      final paymentType = data['payment_type'];

      if (paymentType == 'qris') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QRPaymentPage(
              totalAmount: widget.totalAmount,
              orderId: data['order_id'],
              qrImageUrl: data['qr_image_url'],
              qrString: data['qr_string'],
            ),
          ),
        );
      } else if (paymentType == 'gopay') {
        final url = data['redirect_url'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(url != null
              ? 'Buka aplikasi GoPay untuk menyelesaikan pembayaran.'
              : 'Link GoPay tidak tersedia.')),
        );
      } else if (paymentType == 'dana') {
        final url =
            data['mobile_web_checkout_url'] ?? data['desktop_web_checkout_url'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(url != null
              ? 'Buka halaman DANA untuk menyelesaikan pembayaran.'
              : 'Link DANA tidak tersedia.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat transaksi: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ===== AppBar custom =====
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black12, offset: Offset(0, 4), blurRadius: 10),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Row(
                children: [
                  IconButton(
                    icon: Image.asset('assets/Back.png', width: 24, height: 24),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Payment',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== Total formatted =====
            Text(
              _rp(widget.totalAmount),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // ===== Card pilihan metode =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Metode Pembayaran",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 14),
                    ...paymentMethods.map((m) {
                      final name = m['name']!;
                      final icon = m['icon']!;
                      return GestureDetector(
                        onTap: () => setState(() => selectedMethod = name),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Image.asset(icon, width: 32, height: 32),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                              ),
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selectedMethod == name
                                        ? Colors.orange
                                        : Colors.grey.shade400,
                                    width: 2,
                                  ),
                                ),
                                child: selectedMethod == name
                                    ? Center(
                                        child: Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.orange,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _loading ? null : _bayar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    _loading ? 'Memproses…' : 'Bayar',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
