import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import '../main_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _confirmCtrl= TextEditingController();

  String _selectedRole = 'buyer';
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _loading        = false;
  String? _error;

  final _roles = [
    {'value':'buyer',       'label':'Pembeli',         'icon':'🛒', 'desc':'Beli produk pertanian langsung dari petani',        'color':0xFF0EA5E9, 'bg':0xFFDBEAFE},
    {'value':'farmer',      'label':'Petani/Supplier',  'icon':'🧑‍🌾','desc':'Jual produk dan ikut tender pengadaan MBG',          'color':0xFF1A7A4A, 'bg':0xFFDCFCE7},
    {'value':'mbg_kitchen', 'label':'Dapur MBG',        'icon':'🍽️', 'desc':'Buat pengadaan bahan pangan untuk program MBG',     'color':0xFF7C3AED, 'bg':0xFFF3E8FF},
  ];

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _phoneCtrl.dispose(); _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      final api = ApiService();
      final res = await api.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        password: _passCtrl.text,
        passwordConfirmation: _confirmCtrl.text,
        role: _selectedRole,
      );

      if (res['success'] == true) {
        final token = res['data']['token'] as String;
        await api.saveToken(token);
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (r) => false,
        );
      } else {
        setState(() => _error = res['message'] ?? 'Registrasi gagal');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const SizedBox(height: 16),

              // Top bar
              Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.4), blurRadius: 16)],
                  ),
                  child: const Center(child: Text('🌾', style: TextStyle(fontSize: 22))),
                ),
                const Spacer(),
                const SizedBox(width: 36),
              ]),
              const SizedBox(height: 24),

              // Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 10))],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Text('Buat Akun Baru', style: GoogleFonts.syne(fontWeight: FontWeight.w800, fontSize: 20, color: AppTheme.textDark)),
                    Text('Bergabung dengan AGRILINK MBG', style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textLight)),
                    const SizedBox(height: 20),

                    // Error
                    if (_error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.error_outline, color: Color(0xFFB91C1C), size: 16),
                          const SizedBox(width: 8),
                          Expanded(child: Text(_error!, style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFFB91C1C)))),
                        ]),
                      ),

                    // Role Selector
                    Text('Daftar Sebagai', style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.textDark)),
                    const SizedBox(height: 10),

                    Column(children: _roles.map((role) {
                      final isSelected = _selectedRole == role['value'];
                      final color = Color(role['color'] as int);
                      final bg    = Color(role['bg'] as int);
                      return GestureDetector(
                        onTap: () => setState(() => _selectedRole = role['value'] as String),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected ? bg : const Color(0xFFF8FDF8),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isSelected ? color : const Color(0xFFE2F0E2), width: isSelected ? 2 : 1.5),
                          ),
                          child: Row(children: [
                            Text(role['icon'] as String, style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(role['label'] as String, style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 13,
                                  color: isSelected ? color : AppTheme.textDark)),
                              Text(role['desc'] as String, style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textLight)),
                            ])),
                            Container(
                              width: 20, height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: isSelected ? color : const Color(0xFFD1D5DB), width: 2),
                                color: isSelected ? color : Colors.white,
                              ),
                              child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 12) : null,
                            ),
                          ]),
                        ),
                      );
                    }).toList()),

                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFF0FDF4)),
                    const SizedBox(height: 16),

                    // Form Fields
                    _label('Nama Lengkap'),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(hintText: 'Masukkan nama lengkap',
                          prefixIcon: Icon(Icons.person_outline, color: AppTheme.primary)),
                      validator: (v) => v == null || v.isEmpty ? 'Nama wajib diisi' : v.length < 3 ? 'Minimal 3 karakter' : null,
                    ),
                    const SizedBox(height: 14),

                    _label('Alamat Email'),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(hintText: 'contoh@email.com',
                          prefixIcon: Icon(Icons.email_outlined, color: AppTheme.primary)),
                      validator: (v) => v == null || v.isEmpty ? 'Email wajib diisi' : !v.contains('@') ? 'Email tidak valid' : null,
                    ),
                    const SizedBox(height: 14),

                    _label('Nomor HP'),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(hintText: '08xxxxxxxxxx',
                          prefixIcon: Icon(Icons.phone_outlined, color: AppTheme.primary)),
                      validator: (v) => v == null || v.isEmpty ? 'Nomor HP wajib diisi' : v.length < 10 ? 'Nomor HP tidak valid' : null,
                    ),
                    const SizedBox(height: 14),

                    _label('Password'),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: _obscurePass,
                      decoration: InputDecoration(
                        hintText: 'Minimal 8 karakter',
                        prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primary),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _obscurePass = !_obscurePass),
                        ),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Password wajib diisi' : v.length < 8 ? 'Minimal 8 karakter' : null,
                    ),
                    const SizedBox(height: 14),

                    _label('Konfirmasi Password'),
                    TextFormField(
                      controller: _confirmCtrl,
                      obscureText: _obscureConfirm,
                      decoration: InputDecoration(
                        hintText: 'Ulangi password',
                        prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.primary),
                        suffixIcon: IconButton(
                          icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : v != _passCtrl.text ? 'Password tidak sama' : null,
                    ),
                    const SizedBox(height: 24),

                    // Daftar Button
                    AppButton(label: 'Daftar Sekarang', isLoading: _loading, onTap: _register),
                    const SizedBox(height: 16),

                    // Login Link
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('Sudah punya akun? ', style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textLight)),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                        child: Text('Masuk di sini', style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                      ),
                    ]),
                  ]),
                ),
              ),
              const SizedBox(height: 32),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.textDark)),
  );
}
