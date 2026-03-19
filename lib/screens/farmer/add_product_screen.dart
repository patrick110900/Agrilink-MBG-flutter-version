import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product; // null = tambah baru, ada = edit

  const AddProductScreen({super.key, this.product});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl        = TextEditingController();
  final _descCtrl        = TextEditingController();
  final _priceCtrl       = TextEditingController();
  final _stockCtrl       = TextEditingController();
  final _minOrderCtrl    = TextEditingController();
  final _originCityCtrl  = TextEditingController();
  final _originProvCtrl  = TextEditingController();

  String _unit           = 'kg';
  bool _isOrganic        = false;
  bool _availableForMbg  = false;
  int? _categoryId;
  List<ProductCategory> _categories = [];
  bool _loading          = false;
  String? _error;

  bool get _isEdit => widget.product != null;

  final _units = ['kg', 'gram', 'ton', 'ikat', 'buah', 'liter', 'karung', 'pcs'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (_isEdit) _fillForm();
  }

  void _fillForm() {
    final p = widget.product!;
    _nameCtrl.text       = p.name;
    _descCtrl.text       = p.description ?? '';
    _priceCtrl.text      = p.price.toStringAsFixed(0);
    _stockCtrl.text      = p.stock.toStringAsFixed(0);
    _minOrderCtrl.text   = p.minOrder.toStringAsFixed(0);
    _originCityCtrl.text = p.originCity ?? '';
    _originProvCtrl.text = p.originProvince ?? '';
    _unit                = p.unit;
    _isOrganic           = p.isOrganic;
    _availableForMbg     = p.availableForMbg;
    _categoryId          = p.category?.id;
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _api.getCategories();
      setState(() => _categories = cats);
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose();
    _priceCtrl.dispose(); _stockCtrl.dispose();
    _minOrderCtrl.dispose(); _originCityCtrl.dispose();
    _originProvCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      final data = {
        'name'             : _nameCtrl.text.trim(),
        'description'      : _descCtrl.text.trim(),
        'price'            : double.parse(_priceCtrl.text.replaceAll('.', '')),
        'stock'            : double.parse(_stockCtrl.text),
        'min_order'        : double.parse(_minOrderCtrl.text),
        'unit'             : _unit,
        'origin_city'      : _originCityCtrl.text.trim(),
        'origin_province'  : _originProvCtrl.text.trim(),
        'is_organic'       : _isOrganic,
        'available_for_mbg': _availableForMbg,
        'category_id'      : _categoryId,
        'status'           : 'active',
      };

      if (_isEdit) {
        await _api.updateProduct(widget.product!.id, data);
      } else {
        await _api.addProduct(data);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          _isEdit ? 'Produk berhasil diperbarui!' : 'Produk berhasil ditambahkan!',
          style: GoogleFonts.dmSans(),
        ),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
      ));
      Navigator.pop(context);

    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk'),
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
                  const Icon(Icons.error_outline,
                      color: Color(0xFFB91C1C), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_error!,
                      style: GoogleFonts.dmSans(
                          fontSize: 13, color: const Color(0xFFB91C1C)))),
                ]),
              ),

            // ── Info Dasar ───────────────────────────────────────────────
            _sectionTitle('Informasi Produk'),
            _buildField('Nama Produk', _nameCtrl,
                hint: 'Contoh: Beras Putih Premium',
                icon: Icons.grass_outlined),
            const SizedBox(height: 12),

            // Kategori
            _label('Kategori'),
            DropdownButtonFormField<int>(
              value: _categoryId,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.category_outlined,
                    color: AppTheme.primary, size: 20),
              ),
              hint: Text('Pilih kategori',
                  style: GoogleFonts.dmSans(color: AppTheme.textLight)),
              items: _categories.map((cat) => DropdownMenuItem(
                value: cat.id,
                child: Text('${cat.icon ?? ''} ${cat.name}',
                    style: GoogleFonts.dmSans()),
              )).toList(),
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 12),

            _buildField('Deskripsi', _descCtrl,
                hint: 'Jelaskan kualitas dan keunggulan produk...',
                icon: Icons.description_outlined,
                maxLines: 3,
                required: false),
            const SizedBox(height: 16),

            // ── Harga & Stok ─────────────────────────────────────────────
            _sectionTitle('Harga & Stok'),
            Row(children: [
              Expanded(child: _buildField('Harga (Rp)', _priceCtrl,
                  hint: '50000',
                  icon: Icons.payments_outlined,
                  type: TextInputType.number)),
              const SizedBox(width: 12),
              // Unit
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Satuan'),
                  DropdownButtonFormField<String>(
                    value: _unit,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.scale_outlined,
                          color: AppTheme.primary, size: 20),
                    ),
                    items: _units.map((u) => DropdownMenuItem(
                      value: u,
                      child: Text(u, style: GoogleFonts.dmSans()),
                    )).toList(),
                    onChanged: (v) => setState(() => _unit = v!),
                  ),
                ],
              )),
            ]),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(child: _buildField('Stok', _stockCtrl,
                  hint: '100',
                  icon: Icons.inventory_outlined,
                  type: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: _buildField('Min. Order', _minOrderCtrl,
                  hint: '1',
                  icon: Icons.shopping_cart_outlined,
                  type: TextInputType.number)),
            ]),
            const SizedBox(height: 16),

            // ── Asal Produk ──────────────────────────────────────────────
            _sectionTitle('Asal Produk'),
            Row(children: [
              Expanded(child: _buildField('Kota Asal', _originCityCtrl,
                  hint: 'Bogor',
                  icon: Icons.location_city_outlined,
                  required: false)),
              const SizedBox(width: 12),
              Expanded(child: _buildField('Provinsi', _originProvCtrl,
                  hint: 'Jawa Barat',
                  icon: Icons.map_outlined,
                  required: false)),
            ]),
            const SizedBox(height: 16),

            // ── Toggle Options ───────────────────────────────────────────
            _sectionTitle('Opsi Produk'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFFE2F0E2), width: 1.5),
              ),
              child: Column(children: [
                SwitchListTile(
                  value: _isOrganic,
                  onChanged: (v) => setState(() => _isOrganic = v),
                  activeColor: AppTheme.primary,
                  title: Text('🌱 Produk Organik',
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textDark)),
                  subtitle: Text('Tanpa pestisida kimia',
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: AppTheme.textLight)),
                ),
                const Divider(height: 1, color: Color(0xFFF0FDF4)),
                SwitchListTile(
                  value: _availableForMbg,
                  onChanged: (v) => setState(() => _availableForMbg = v),
                  activeColor: AppTheme.primary,
                  title: Text('🏫 Tersedia untuk MBG',
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textDark)),
                  subtitle: Text('Bisa diikutkan tender dapur MBG',
                      style: GoogleFonts.dmSans(
                          fontSize: 12, color: AppTheme.textLight)),
                ),
              ]),
            ),

            const SizedBox(height: 100),
          ]),
        ),
      ),

      // Bottom Button
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x10000000), blurRadius: 20)],
        ),
        child: AppButton(
          label: _isEdit ? '💾 Simpan Perubahan' : '✅ Tambah Produk',
          isLoading: _loading,
          onTap: _submit,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Expanded(child: Divider(color: Colors.grey.shade200)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(title,
            style: GoogleFonts.syne(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 0.5)),
      ),
      Expanded(child: Divider(color: Colors.grey.shade200)),
    ]),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text,
        style: GoogleFonts.syne(
            fontWeight: FontWeight.w700,
            fontSize: 11,
            color: AppTheme.textDark)),
  );

  Widget _buildField(String label, TextEditingController ctrl, {
    required String hint,
    required IconData icon,
    TextInputType type = TextInputType.text,
    int maxLines = 1,
    bool required = true,
  }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: maxLines == 1
                ? Icon(icon, color: AppTheme.primary, size: 20)
                : null,
          ),
          validator: required
              ? (v) => v == null || v.trim().isEmpty ? '$label wajib diisi' : null
              : null,
        ),
      ]);
}
