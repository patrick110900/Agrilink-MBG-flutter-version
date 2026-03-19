import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import '../payment/payment_method_screen.dart';
import '../orders/orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Product product;
  final double quantity;

  const CheckoutScreen({
    super.key,
    required this.product,
    required this.quantity,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl     = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _addressCtrl  = TextEditingController();
  final _cityCtrl     = TextEditingController();
  final _provinceCtrl = TextEditingController();
  final _notesCtrl    = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _addressCtrl.dispose(); _cityCtrl.dispose();
    _provinceCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  double get _subtotal => widget.product.price * widget.quantity;
  double get _shippingCost => 15000;
  double get _total => _subtotal + _shippingCost;

  String _formatRp(double val) =>
      'Rp ${val.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      final farmerId = widget.product.farmer?.id ?? 0;
      if (farmerId == 0) {
        setState(() {
          _error = 'Data petani tidak ditemukan. Silakan coba produk lain.';
          _loading = false;
        });
        return;
      }

      final order = await _api.createOrder(
        farmerId: farmerId,
        items: [{
          'product_id': widget.product.id,
          'quantity': widget.quantity,
        }],
        recipientName: _nameCtrl.text.trim(),
        recipientPhone: _phoneCtrl.text.trim(),
        shippingAddress: _addressCtrl.text.trim(),
        shippingCity: _cityCtrl.text.trim(),
        shippingProvince: _provinceCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );

      if (!mounted) return;

      // Langsung ke halaman pilih pembayaran
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentMethodScreen(order: order),
        ),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Konfirmasi Pesanan'),
        backgroundColor: AppTheme.dark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [

            // Error
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(children: [
                  const Icon(Icons.error_outline, color: Color(0xFFB91C1C), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_error!,
                      style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFFB91C1C)))),
                ]),
              ),

            // Product Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2F0E2), width: 1.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Ringkasan Pesanan',
                    style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                const SizedBox(height: 12),
                Row(children: [
                  // Product image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 60, height: 60,
                      color: const Color(0xFFDCFCE7),
                      child: p.primaryImage != null
                          ? Image.network(p.primaryImage!, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Center(child: Text('🌾', style: TextStyle(fontSize: 24))))
                          : const Center(child: Text('🌾', style: TextStyle(fontSize: 24))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppTheme.textDark), maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text('${widget.quantity.toStringAsFixed(widget.quantity == widget.quantity.roundToDouble() ? 0 : 1)} ${p.unit} × ${p.formattedPrice}',
                        style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textLight)),
                  ])),
                  Text(_formatRp(_subtotal),
                      style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w800,
                          color: AppTheme.primary)),
                ]),
                const SizedBox(height: 12),
                const Divider(color: Color(0xFFF0FDF4)),
                const SizedBox(height: 8),
                _summaryRow('Subtotal', _formatRp(_subtotal)),
                _summaryRow('Ongkos Kirim', _formatRp(_shippingCost)),
                const SizedBox(height: 8),
                const Divider(color: Color(0xFFF0FDF4)),
                const SizedBox(height: 8),
                _summaryRow('Total', _formatRp(_total), bold: true),
              ]),
            ),
            const SizedBox(height: 16),

            // Shipping Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2F0E2), width: 1.5),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Informasi Pengiriman',
                    style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                const SizedBox(height: 16),

                _buildField('Nama Penerima', _nameCtrl,
                    hint: 'Nama lengkap penerima',
                    icon: Icons.person_outline),
                const SizedBox(height: 12),

                _buildField('Nomor HP', _phoneCtrl,
                    hint: '08xxxxxxxxxx',
                    icon: Icons.phone_outlined,
                    type: TextInputType.phone),
                const SizedBox(height: 12),

                _buildField('Alamat Lengkap', _addressCtrl,
                    hint: 'Jl. Contoh No. 1, RT/RW, Kelurahan',
                    icon: Icons.home_outlined,
                    maxLines: 2),
                const SizedBox(height: 12),

                Row(children: [
                  Expanded(child: _buildField('Kota', _cityCtrl,
                      hint: 'Kota/Kabupaten',
                      icon: Icons.location_city_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildField('Provinsi', _provinceCtrl,
                      hint: 'Provinsi',
                      icon: Icons.map_outlined)),
                ]),
                const SizedBox(height: 12),

                _buildField('Catatan (opsional)', _notesCtrl,
                    hint: 'Instruksi khusus untuk petani...',
                    icon: Icons.note_outlined,
                    required: false,
                    maxLines: 2),
              ]),
            ),
            const SizedBox(height: 100),
          ]),
        ),
      ),

      // Bottom Button
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16,
            MediaQuery.of(context).padding.bottom + 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x10000000), blurRadius: 20)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Total Pembayaran',
                style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textLight)),
            Text(_formatRp(_total),
                style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w800,
                    color: AppTheme.primary)),
          ]),
          const SizedBox(height: 10),
          AppButton(
            label: 'Lanjut ke Pembayaran →',
            isLoading: _loading,
            onTap: _placeOrder,
          ),
        ]),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label,
              style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textMid))),
          Text(value,
              style: bold
                  ? GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.w800,
                      color: AppTheme.primary)
                  : GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textDark)),
        ]),
      );

  Widget _buildField(String label, TextEditingController ctrl, {
    required String hint,
    required IconData icon,
    TextInputType type = TextInputType.text,
    int maxLines = 1,
    bool required = true,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w700,
            color: AppTheme.textDark)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: maxLines == 1 ? Icon(icon, color: AppTheme.primary, size: 20) : null,
          ),
          validator: required
              ? (v) => v == null || v.trim().isEmpty ? '$label wajib diisi' : null
              : null,
        ),
      ]);
}
