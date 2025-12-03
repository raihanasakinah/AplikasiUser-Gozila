// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import 'package:gozila_user/services/api_service.dart';

// class SnapMidtransPage extends StatefulWidget {
//   final String snapToken;
//   final String orderId;

//   const SnapMidtransPage({
//     super.key,
//     required this.snapToken,
//     required this.orderId,
//   });

//   @override
//   State<SnapMidtransPage> createState() => _SnapMidtransPageState();
// }

// class _SnapMidtransPageState extends State<SnapMidtransPage> {
//   late final WebViewController _controller;
//   bool _loading = true;

//   @override
//   void initState() {
//     super.initState();
//     final snapUrl =
//         'https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}';

//     _controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(const Color(0x00000000))
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onPageStarted: (url) {
//             setState(() => _loading = true);
//           },
//           onPageFinished: (url) {
//             setState(() => _loading = false);
//           },
//           onNavigationRequest: (request) {
//             final url = request.url;

//             // >>> Sesuaikan dengan finish_url / pending_url / error_url milikmu <<<
//             if (_isFinishUrl(url)) {
//               _handlePaymentResult('success');
//               return NavigationDecision.prevent;
//             }
//             if (_isPendingUrl(url)) {
//               _handlePaymentResult('pending');
//               return NavigationDecision.prevent;
//             }
//             if (_isErrorOrCancelUrl(url)) {
//               _handlePaymentResult('failed');
//               return NavigationDecision.prevent;
//             }
//             return NavigationDecision.navigate;
//           },
//         ),
//       )
//       ..loadRequest(Uri.parse(snapUrl));
//   }

//   bool _isFinishUrl(String url) {
//     // contoh: https://yourapp.com/midtrans/finish?order_id=...
//     return url.contains('/midtrans/finish');
//   }

//   bool _isPendingUrl(String url) {
//     // contoh: https://yourapp.com/midtrans/pending
//     return url.contains('/midtrans/pending');
//   }

//   bool _isErrorOrCancelUrl(String url) {
//     // contoh: https://yourapp.com/midtrans/error atau unfinish
//     return url.contains('/midtrans/error') || url.contains('/midtrans/unfinish');
//   }

//   // Future<void> _handlePaymentResult(String status) async {
//   //   // Beritahu server status terakhir supaya aman (server akan verifikasi ke Midtrans via order_id)
//   //   try {
//   //     await ApiService.confirmMidtransStatus(
//   //       orderId: widget.orderId,
//   //       clientStatus: status, // success/pending/failed
//   //     );
//   //   } catch (_) {
//   //     // opsional: tampilkan snackbar kalau perlu
//   //   }

//   //   if (!mounted) return;

//   //   // Tutup halaman dan kembalikan status ke halaman sebelumnya
//   //   Navigator.pop(context, {'status': status, 'order_id': widget.orderId});
//   // }

//   // @override
//   // Widget build(BuildContext context) {
//   //   return Scaffold(
//   //     appBar: AppBar(title: const Text("Pembayaran")),
//   //     body: Stack(
//   //       children: [
//   //         WebViewWidget(controller: _controller),
//   //         if (_loading)
//   //           const Center(child: CircularProgressIndicator()),
//   //       ],
//   //     ),
//   //   );
//   // }
// }

// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';

// class SnapMidtransPage extends StatefulWidget {
//   final String snapToken; // dari server kamu
//   final String orderId;   // opsional, buat tracking nanti

//   const SnapMidtransPage({
//     super.key,
//     required this.snapToken,
//     required this.orderId,
//   });

//   @override
//   State<SnapMidtransPage> createState() => _SnapMidtransPageState();
// }

// class _SnapMidtransPageState extends State<SnapMidtransPage> {
//   late final WebViewController _controller;
//   bool _loading = true;

//   @override
//   void initState() {
//     super.initState();

//     final snapUrl =
//         'https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}';
//         // ganti ke https://app.midtrans.com/... kalau sudah production

//     _controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(const Color(0x00000000))
//       // Tanpa NavigationDelegate: biarkan semua navigasi jalan
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onPageStarted: (_) => setState(() => _loading = true),
//           onPageFinished: (_) => setState(() => _loading = false),
//         ),
//       )
//       ..loadRequest(Uri.parse(snapUrl));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Pembayaran')),
//       body: Stack(
//         children: [
//           WebViewWidget(controller: _controller),
//           if (_loading) const Center(child: CircularProgressIndicator()),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:gozila_user/screen_page/ongoing_order_page.dart';
import 'package:gozila_user/services/api_service.dart';
import 'package:webview_flutter/webview_flutter.dart';


class SnapMidtransPage extends StatefulWidget {
  final String snapToken; // dari server kamu
  final String orderId;   // opsional, buat tracking/verifikasi

  const SnapMidtransPage({
    super.key,
    required this.snapToken,
    required this.orderId,
  });

  @override
  State<SnapMidtransPage> createState() => _SnapMidtransPageState();
}

class _SnapMidtransPageState extends State<SnapMidtransPage> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();

    final snapUrl =
        'https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}';
    // production: https://app.midtrans.com/snap/v2/vtweb/...

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) => setState(() => _loading = false),

          // KUNCI: Intercept URL callback dari Midtrans
          onNavigationRequest: (request) {
            final url = request.url;

            if (_isFinishUrl(url)) {
              _handlePaymentResult('success', url);
              return NavigationDecision.prevent;
            }
            if (_isPendingUrl(url)) {
              _handlePaymentResult('pending', url);
              return NavigationDecision.prevent;
            }
            if (_isErrorOrCancelUrl(url)) {
              _handlePaymentResult('failed', url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(snapUrl));
  }

  // Karena route-mu sudah diset di backend:
  // web.php -> /midtrans/finish -> redirect ke /api/midtrans/finish (JSON)
  // api.php -> /midtrans/error (JSON)
  // Cukup deteksi PATH-nya saja agar tidak terikat domain (localhost/10.0.2.2/production).
  bool _isFinishUrl(String url) =>
      url.contains('/midtrans/finish');

  bool _isPendingUrl(String url) =>
      url.contains('/midtrans/pending');

  bool _isErrorOrCancelUrl(String url) =>
      url.contains('/midtrans/error') || url.contains('/midtrans/unfinish');

  // Future<void> _handlePaymentResult(String status, String url) async {
  //   // OPTIONAL tapi disarankan: ambil order_id dari query buat verifikasi tambahan
  //   // final uri = Uri.tryParse(url);
  //   // final orderId = uri?.queryParameters['order_id'] ?? widget.orderId;

  //   if (!mounted) return;

  //   if (status == 'success') {
  //     // >>> Arahkan ke halaman "pesanan ongoing"
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(builder: (_) => const OngoingOrderPage()),
  //     );
  //   } else if (status == 'pending') {
  //     // Pending: terserah kebutuhanmu. Bisa juga langsung ke halaman ongoing jika mau user menunggu di sana.
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Pembayaran pending. Silakan selesaikan di aplikasi e-wallet.')),
  //     );
  //   } else {
  //     // failed/cancel
  //     Navigator.pop(context);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Pembayaran dibatalkan/gagal.')),
  //     );
  //   }
  // }

  Future<void> _handlePaymentResult(String status, String url) async {
  try {
    await ApiService.confirmMidtransStatus(
      orderId: widget.orderId,
      clientStatus: status, // success / pending / failed
    );
  } catch (_) {/* abaikan error UI */}

  if (!mounted) return;

  if (status == 'success') {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OngoingOrderPage()),
    );
  } else if (status == 'pending') {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembayaran pending. Silakan selesaikan di aplikasi e-wallet.')),
    );
  } else {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembayaran dibatalkan/gagal.')),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}


