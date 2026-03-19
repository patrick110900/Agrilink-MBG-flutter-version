import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/payment.dart';
import '../../models/order.dart';
import '../../utils/theme.dart';

class PaymentDetailScreen extends StatelessWidget {
  final Payment payment;
  final Order order;

  const PaymentDetailScreen({super.key, required this.payment, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Instruksi Pembayaran'),
        backgroundColor: AppTheme.dark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [

          // Status Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.darkGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Total Pembayaran',
                    style: GoogleFonts.syne(fontSize: 11, color: Colors.white54,
                        fontWeight: FontWeight.w700, letterSpacing: 1)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: payment.isConfirmed
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEF9C3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(payment.statusLabel,
                      style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w700,
                          color: payment.isConfirmed
                              ? const Color(0xFF15803D)
                              : const Color(0xFF92400E))),
                ),
              ]),
              const SizedBox(height: 8),
              Text(payment.formattedAmount,
                  style: GoogleFonts.syne(fontSize: 28, fontWeight: FontWeight.w800,
                      color: AppTheme.primaryLight)),
              Text(payment.methodLabel,
                  style: GoogleFonts.dmSans(fontSize: 13, color: Colors.white54)),
              if (payment.expiredAt != null && !payment.isConfirmed)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '⏱ Kadaluarsa: ${_formatDate(payment.expiredAt!)}',
                    style: GoogleFonts.dmSans(fontSize: 12, color: const Color(0xFFFCA5A5)),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 16),

          // Success State
          if (payment.isConfirmed) ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFBBF7D0), width: 2),
              ),
              child: Column(children: [
                const Text('✅', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text('Pembayaran Terkonfirmasi!',
                    style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w800,
                        color: const Color(0xFF15803D))),
                const SizedBox(height: 6),
                Text('Pesanan sedang diproses oleh petani.',
                    style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textMid)),
              ]),
            ),

          // Bank Transfer
          ] else if (payment.isBank) ...[
            _buildSection(
              title: 'Nomor Virtual Account',
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFBBF7D0), width: 2),
                  ),
                  child: Column(children: [
                    Text(payment.methodLabel,
                        style: GoogleFonts.syne(fontSize: 12, color: AppTheme.textMid)),
                    const SizedBox(height: 8),
                    Text(payment.virtualAccount ?? '-',
                        style: GoogleFonts.syne(fontSize: 26, fontWeight: FontWeight.w800,
                            color: AppTheme.primary, letterSpacing: 2)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: payment.virtualAccount ?? ''));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Nomor VA disalin!'),
                          backgroundColor: AppTheme.primary,
                          behavior: SnackBarBehavior.floating,
                        ));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.copy, size: 14, color: AppTheme.primary),
                          const SizedBox(width: 6),
                          Text('Salin Nomor VA',
                              style: GoogleFonts.syne(fontSize: 12, fontWeight: FontWeight.w700,
                                  color: AppTheme.primary)),
                        ]),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                _buildInstructions(_getBankInstructions(payment)),
              ]),
            ),

          // QRIS
          ] else if (payment.method == 'qris') ...[
            _buildSection(
              title: 'Scan QR Code',
              child: Column(children: [
                if (payment.qrisImageUrl != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD1FAE5), width: 2),
                    ),
                    child: Image.network(
                      payment.qrisImageUrl!,
                      width: 220, height: 220,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        width: 220, height: 220,
                        color: const Color(0xFFF0FDF4),
                        child: const Center(
                          child: Text('QR Code', style: TextStyle(color: AppTheme.primary)),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                _buildInstructions([
                  'Buka aplikasi dompet digital (GoPay, OVO, Dana, dll)',
                  'Pilih menu Scan QR / QRIS',
                  'Scan kode QR di atas',
                  'Masukkan nominal: ${payment.formattedAmount}',
                  'Konfirmasi pembayaran',
                  'Pembayaran otomatis terkonfirmasi 1-2 menit',
                ]),
              ]),
            ),

          // COD
          ] else if (payment.method == 'cod') ...[
            _buildSection(
              title: 'Pembayaran COD',
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF9C3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
                  ),
                  child: Column(children: [
                    _totalRow('Harga Pesanan', order.formattedTotal),
                    const SizedBox(height: 8),
                    _totalRow('Biaya COD',
                        '+ Rp ${(payment.codFee ?? 0).toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                        valueColor: const Color(0xFFD97706)),
                    const Divider(color: Color(0xFFFDE68A), height: 20),
                    _totalRow('Total Bayar ke Kurir', payment.formattedAmount,
                        bold: true),
                  ]),
                ),
                const SizedBox(height: 16),
                _buildInstructions([
                  'Siapkan uang tunai ${payment.formattedAmount}',
                  'Termasuk biaya COD',
                  'Bayar kepada kurir saat barang tiba',
                  'Minta bukti pembayaran dari kurir',
                  'Konfirmasi penerimaan di aplikasi',
                ]),
              ]),
            ),
          ],

          const SizedBox(height: 24),

          // Back Button
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              side: const BorderSide(color: AppTheme.primary, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              minimumSize: const Size(double.infinity, 0),
            ),
            child: Text('← Kembali ke Pesanan',
                style: GoogleFonts.syne(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w700,
          color: AppTheme.textDark)),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2F0E2), width: 1.5),
        ),
        child: child,
      ),
    ],
  );

  Widget _buildInstructions(List<String> steps) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Cara Pembayaran',
          style: GoogleFonts.syne(fontSize: 12, fontWeight: FontWeight.w700,
              color: AppTheme.textMid)),
      const SizedBox(height: 10),
      ...steps.asMap().entries.map((e) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 22, height: 22,
            margin: const EdgeInsets.only(right: 10, top: 1),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('${e.key + 1}',
                  style: GoogleFonts.syne(fontSize: 10, fontWeight: FontWeight.w800,
                      color: AppTheme.primary)),
            ),
          ),
          Expanded(
            child: Text(e.value,
                style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textMid, height: 1.4)),
          ),
        ]),
      )),
    ],
  );

  Widget _totalRow(String label, String value, {bool bold = false, Color? valueColor}) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textMid)),
        Text(value, style: bold
            ? GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.w800,
                color: valueColor ?? AppTheme.primary)
            : GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600,
                color: valueColor ?? AppTheme.textDark)),
      ]);

  List<String> _getBankInstructions(Payment p) {
    final bank = p.methodLabel.replaceAll('Transfer ', '');
    return [
      'Buka aplikasi mobile banking $bank atau ATM',
      'Pilih menu Transfer → Virtual Account',
      'Masukkan nomor VA: ${p.virtualAccount}',
      'Masukkan nominal: ${p.formattedAmount}',
      'Konfirmasi dan simpan bukti transfer',
      'Pembayaran dikonfirmasi admin dalam 1x24 jam',
    ];
  }

  String _formatDate(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')} ${['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'][dt.month - 1]} ${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
