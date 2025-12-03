import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gozila_user/components/bottom_navigation.dart';
import 'package:gozila_user/models/checkout_model.dart';
import 'package:gozila_user/services/api_service.dart';
import 'package:gozila_user/screen_page/history_order.dart';

class OngoingOrderPage extends StatefulWidget {
  const OngoingOrderPage({Key? key}) : super(key: key);

  @override
  State<OngoingOrderPage> createState() => _OngoingOrderPageState();
}

class _OngoingOrderPageState extends State<OngoingOrderPage> {
  // --- UI/loading state
  bool _loading = true;
  bool _hasActive = false;

  // --- ticker state
  Duration _remaining = Duration.zero;
  Timer? _timer;

  // --- data dari server
  int? _waitMin;               // menit
  int? _waitMax;               // menit (untuk badge range)
  int? _orderId;               // id checkout (dipakai di banner)

  // --- notifikasi banner saat selesai
  bool _showDoneNotif = false;

  // --- key untuk persist timer
  static const _kOgId = 'og_id';
  static const _kOgOrigin = 'og_origin';
  static const _kOgTotal = 'og_total'; // detik total

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final CheckoutModel? c = await ApiService.getCheckout(); // ambil order AKTIF dari server
      if (!mounted) return;

      if (c == null || c.data.pesanan.isEmpty) {
        // tidak ada pesanan berjalan → bersihkan state & prefs
        await _clearPersistedTimer();
        setState(() {
          _hasActive = false;
          _loading = false;
        });
        return;
      }

      final int? waitMin = c.data.waktuEstimasiAwal;
      final int? waitMax = c.data.waktuEstimasiPalingLama;

      // ambil tgl_pemesanan & jadikan local
      DateTime orderAt = c.data.checkout.tglPemesanan.toLocal();
      // NORMALISASI: kalau lebih besar dari sekarang, set ke sekarang
      final now = DateTime.now();
      if (orderAt.isAfter(now)) orderAt = now;

      final int orderId = c.data.checkout.idCheckout;

      setState(() {
        _hasActive = true;
        _waitMin   = waitMin;
        _waitMax   = waitMax;
        _orderId   = orderId;
        _loading   = false;
      });

      // Persist & mulai ticker dengan nilai yang konsisten
      await _prepareAndStartTicker(orderId, orderAt, waitMin, waitMax);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _prepareAndStartTicker(
    int orderId,
    DateTime serverOrderAt,
    int? waitMin,
    int? waitMax,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    // total detik yang DIKUNCI saat pertama kali muncul:
    // (estimasi awal + 1 menit) → fallback ke max → fallback 5 menit
    final int baseMinutes = ((waitMin ?? waitMax ?? 5) + 1).clamp(1, 24 * 60);
    final int defaultTotalSec = baseMinutes * 60;

    final savedId = prefs.getInt(_kOgId);
    DateTime origin = serverOrderAt; // sudah di-normalisasi di _init
    int totalSec = defaultTotalSec;

    if (savedId == orderId) {
      final savedOriginIso = prefs.getString(_kOgOrigin);
      final savedTotalSec = prefs.getInt(_kOgTotal);

      if (savedOriginIso != null) {
        final parsed = DateTime.tryParse(savedOriginIso);
        if (parsed != null) {
          var parsedLocal = parsed.toLocal();
          // NORMALISASI lagi jika karena format/UTC jadi di masa depan
          if (parsedLocal.isAfter(DateTime.now())) {
            parsedLocal = DateTime.now();
          }
          origin = parsedLocal;
        }
      }

      if (savedTotalSec != null && savedTotalSec > 0) {
        totalSec = savedTotalSec;
      }

      // pastikan yang tersimpan juga sudah ternormalisasi
      await prefs.setString(_kOgOrigin, origin.toIso8601String());
      await prefs.setInt(_kOgTotal, totalSec);
    } else {
      // order baru → simpan nilai awal yang NORMAL
      final normalized = origin.isAfter(DateTime.now()) ? DateTime.now() : origin;
      await prefs.setInt(_kOgId, orderId);
      await prefs.setString(_kOgOrigin, normalized.toIso8601String());
      await prefs.setInt(_kOgTotal, defaultTotalSec);
      origin = normalized;
      totalSec = defaultTotalSec;
    }

    _startTickerWith(origin, totalSec);
  }

  void _startTickerWith(DateTime origin, int totalSec) {
    if (!_hasActive) return;

    int _remainSecNow() {
      final int elapsed = DateTime.now().difference(origin).inSeconds;
      // CLAMP: pastikan sisa tidak pernah melebihi total, dan tidak negatif
      return (totalSec - elapsed).clamp(0, totalSec);
    }

    void _setRemainOnce() {
      setState(() => _remaining = Duration(seconds: _remainSecNow()));
    }

    void onTick(Timer _) async {
      final int remainSec = _remainSecNow();
      if (!mounted) return;

      if (remainSec <= 0) {
        _timer?.cancel();
        setState(() {
          _remaining = Duration.zero;
          _showDoneNotif = true;
        });

        // bersihkan penyimpanan lokal supaya saat balik lagi halaman Ongoing kosong
        await _clearPersistedTimer();

        // pindah ke History setelah 2 detik
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HistoryOrderPage()),
          );
        });
      } else {
        setState(() => _remaining = Duration(seconds: remainSec));
      }
    }

    _setRemainOnce();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), onTick);
  }

  Future<void> _clearPersistedTimer() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kOgId);
    await prefs.remove(_kOgOrigin);
    await prefs.remove(_kOgTotal);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final total = d.inSeconds;
    final m = total ~/ 60;
    final s = total % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final String rangeText =
        (_waitMin != null && _waitMax != null) ? '${_waitMin!}-${_waitMax!}' : '—';

    return Scaffold(
      backgroundColor: const Color(0xFF1C9FC9),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (!_hasActive)
              ? _emptyState(context)
              : Stack(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 360,
                          color: const Color(0xFF1C9FC9),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 60.0),
                            child: Image.asset(
                              'assets/ongoing.gif',
                              width: double.infinity,
                              height: 260,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                            child: Column(
                              children: [
                                const SizedBox(height: 36),
                                const Text(
                                  'Makanan Kamu Lagi Disiapin, Nih!',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Tim kita lagi usaha semaksimal mungkin biar pesanan kamu cepet siap. Makasih ya udah sabar nunggu!',
                                  style: TextStyle(color: Colors.black54, fontSize: 14),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 28),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.access_alarm_rounded, size: 20),
                                    SizedBox(width: 8),
                                    Text('Sisa Waktu Tunggu'),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _format(_remaining),
                                    style: const TextStyle(
                                      color: Colors.orange,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Badge range
                    Positioned(
                      top: 310,
                      left: MediaQuery.of(context).size.width / 2 - 40,
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                            child: Column(
                              children: [
                                const Text('Tersedia', style: TextStyle(color: Colors.white, fontSize: 10)),
                                const SizedBox(height: 2),
                                Text(rangeText, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                                const Text('menit', style: TextStyle(color: Colors.white, fontSize: 10)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                            child: const Text('On time', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),

                    // Back
                    Positioned(
                      top: 40,
                      left: 16,
                      child: IconButton(
                        icon: Image.asset('assets/Back.png', width: 24, height: 24),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => BottomNavigationPage()),
                          );
                        },
                      ),
                    ),

                    // Banner notifikasi selesai
                    if (_showDoneNotif)
                      Positioned(
                        top: 40,
                        left: 16,
                        right: 16,
                        child: Dismissible(
                          key: const Key('order_done_banner'),
                          direction: DismissDirection.horizontal,
                          onDismissed: (_) => setState(() => _showDoneNotif = false),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    color: const Color(0xFFF5F5F5),
                                    padding: const EdgeInsets.all(6),
                                    child: Image.asset('assets/app_icon.png', height: 20, width: 20, fit: BoxFit.cover),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Gozila', style: TextStyle(fontWeight: FontWeight.bold)),
                                      Text('Pesanan #${_orderId ?? '-'} udah siap nih!', style: const TextStyle(color: Colors.black54)),
                                    ],
                                  ),
                                ),
                                const Text('Sekarang', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            Container(
              width: double.infinity,
              height: 360,
              color: const Color(0xFF1C9FC9),
              child: Padding(
                padding: const EdgeInsets.only(top: 60.0),
                child: Image.asset('assets/waiters.jpeg', width: double.infinity, height: 260, fit: BoxFit.contain),
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Belum ada pesanan berjalan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('Pesan sesuatu dulu, ya!', style: TextStyle(color: Colors.black54)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => BottomNavigationPage()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      ),
                      child: const Text('Ke Beranda', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          top: 40,
          left: 16,
          child: IconButton(
            icon: Image.asset('assets/Back.png', width: 24, height: 24),
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => BottomNavigationPage())),
          ),
        ),
      ],
    );
  }
}
