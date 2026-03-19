import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import '../main_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscurePass = true;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);

    final auth = context.read<AuthProvider>();
    final err = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);

    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
    } else {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const MainScreen()));
    }
  }

  void _fillDemo(String email) {
    _emailCtrl.text = email;
    _passCtrl.text = 'password';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 32),

                // Logo
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF1A7A4A), Color(0xFF0F5C35)]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.primary.withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 6))
                    ],
                  ),
                  child: const Center(
                      child: Text('🌾', style: TextStyle(fontSize: 32))),
                ),
                const SizedBox(height: 16),
                Text('AGRILINK MBG',
                    style: GoogleFonts.syne(
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                        color: Colors.white)),
                Text('Platform Digital Pertanian',
                    style: GoogleFonts.dmSans(
                        fontSize: 13, color: Colors.white.withOpacity(0.6))),

                const SizedBox(height: 36),

                // Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 30,
                          offset: const Offset(0, 10))
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selamat Datang Kembali',
                            style: GoogleFonts.syne(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: AppTheme.textDark)),
                        const SizedBox(height: 4),
                        Text('Masuk ke akun AGRILINK MBG Anda',
                            style: GoogleFonts.dmSans(
                                fontSize: 13, color: AppTheme.textLight)),

                        const SizedBox(height: 24),

                        // Error
                        if (_error != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFFFECACA)),
                            ),
                            child: Row(children: [
                              const Icon(Icons.error_outline,
                                  color: Color(0xFFB91C1C), size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_error!,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        color: const Color(0xFFB91C1C))),
                              ),
                            ]),
                          ),

                        // Email
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Alamat Email',
                            prefixIcon: Icon(Icons.email_outlined,
                                color: AppTheme.primary),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Email wajib diisi';
                            if (!v.contains('@')) return 'Email tidak valid';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Password
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscurePass,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline,
                                color: AppTheme.primary),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePass
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined),
                              onPressed: () =>
                                  setState(() => _obscurePass = !_obscurePass),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Password wajib diisi';
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // Login Button
                        AppButton(
                          label: 'Masuk ke Dashboard',
                          isLoading: auth.isLoading,
                          onTap: _login,
                        ),
                        const SizedBox(height: 16),

                        // Register Link
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('Belum punya akun? ',
                              style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.textLight)),
                          GestureDetector(
                            onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const RegisterScreen())),
                            child: Text('Daftar di sini',
                                style: GoogleFonts.syne(fontSize: 13,
                                    fontWeight: FontWeight.w700, color: AppTheme.primary)),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Demo Accounts
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                  ),
                  child: Column(
                    children: [
                      Text('Akun Demo',
                          style: GoogleFonts.syne(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppTheme.primaryLight,
                              letterSpacing: 1)),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 3,
                        children: [
                          _demoBtn('🔧 Admin', 'admin@agrilink-mbg.id'),
                          _demoBtn('🧑‍🌾 Petani', 'budi.tani@demo.id'),
                          _demoBtn('🛒 Pembeli', 'pembeli@demo.id'),
                          _demoBtn('🍽️ Dapur MBG', 'dapur.mbg@demo.id'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Password: password',
                          style: GoogleFonts.dmSans(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.5))),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _demoBtn(String label, String email) => GestureDetector(
        onTap: () => _fillDemo(email),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.syne(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
      );
}
