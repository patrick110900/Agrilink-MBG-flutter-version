import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../models/farmer_reputation.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final ApiService _api = ApiService();
  List<FarmerReputation> _top = [];
  List<FarmerReputation> _all = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getLeaderboard();
      setState(() {
        _top = res['top'] as List<FarmerReputation>;
        _all = res['all'] as List<FarmerReputation>;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 28),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppTheme.primaryLight.withOpacity(0.3)),
                    ),
                    child: Text('⭐ Sistem Reputasi',
                        style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w700,
                            color: AppTheme.primaryLight)),
                  ),
                  const SizedBox(height: 12),
                  Text('Leaderboard Petani',
                      style: GoogleFonts.syne(fontSize: 22, fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  Text('Peringkat berdasarkan rating & transaksi',
                      style: GoogleFonts.dmSans(fontSize: 13, color: Colors.white54)),
                ]),
              ),
            ),

            if (_loading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              )
            else ...[

              // Badge System
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SectionHeader(title: 'Sistem Badge', subtitle: 'REWARD'),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 2.8,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: [
                        _badgeTile('💎', 'Diamond', 'Rating ≥4.8 & 50+ transaksi',
                            const Color(0xFF1E40AF), const Color(0xFFDBEAFE)),
                        _badgeTile('🥇', 'Gold', 'Rating ≥4.5 & 20+ transaksi',
                            const Color(0xFF92400E), const Color(0xFFFEF9C3)),
                        _badgeTile('🥈', 'Silver', 'Rating ≥4.0 & 10+ transaksi',
                            const Color(0xFF374151), const Color(0xFFF3F4F6)),
                        _badgeTile('🌱', 'New', 'Petani baru terverifikasi',
                            const Color(0xFF15803D), const Color(0xFFDCFCE7)),
                      ],
                    ),
                  ]),
                ),
              ),

              // Top 3 Podium
              if (_top.length >= 3)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SectionHeader(title: 'Podium Teratas', subtitle: 'TERBAIK'),
                      const SizedBox(height: 12),
                      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Expanded(child: _podiumCard(_top[1], '🥈', 2)),
                        const SizedBox(width: 8),
                        Expanded(flex: 2, child: _podiumCard(_top[0], '🏆', 1, isFirst: true)),
                        const SizedBox(width: 8),
                        Expanded(child: _podiumCard(_top[2], '🥉', 3)),
                      ]),
                    ]),
                  ),
                ),

              // Full List
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: SectionHeader(title: 'Semua Petani', subtitle: 'TERVERIFIKASI'),
                ),
              ),

              _all.isEmpty
                  ? const SliverFillRemaining(
                      child: EmptyState(emoji: '🌾', title: 'Belum ada petani terverifikasi'),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => _farmerTile(_all[i], i),
                        childCount: _all.length,
                      ),
                    ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _badgeTile(String icon, String label, String desc, Color color, Color bg) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(label, style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w700,
                color: color)),
            Text(desc, style: GoogleFonts.dmSans(fontSize: 9, color: color.withOpacity(0.7)),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
        ]),
      );

  Widget _podiumCard(FarmerReputation f, String medal, int rank, {bool isFirst = false}) {
    final badge = f.badge;
    return Container(
      padding: EdgeInsets.all(isFirst ? 16 : 12),
      decoration: BoxDecoration(
        color: isFirst ? AppTheme.dark : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isFirst ? AppTheme.primaryLight : const Color(0xFFE2F0E2),
          width: isFirst ? 2 : 1.5,
        ),
        boxShadow: isFirst ? [BoxShadow(
          color: AppTheme.primary.withOpacity(0.25),
          blurRadius: 16, offset: const Offset(0, 6),
        )] : null,
      ),
      child: Column(children: [
        Text(medal, style: TextStyle(fontSize: isFirst ? 28 : 22)),
        const SizedBox(height: 6),
        CircleAvatar(
          radius: isFirst ? 24 : 18,
          backgroundColor: const Color(0xFFDCFCE7),
          child: Text(
            f.farmName.isNotEmpty ? f.farmName[0] : '🌾',
            style: GoogleFonts.syne(fontWeight: FontWeight.w800,
                fontSize: isFirst ? 18 : 14,
                color: AppTheme.primary),
          ),
        ),
        const SizedBox(height: 6),
        Text(f.farmName,
            textAlign: TextAlign.center,
            maxLines: 2, overflow: TextOverflow.ellipsis,
            style: GoogleFonts.syne(
                fontSize: isFirst ? 12 : 10,
                fontWeight: FontWeight.w700,
                color: isFirst ? Colors.white : AppTheme.textDark)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: badge.bgColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('${badge.icon} ${badge.label}',
              style: GoogleFonts.syne(fontSize: 8, fontWeight: FontWeight.w700,
                  color: badge.textColor)),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
          Text(f.averageRating.toStringAsFixed(1),
              style: GoogleFonts.syne(fontSize: 12, fontWeight: FontWeight.w800,
                  color: isFirst ? Colors.white : AppTheme.textDark)),
        ]),
      ]),
    );
  }

  Widget _farmerTile(FarmerReputation f, int index) {
    final badge = f.badge;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2F0E2), width: 1.5),
      ),
      child: Row(children: [
        // Rank
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            color: index < 3
                ? [const Color(0xFFFEF9C3), const Color(0xFFF3F4F6),
                   const Color(0xFFFEF3C7)][index]
                : const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              index < 3 ? ['🥇', '🥈', '🥉'][index] : '#${index + 1}',
              style: GoogleFonts.syne(fontSize: index < 3 ? 14 : 11,
                  fontWeight: FontWeight.w800,
                  color: index < 3 ? null : AppTheme.primary),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Avatar
        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFFDCFCE7),
          child: Text(
            f.farmName.isNotEmpty ? f.farmName[0] : '🌾',
            style: GoogleFonts.syne(fontWeight: FontWeight.w800,
                color: AppTheme.primary),
          ),
        ),
        const SizedBox(width: 10),

        // Info
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(f.farmName,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700,
                      color: AppTheme.textDark)),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: badge.bgColor, borderRadius: BorderRadius.circular(999),
              ),
              child: Text('${badge.icon} ${badge.label}',
                  style: GoogleFonts.syne(fontSize: 8, fontWeight: FontWeight.w700,
                      color: badge.textColor)),
            ),
          ]),
          Text('${f.farmCity} · ${f.commodities.take(2).join(', ')}',
              style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textLight),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
        const SizedBox(width: 8),

        // Rating
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Row(children: [
            const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
            Text(f.averageRating.toStringAsFixed(1),
                style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w800,
                    color: AppTheme.textDark)),
          ]),
          Text('${f.totalRatings} ulasan',
              style: GoogleFonts.dmSans(fontSize: 10, color: AppTheme.textLight)),
        ]),
      ]),
    );
  }
}
