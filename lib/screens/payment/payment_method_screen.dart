import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/order.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import 'payment_detail_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  final Order order;
  const PaymentMethodScreen({super.key, required this.order});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  final ApiService _api = ApiService();
  String? _selectedMethod;
  bool _loading = false;

  final _methods = [
    {'group': 'Transfer Bank', 'icon': '🏦', 'items': [
      {'value': 'transfer_bri',     'label': 'BRI',     'desc': 'Virtual Account BRI',     'color': 0xFF0066B3},
      {'value': 'transfer_bni',     'label': 'BNI',     'desc': 'Virtual Account BNI',     'color': 0xFFF58634},
      {'value': 'transfer_bca',     'label': 'BCA',     'desc': 'Virtual Account BCA',     'color': 0xFF0064AF},
      {'value': 'transfer_mandiri', 'label': 'Mandiri', 'desc': 'Virtual Account Mandiri', 'color': 0xFF003D7C},
    ]},
    {'group': 'Digital', 'icon': '📱', 'items': [
      {'value': 'qris', 'label': 'QRIS', 'desc': 'GoPay, OVO, Dana, ShopeePay & semua e-wallet', 'color': 0xFF1A7A4A},
    ]},
    {'group': 'Tunai', 'icon': '💵', 'items': [
      {'value': 'cod', 'label': 'COD', 'desc': 'Bayar tunai saat barang tiba (+ Rp 15.000)', 'color': 0xFFD97706},
    ]},
  ];

  Future<void> _processPayment() async {
    if (_selectedMethod == null) return;
    setState(() => _loading = true);
    try {
      final payment = await _api.createPayment(widget.order.id, _selectedMethod!);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentDetailScreen(payment: payment, order: widget.order),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Pilih Metode Pembayaran'),
        backgroundColor: AppTheme.dark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Order Summary
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.darkGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Total Pembayaran',
                    style: GoogleFonts.syne(fontSize: 11, color: Colors.white54,
                        fontWeight: FontWeight.w700, letterSpacing: 1)),
                const SizedBox(height: 6),
                Text(widget.order.formattedTotal,
                    style: GoogleFonts.syne(fontSize: 22, fontWeight: FontWeight.w800,
                        color: AppTheme.primaryLight)),
                Text(widget.order.orderNumber,
                    style: GoogleFonts.dmSans(fontSize: 12, color: Colors.white38)),
              ])),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('🧾', style: TextStyle(fontSize: 24)),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // Payment Methods
          ..._methods.map((group) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('${group['icon']} ${group['group']}',
                    style: GoogleFonts.syne(fontSize: 12, fontWeight: FontWeight.w700,
                        color: AppTheme.primary, letterSpacing: 0.5)),
              ),
              ...(group['items'] as List).map((item) => _methodTile(item)),
              const SizedBox(height: 16),
            ],
          )),

          // Security Note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
            ),
            child: Row(children: [
              const Text('🔒', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Transaksi diproteksi enkripsi AES-256. Data pembayaran Anda aman.',
                  style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textMid),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 100),
        ]),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x10000000), blurRadius: 20)],
        ),
        child: AppButton(
          label: _selectedMethod == null ? 'Pilih Metode Pembayaran' : 'Lanjutkan Pembayaran →',
          onTap: _selectedMethod != null ? _processPayment : null,
          isLoading: _loading,
          color: _selectedMethod != null ? AppTheme.primary : AppTheme.textLight,
        ),
      ),
    );
  }

  Widget _methodTile(Map item) {
    final isSelected = _selectedMethod == item['value'];
    final color = Color((item['color'] as int));

    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = item['value'] as String),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0FDF4) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primary : const Color(0xFFE2F0E2),
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.25)),
            ),
            child: Center(
              child: Text(item['label'] as String,
                  style: GoogleFonts.syne(fontSize: 10, fontWeight: FontWeight.w800,
                      color: color)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item['label'] as String,
                style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w700,
                    color: AppTheme.textDark)),
            Text(item['desc'] as String,
                style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textLight)),
          ])),
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppTheme.primary : const Color(0xFFD1D5DB),
                width: 2,
              ),
              color: isSelected ? AppTheme.primary : Colors.white,
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 12)
                : null,
          ),
        ]),
      ),
    );
  }
}
