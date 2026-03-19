import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../models/mbg_request.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import '../marketplace/product_detail_screen.dart';
import '../marketplace/marketplace_screen.dart';
import '../mbg/mbg_list_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final ApiService _api = ApiService();
  List<Product> _featured = [];
  List<MBGRequest> _openMBG = [];
  List<ProductCategory> _categories = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.getProducts(sort: 'popular'),
        _api.getOpenMBGRequests(),
        _api.getCategories(),
      ]);
      setState(() {
        _featured = (results[0] as Map)['items'] as List<Product>;
        _openMBG = results[1] as List<MBGRequest>;
        _categories = results[2] as List<ProductCategory>;
        _loading = false;
      });
    } catch (_) { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final bottomPad = MediaQuery.of(context).padding.bottom + 80;

    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ── Header ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user != null ? 'Halo, ${user.name.split(' ').first} 👋' : 'Selamat Datang 👋',
                        style: GoogleFonts.syne(fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user?.displayRole ?? 'AGRILINK MBG',
                        style: GoogleFonts.dmSans(fontSize: 13, color: AppTheme.primaryLight),
                      ),
                    ],
                  )),
                  const SizedBox(width: 12),
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primaryLight, width: 2),
                    ),
                    child: Center(child: Text(
                      user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '🌾',
                      style: GoogleFonts.syne(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white),
                    )),
                  ),
                ]),
                const SizedBox(height: 16),
                // Search bar
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MarketplaceScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(children: [
                      Icon(Icons.search, color: Colors.white.withOpacity(0.5), size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(
                        'Cari produk pertanian...',
                        style: GoogleFonts.dmSans(fontSize: 14, color: Colors.white.withOpacity(0.4)),
                      )),
                    ]),
                  ),
                ),
              ]),
            ),
          ),

          // ── Body ────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(delegate: SliverChildListDelegate([

              // Stat Cards
              Row(children: [
                Expanded(child: StatCard(
                  icon: '🌾',
                  label: 'Produk Tersedia',
                  value: '1.200+',
                  gradient: const [Color(0xFF1A7A4A), Color(0xFF0F5C35)],
                )),
                const SizedBox(width: 12),
                Expanded(child: StatCard(
                  icon: '🏫',
                  label: 'Pengadaan MBG',
                  value: '${_openMBG.length} aktif',
                  gradient: const [Color(0xFF0EA5E9), Color(0xFF0284C7)],
                )),
              ]),
              const SizedBox(height: 24),

              // Kategori
              SectionHeader(
                title: 'Kategori',
                subtitle: 'JELAJAHI',
                actionLabel: 'Semua →',
                onAction: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MarketplaceScreen())),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 88,
                child: _loading
                    ? const Center(child: CircularProgressIndicator(
                        color: AppTheme.primary, strokeWidth: 2))
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (ctx, i) {
                          final cat = _categories[i];
                          return GestureDetector(
                            onTap: () => Navigator.push(ctx,
                                MaterialPageRoute(builder: (_) => const MarketplaceScreen())),
                            child: Container(
                              width: 76,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: const Color(0xFFD1FAE5), width: 1.5),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(cat.icon ?? '📦',
                                      style: const TextStyle(fontSize: 24)),
                                  const SizedBox(height: 5),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Text(
                                      cat.name,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.syne(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textMid),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 24),

              // Produk Unggulan
              SectionHeader(
                title: 'Produk Unggulan',
                subtitle: 'TERLARIS',
                actionLabel: 'Semua →',
                onAction: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const MarketplaceScreen())),
              ),
              const SizedBox(height: 12),

              if (_loading)
                const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
                )
              else if (_featured.isEmpty)
                const EmptyState(emoji: '📦', title: 'Belum ada produk')
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _featured.length > 6 ? 6 : _featured.length,
                  itemBuilder: (ctx, i) => ProductCard(
                    product: _featured[i],
                    onTap: () => Navigator.push(ctx, MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(product: _featured[i]))),
                  ),
                ),
              const SizedBox(height: 24),

              // MBG Banner
              if (_openMBG.isNotEmpty)
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MBGListScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF0F1F0F), Color(0xFF1A3D1A)]),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(children: [
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryLight.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                  color: AppTheme.primaryLight.withOpacity(0.3)),
                            ),
                            child: Text(
                              '${_openMBG.length} Pengadaan Aktif',
                              style: GoogleFonts.syne(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryLight),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Pengadaan MBG',
                              style: GoogleFonts.syne(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(
                            'Ajukan penawaran dan dapatkan kontrak dari dapur MBG',
                            style: GoogleFonts.dmSans(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.55),
                                height: 1.4),
                          ),
                        ],
                      )),
                      const SizedBox(width: 12),
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.arrow_forward_rounded,
                            color: AppTheme.primaryLight, size: 22),
                      ),
                    ]),
                  ),
                ),

              SizedBox(height: bottomPad),
            ])),
          ),
        ],
      ),
    );
  }
}