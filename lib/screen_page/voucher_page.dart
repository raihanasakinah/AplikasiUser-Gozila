// lib/screen_page/voucher_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:gozila_user/models/promo_model.dart';
import 'package:gozila_user/services/api_service.dart';

class VoucherPage extends StatefulWidget {
  const VoucherPage({
    Key? key,
    required this.totalBelanja,
    this.appliedPromoId,
  }) : super(key: key);

  final int totalBelanja;
  final int? appliedPromoId;

  @override
  State<VoucherPage> createState() => _VoucherPageState();
}

class _VoucherPageState extends State<VoucherPage> {
  bool _loading = true;
  String? _error;
  List<Datum> _promos = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });
      final res = await ApiService.fetchPromosAktif();
      final promos = res?.data ?? [];

      // 🔔 Tambahan SnackBar notifikasi
      if (mounted && promos.isNotEmpty) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Ada ${promos.length} voucher promo yang aktif! 🎉"),
        action: SnackBarAction(
          label: "Lihat",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VoucherPage(
                  totalBelanja: widget.totalBelanja,
                  appliedPromoId: widget.appliedPromoId,
                ),
              ),
            );
          },
        ),
      ),
    );
  });
}


      setState(() => _promos = promos);
    } catch (e) {
      setState(() => _error = 'Gagal memuat voucher: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ===== helpers =====
  String _rupiah(num v) =>
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
          .format(v);

  String _formatTanggal(DateTime d) =>
      DateFormat('dd MMMM yyyy', 'id_ID').format(d);

  String _formatDiskon(String raw) {
    final d = double.tryParse(raw) ?? 0;
    if (d <= 100) {
      final v = d == d.roundToDouble()
          ? d.toInt().toString()
          : d.toStringAsFixed(0);
      return 'Diskon $v%';
    }
    return 'Diskon ${_rupiah(d)}';
  }

  Widget _box(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
        child: child,
      );

  // ===== UI =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: Column(
        children: [
          // AppBar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))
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
                    child: Text('Verifikasi',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),

          // Body
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Voucher Saya',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          if (_error != null)
                            _box(Text(_error!,
                                style: const TextStyle(color: Colors.red)))
                          else if (_promos.isEmpty)
                            _box(const Text('Belum ada voucher aktif hari ini.'))
                          else
                            ..._promos.map((p) {
                              final minBelanja =
                                  double.tryParse(p.jumlahBelanja) ?? 0;
                              final bool isApplied =
                                  (widget.appliedPromoId != null &&
                                      widget.appliedPromoId == p.idPromo);

                              final bool eligibleToApply =
                                  widget.totalBelanja >= minBelanja &&
                                      p.stokVoucher > 0;

                              final bool enabled =
                                  isApplied || eligibleToApply;

                              final String buttonText =
                                  isApplied ? 'Hapus' : 'Pakai';
                              final String? hint =
                                  (!isApplied && !eligibleToApply)
                                      ? 'Kurang ${_rupiah((minBelanja - widget.totalBelanja).clamp(0, minBelanja))}'
                                      : null;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _VoucherCard(
                                  title:
                                      '${p.namaPromo} ${_formatDiskon(p.diskon)}',
                                  minBelanjaText:
                                      'Min. belanja ${_rupiah(minBelanja)}',
                                  berlakuText: _formatTanggal(p.tglBerakhir),
                                  sisaVoucher: p.stokVoucher,
                                  enabled: enabled,
                                  buttonText: buttonText,
                                  footerHint: hint,
                                  onPakai: !enabled
                                      ? null
                                      : () async {
                                          if (isApplied) {
                                            final r =
                                                await ApiService.removeVoucher();
                                            if (!mounted) return;
                                            if (r.ok) {
                                              Navigator.pop(context,
                                                  {'removed': true});
                                            } else {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(SnackBar(
                                                      content:
                                                          Text(r.message)));
                                            }
                                          } else {
                                            final r =
                                                await ApiService.applyOrChangeVoucher(
                                                    p.idPromo);
                                            if (!mounted) return;
                                            if (r.ok) {
                                              Navigator.pop(context, {
                                                'id': p.idPromo,
                                                'name':
                                                    '${p.namaPromo} ${_formatDiskon(p.diskon)}',
                                                'diskon': p.diskon,
                                                'minBelanja':
                                                    p.jumlahBelanja,
                                              });
                                            } else {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(SnackBar(
                                                      content:
                                                          Text(r.message)));
                                            }
                                          }
                                        },
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// kartu voucher
class _VoucherCard extends StatelessWidget {
  const _VoucherCard({
    required this.title,
    required this.minBelanjaText,
    required this.berlakuText,
    required this.sisaVoucher,
    required this.enabled,
    required this.buttonText,
    this.footerHint,
    this.onPakai,
  });

  final String title;
  final String minBelanjaText;
  final String berlakuText;
  final int sisaVoucher;
  final bool enabled;
  final String buttonText;
  final String? footerHint;
  final VoidCallback? onPakai;

  @override
  Widget build(BuildContext context) {
    final sisaText = sisaVoucher > 0 ? '$sisaVoucher' : 'Habis';

    return Opacity(
      opacity: enabled ? 1.0 : 0.55,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // left
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(minBelanjaText,
                        style: TextStyle(color: Colors.grey.shade700)),
                    if (footerHint != null) ...[
                      const SizedBox(height: 6),
                      Text(footerHint!,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.orange)),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text("Berlaku hingga",
                            style:
                                TextStyle(fontSize: 12, color: Colors.grey)),
                        Text("Sisa",
                            style:
                                TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(berlakuText,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                        Text(
                          sisaText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: enabled ? Colors.black : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // dashed separator
              CustomPaint(
                painter: _DashedLinePainter(),
                child: const SizedBox(width: 1, height: 90),
              ),

              // right
              Expanded(
                flex: 1,
                child: Center(
                  child: ElevatedButton(
                    onPressed: enabled ? onPakai : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 0, vertical: 8),
                      backgroundColor:
                          enabled ? Colors.orange : Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(
                      buttonText,
                      style: TextStyle(
                          color: enabled ? Colors.white : Colors.grey),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(0, y + dashWidth), paint);
      y += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
