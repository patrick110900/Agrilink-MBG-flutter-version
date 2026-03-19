import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../utils/theme.dart';
import '../auth/login_screen.dart';
import '../farmer/farmer_products_screen.dart';
import 'profile_edit_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 32),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.primaryLight,
                    child: Text(
                        user?.name.isNotEmpty == true
                            ? user!.name[0].toUpperCase()
                            : '🌾',
                        style: GoogleFonts.syne(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryDark)),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.name ?? 'Pengguna',
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                          color: Colors.white)),
                  Text(user?.email ?? '',
                      style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.6))),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: AppTheme.primaryLight.withOpacity(0.3)),
                    ),
                    child: Text(user?.displayRole ?? 'Pengguna',
                        style: GoogleFonts.syne(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryLight)),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Farmer info
                  if (user?.farmer != null) ...[
                    _section('Informasi Kebun', [
                      _item(Icons.agriculture_outlined,
                          user!.farmer!.farmName, 'Nama Kebun'),
                      _item(Icons.location_on_outlined,
                          '${user.farmer!.farmCity}, ${user.farmer!.farmProvince}',
                          'Lokasi'),
                      _item(Icons.star_rounded,
                          '${user.farmer!.averageRating.toStringAsFixed(1)} / 5.0',
                          'Rating'),
                      _item(Icons.receipt_long_outlined,
                          '${user.farmer!.totalTransactions} transaksi',
                          'Total Transaksi'),
                      _item(
                          user.farmer!.isVerified
                              ? Icons.verified
                              : Icons.pending_outlined,
                          user.farmer!.isVerified
                              ? 'Terverifikasi ✓'
                              : 'Menunggu Verifikasi',
                          'Status',
                          color: user.farmer!.isVerified
                              ? AppTheme.success
                              : AppTheme.warning),
                    ]),
                    const SizedBox(height: 16),
                  ],

                  // Account info
                  _section('Informasi Akun', [
                    _item(Icons.person_outline, user?.name ?? '-', 'Nama'),
                    _item(Icons.email_outlined, user?.email ?? '-', 'Email'),
                    _item(Icons.phone_outlined, user?.phone ?? '-', 'Telepon'),
                  ]),
                  const SizedBox(height: 16),

                  // Menu
                  _section('Lainnya', [
                    _menuItem(Icons.edit_outlined, 'Edit Profil & Data Saya',
                        () => Navigator.push(context, MaterialPageRoute(
                            builder: (_) => const ProfileEditScreen()))),
                    _menuItem(Icons.info_outline, 'Tentang Aplikasi',
                        () => _showAbout(context)),
                    if (user?.isFarmer == true || user?.farmer != null)
                      _menuItem(Icons.inventory_2_outlined, 'Kelola Produk Saya',
                          () => Navigator.push(context, MaterialPageRoute(
                              builder: (_) => const FarmerProductsScreen()))),
                    _menuItem(Icons.language_outlined, 'Buka Web App', () {}),
                    _menuItem(Icons.help_outline, 'Bantuan & FAQ', () {}),
                  ]),
                  const SizedBox(height: 16),

                  // Logout
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text('Keluar',
                                style: GoogleFonts.syne(
                                    fontWeight: FontWeight.w700)),
                            content: Text(
                                'Apakah Anda yakin ingin keluar?',
                                style: GoogleFonts.dmSans()),
                            actions: [
                              TextButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, false),
                                  child: Text('Batal',
                                      style: GoogleFonts.syne(
                                          color: AppTheme.textMid))),
                              ElevatedButton(
                                  onPressed: () =>
                                      Navigator.pop(ctx, true),
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.error),
                                  child: Text('Keluar',
                                      style: GoogleFonts.syne(
                                          color: Colors.white))),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          await auth.logout();
                          Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const LoginScreen()),
                              (r) => false);
                        }
                      },
                      icon: const Icon(Icons.logout, color: AppTheme.error),
                      label: Text('Keluar dari Akun',
                          style: GoogleFonts.syne(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.error)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: AppTheme.error, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> items) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.syne(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppTheme.primaryLight,
                  letterSpacing: 1)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFFE2F0E2), width: 1.5),
            ),
            child: Column(
              children: List.generate(items.length, (i) => Column(
                children: [
                  items[i],
                  if (i < items.length - 1)
                    const Divider(height: 1, color: Color(0xFFF0FDF4)),
                ],
              )),
            ),
          ),
        ],
      );

  Widget _item(IconData icon, String value, String label,
      {Color? color}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Icon(icon, color: color ?? AppTheme.primary, size: 20),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: AppTheme.textLight)),
            Text(value,
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: color ?? AppTheme.textDark)),
          ]),
        ]),
      );

  Widget _menuItem(IconData icon, String label, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Icon(icon, color: AppTheme.primary, size: 20),
            const SizedBox(width: 12),
            Expanded(
                child: Text(label,
                    style: GoogleFonts.syne(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textDark))),
            const Icon(Icons.chevron_right, color: AppTheme.textLight),
          ]),
        ),
      );

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'AGRILINK MBG',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
            child: Text('🌾', style: TextStyle(fontSize: 24))),
      ),
      children: [
        Text(
          'Platform digital yang menghubungkan petani lokal dengan pembeli dan dapur MBG melalui sistem marketplace transparan.',
          style: GoogleFonts.dmSans(fontSize: 13),
        ),
      ],
    );
  }
}
