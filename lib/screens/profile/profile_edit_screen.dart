import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});
  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final ApiService _api = ApiService();

  // Tab 1 — Akun
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _addressCtrl  = TextEditingController();
  final _provinceCtrl = TextEditingController();
  final _cityCtrl     = TextEditingController();

  // Tab 2 — Data Petani
  final _farmNameCtrl     = TextEditingController();
  final _farmCityCtrl     = TextEditingController();
  final _farmProvCtrl     = TextEditingController();
  final _farmAddressCtrl  = TextEditingController();
  final _farmAreaCtrl     = TextEditingController();
  final _nikCtrl          = TextEditingController();
  final _bankNameCtrl     = TextEditingController();
  final _bankAccountCtrl  = TextEditingController();
  final _bankHolderCtrl   = TextEditingController();
  final _npwpCtrl         = TextEditingController();
  List<TextEditingController> _commodityCtrl = [];

  // Tab 3 — Password
  final _currentPassCtrl  = TextEditingController();
  final _newPassCtrl      = TextEditingController();
  final _confirmPassCtrl  = TextEditingController();
  bool _showCurrentPass   = false;
  bool _showNewPass       = false;

  bool _loadingAkun    = false;
  bool _loadingFarmer  = false;
  bool _loadingPass    = false;
  String? _errorAkun;
  String? _errorFarmer;
  String? _errorPass;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    final isFarmer = user?.isFarmer == true || user?.farmer != null;
    _tabs = TabController(length: isFarmer ? 3 : 2, vsync: this);
    _fillData();
  }

  void _fillData() {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    _nameCtrl.text     = user.name;
    _emailCtrl.text    = user.email;
    _phoneCtrl.text    = user.phone ?? '';
    _addressCtrl.text  = user.address ?? '';
    _provinceCtrl.text = user.province ?? '';
    _cityCtrl.text     = user.city ?? '';

    if (user.farmer != null) {
      final f = user.farmer!;
      _farmNameCtrl.text    = f.farmName;
      _farmCityCtrl.text    = f.farmCity;
      _farmProvCtrl.text    = f.farmProvince;
      _farmAddressCtrl.text = f.farmAddress ?? '';
      _farmAreaCtrl.text    = f.farmArea?.toString() ?? '';
      _bankNameCtrl.text    = f.bankName ?? '';
      _bankAccountCtrl.text = f.bankAccount ?? '';
      _bankHolderCtrl.text  = f.bankHolder ?? '';
      _npwpCtrl.text        = f.npwp ?? '';
      _commodityCtrl = f.commodities.isNotEmpty
          ? f.commodities.map((c) => TextEditingController(text: c)).toList()
          : [TextEditingController()];
    } else {
      _commodityCtrl = [TextEditingController()];
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final c in [
      _nameCtrl, _emailCtrl, _phoneCtrl, _addressCtrl, _provinceCtrl, _cityCtrl,
      _farmNameCtrl, _farmCityCtrl, _farmProvCtrl, _farmAddressCtrl, _farmAreaCtrl,
      _nikCtrl, _bankNameCtrl, _bankAccountCtrl, _bankHolderCtrl, _npwpCtrl,
      _currentPassCtrl, _newPassCtrl, _confirmPassCtrl,
    ]) { c.dispose(); }
    for (final c in _commodityCtrl) { c.dispose(); }
    super.dispose();
  }

  // ── SAVE AKUN ────────────────────────────────────────────────────────────

  Future<void> _saveAkun() async {
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty) {
      setState(() => _errorAkun = 'Nama dan email wajib diisi');
      return;
    }
    setState(() { _loadingAkun = true; _errorAkun = null; });
    try {
      await _api.updateProfile({
        'name'     : _nameCtrl.text.trim(),
        'email'    : _emailCtrl.text.trim(),
        'phone'    : _phoneCtrl.text.trim(),
        'address'  : _addressCtrl.text.trim(),
        'province' : _provinceCtrl.text.trim(),
        'city'     : _cityCtrl.text.trim(),
      });
      // Refresh user data
      await context.read<AuthProvider>().refreshUser();
      if (mounted) _showSuccess('Informasi akun berhasil disimpan!');
    } catch (e) {
      setState(() => _errorAkun = e.toString());
    } finally {
      if (mounted) setState(() => _loadingAkun = false);
    }
  }

  // ── SAVE PETANI ───────────────────────────────────────────────────────────

  Future<void> _saveFarmer() async {
    if (_farmNameCtrl.text.trim().isEmpty) {
      setState(() => _errorFarmer = 'Nama kebun wajib diisi');
      return;
    }
    setState(() { _loadingFarmer = true; _errorFarmer = null; });
    try {
      final commodities = _commodityCtrl
          .map((c) => c.text.trim())
          .where((c) => c.isNotEmpty)
          .toList();

      await _api.updateFarmerProfile({
        'farm_name'     : _farmNameCtrl.text.trim(),
        'farm_city'     : _farmCityCtrl.text.trim(),
        'farm_province' : _farmProvCtrl.text.trim(),
        'farm_address'  : _farmAddressCtrl.text.trim(),
        'farm_area'     : _farmAreaCtrl.text.trim(),
        'nik'           : _nikCtrl.text.trim(),
        'bank_name'     : _bankNameCtrl.text.trim(),
        'bank_account'  : _bankAccountCtrl.text.trim(),
        'bank_holder'   : _bankHolderCtrl.text.trim(),
        'npwp'          : _npwpCtrl.text.trim(),
        'commodities'   : commodities,
      });
      await context.read<AuthProvider>().refreshUser();
      if (mounted) _showSuccess('Data kebun & identitas berhasil disimpan!');
    } catch (e) {
      setState(() => _errorFarmer = e.toString());
    } finally {
      if (mounted) setState(() => _loadingFarmer = false);
    }
  }

  // ── SAVE PASSWORD ─────────────────────────────────────────────────────────

  Future<void> _savePassword() async {
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      setState(() => _errorPass = 'Konfirmasi password tidak cocok');
      return;
    }
    if (_newPassCtrl.text.length < 8) {
      setState(() => _errorPass = 'Password baru minimal 8 karakter');
      return;
    }
    setState(() { _loadingPass = true; _errorPass = null; });
    try {
      await _api.updatePassword(
        currentPassword: _currentPassCtrl.text,
        newPassword: _newPassCtrl.text,
        confirmPassword: _confirmPassCtrl.text,
      );
      _currentPassCtrl.clear();
      _newPassCtrl.clear();
      _confirmPassCtrl.clear();
      if (mounted) _showSuccess('Password berhasil diubah!');
    } catch (e) {
      setState(() => _errorPass = e.toString());
    } finally {
      if (mounted) setState(() => _loadingPass = false);
    }
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: GoogleFonts.dmSans())),
      ]),
      backgroundColor: AppTheme.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isFarmer = user?.isFarmer == true || user?.farmer != null;
    final bottomPad = MediaQuery.of(context).padding.bottom + 80;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Edit Profil'),
        backgroundColor: AppTheme.dark,
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.primaryLight,
          indicatorWeight: 3,
          labelColor: AppTheme.primaryLight,
          unselectedLabelColor: Colors.white54,
          labelStyle: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 12),
          tabs: [
            const Tab(text: '👤 Akun'),
            if (isFarmer) const Tab(text: '🌾 Kebun'),
            const Tab(text: '🔐 Password'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // ── TAB 1: AKUN ────────────────────────────────────────────────
          _buildAkunTab(bottomPad),

          // ── TAB 2: DATA PETANI ─────────────────────────────────────────
          if (isFarmer) _buildFarmerTab(bottomPad),

          // ── TAB 3: PASSWORD ────────────────────────────────────────────
          _buildPasswordTab(bottomPad),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAB AKUN
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAkunTab(double bottomPad) {
    final user = context.watch<AuthProvider>().user;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPad),
      child: Column(children: [
        // Avatar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderColor, width: 1.5),
          ),
          child: Row(children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(child: Text(
                user?.name.isNotEmpty == true
                    ? user!.name[0].toUpperCase() : '🌾',
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.w800,
                    fontSize: 24, color: Colors.white),
              )),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? '',
                    style: GoogleFonts.syne(
                        fontWeight: FontWeight.w800, fontSize: 16)),
                Text(user?.displayRole ?? '',
                    style: GoogleFonts.dmSans(
                        fontSize: 13, color: AppTheme.primary)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.bgLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Text('Ubah Foto',
                      style: GoogleFonts.syne(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary)),
                ),
              ],
            )),
          ]),
        ),
        const SizedBox(height: 16),

        if (_errorAkun != null) _errorBox(_errorAkun!),

        _card('Informasi Dasar', [
          _field('Nama Lengkap', _nameCtrl,
              hint: 'Nama lengkap Anda',
              icon: Icons.person_outline),
          _field('Alamat Email', _emailCtrl,
              hint: 'email@contoh.com',
              icon: Icons.email_outlined,
              type: TextInputType.emailAddress),
          _field('Nomor HP', _phoneCtrl,
              hint: '08xxxxxxxxxx',
              icon: Icons.phone_outlined,
              type: TextInputType.phone),
        ]),
        const SizedBox(height: 14),

        _card('Alamat', [
          _field('Alamat Lengkap', _addressCtrl,
              hint: 'Jl. Contoh No. 1...',
              icon: Icons.home_outlined,
              maxLines: 2,
              required: false),
          Row(children: [
            Expanded(child: _field('Provinsi', _provinceCtrl,
                hint: 'Jawa Barat',
                icon: Icons.map_outlined,
                required: false)),
            const SizedBox(width: 10),
            Expanded(child: _field('Kota/Kab', _cityCtrl,
                hint: 'Bogor',
                icon: Icons.location_city_outlined,
                required: false)),
          ]),
        ]),
        const SizedBox(height: 20),

        AppButton(
          label: '💾 Simpan Informasi Akun',
          isLoading: _loadingAkun,
          onTap: _saveAkun,
        ),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAB PETANI
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildFarmerTab(double bottomPad) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPad),
      child: Column(children: [

        if (_errorFarmer != null) _errorBox(_errorFarmer!),

        _card('Data Kebun', [
          _field('Nama Kebun / Farm', _farmNameCtrl,
              hint: 'Kebun Organik Budi',
              icon: Icons.agriculture_outlined),
          Row(children: [
            Expanded(child: _field('Provinsi Kebun', _farmProvCtrl,
                hint: 'Jawa Barat',
                icon: Icons.map_outlined)),
            const SizedBox(width: 10),
            Expanded(child: _field('Kota/Kab', _farmCityCtrl,
                hint: 'Bogor',
                icon: Icons.location_city_outlined)),
          ]),
          _field('Alamat Kebun', _farmAddressCtrl,
              hint: 'Alamat lengkap lokasi kebun',
              icon: Icons.location_on_outlined,
              maxLines: 2,
              required: false),
          _field('Luas Lahan (Ha)', _farmAreaCtrl,
              hint: '1.5',
              icon: Icons.crop_square_outlined,
              type: TextInputType.number,
              required: false),
        ]),
        const SizedBox(height: 14),

        // Komoditas
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderColor, width: 1.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('Komoditas Utama',
                  style: GoogleFonts.syne(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() =>
                    _commodityCtrl.add(TextEditingController())),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.bgLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Text('+ Tambah',
                      style: GoogleFonts.syne(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary)),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            ...List.generate(_commodityCtrl.length, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: TextFormField(
                  controller: _commodityCtrl[i],
                  decoration: InputDecoration(
                    hintText: 'Contoh: Beras',
                    prefixIcon: const Icon(Icons.eco_outlined,
                        color: AppTheme.primary, size: 20),
                    suffixIcon: _commodityCtrl.length > 1
                        ? IconButton(
                            icon: const Icon(Icons.close,
                                color: AppTheme.error, size: 18),
                            onPressed: () => setState(() {
                              _commodityCtrl[i].dispose();
                              _commodityCtrl.removeAt(i);
                            }),
                          )
                        : null,
                  ),
                )),
              ]),
            )),
          ]),
        ),
        const SizedBox(height: 14),

        // Identitas
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderColor, width: 1.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('🪪 Identitas & Rekening Bank',
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF9C3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFBBF24)),
              ),
              child: Row(children: [
                const Text('⚠️', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  'NIK dan rekening bank dienkripsi AES-256. Hanya admin yang dapat melihat data asli.',
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: const Color(0xFF92400E)),
                )),
              ]),
            ),
            const SizedBox(height: 14),
            _field('NIK (KTP)', _nikCtrl,
                hint: 'Kosongkan jika tidak ingin mengubah',
                icon: Icons.badge_outlined,
                required: false),
            const SizedBox(height: 10),
            _field('Nama Bank', _bankNameCtrl,
                hint: 'BRI / BNI / BCA / Mandiri',
                icon: Icons.account_balance_outlined,
                required: false),
            const SizedBox(height: 10),
            _field('Nomor Rekening', _bankAccountCtrl,
                hint: '0123456789',
                icon: Icons.credit_card_outlined,
                type: TextInputType.number,
                required: false),
            const SizedBox(height: 10),
            _field('Nama Pemilik Rekening', _bankHolderCtrl,
                hint: 'Sesuai buku tabungan',
                icon: Icons.person_outline,
                required: false),
            const SizedBox(height: 10),
            _field('NPWP (opsional)', _npwpCtrl,
                hint: 'xx.xxx.xxx.x-xxx.xxx',
                icon: Icons.description_outlined,
                required: false),
          ]),
        ),
        const SizedBox(height: 20),

        AppButton(
          label: '🌾 Simpan Data Kebun & Identitas',
          isLoading: _loadingFarmer,
          onTap: _saveFarmer,
        ),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAB PASSWORD
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildPasswordTab(double bottomPad) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 20, 16, bottomPad),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF93C5FD)),
          ),
          child: Row(children: [
            const Text('🔐', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(child: Text(
              'Gunakan password yang kuat minimal 8 karakter, kombinasi huruf dan angka.',
              style: GoogleFonts.dmSans(
                  fontSize: 12, color: const Color(0xFF1D4ED8)),
            )),
          ]),
        ),
        const SizedBox(height: 16),

        if (_errorPass != null) _errorBox(_errorPass!),

        _card('Ganti Password', [
          _fieldPassword('Password Saat Ini', _currentPassCtrl,
              show: _showCurrentPass,
              onToggle: () => setState(() => _showCurrentPass = !_showCurrentPass)),
          _fieldPassword('Password Baru', _newPassCtrl,
              hint: 'Min. 8 karakter',
              show: _showNewPass,
              onToggle: () => setState(() => _showNewPass = !_showNewPass)),
          _fieldPassword('Konfirmasi Password Baru', _confirmPassCtrl,
              hint: 'Ulangi password baru',
              show: _showNewPass,
              onToggle: null),
        ]),
        const SizedBox(height: 20),

        AppButton(
          label: '🔐 Ganti Password',
          isLoading: _loadingPass,
          onTap: _savePassword,
        ),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HELPER WIDGETS
  // ─────────────────────────────────────────────────────────────────────────

  Widget _card(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppTheme.borderColor, width: 1.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: GoogleFonts.syne(
              fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.textDark)),
      const SizedBox(height: 14),
      ...children.map((w) => Padding(
          padding: const EdgeInsets.only(bottom: 12), child: w)).toList(),
    ]),
  );

  Widget _field(String label, TextEditingController ctrl, {
    required String hint,
    required IconData icon,
    TextInputType type = TextInputType.text,
    int maxLines = 1,
    bool required = true,
  }) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label,
        style: GoogleFonts.syne(
            fontWeight: FontWeight.w700,
            fontSize: 11, color: AppTheme.textDark)),
    const SizedBox(height: 6),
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
    ),
  ]);

  Widget _fieldPassword(String label, TextEditingController ctrl, {
    String? hint,
    required bool show,
    required VoidCallback? onToggle,
  }) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label,
        style: GoogleFonts.syne(
            fontWeight: FontWeight.w700,
            fontSize: 11, color: AppTheme.textDark)),
    const SizedBox(height: 6),
    TextFormField(
      controller: ctrl,
      obscureText: !show,
      decoration: InputDecoration(
        hintText: hint ?? '••••••••',
        prefixIcon: const Icon(Icons.lock_outline,
            color: AppTheme.primary, size: 20),
        suffixIcon: onToggle != null
            ? IconButton(
                icon: Icon(
                    show ? Icons.visibility_off : Icons.visibility,
                    color: AppTheme.textLight, size: 20),
                onPressed: onToggle,
              )
            : null,
      ),
    ),
  ]);

  Widget _errorBox(String msg) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFEE2E2),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFECACA)),
    ),
    child: Row(children: [
      const Icon(Icons.error_outline, color: Color(0xFFB91C1C), size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(msg,
          style: GoogleFonts.dmSans(
              fontSize: 13, color: const Color(0xFFB91C1C)))),
    ]),
  );
}
