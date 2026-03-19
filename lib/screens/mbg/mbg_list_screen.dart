import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../models/mbg_request.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import 'mbg_detail_screen.dart';

class MBGListScreen extends StatefulWidget {
  const MBGListScreen({super.key});

  @override
  State<MBGListScreen> createState() => _MBGListScreenState();
}

class _MBGListScreenState extends State<MBGListScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  late TabController _tabController;

  List<MBGRequest> _openRequests = [];
  Map<String, dynamic>? _transparency;
  List<MBGRequest> _allRequests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _api.getOpenMBGRequests(),
        _api.getMBGTransparency(),
      ]);
      setState(() {
        _openRequests = results[0] as List<MBGRequest>;
        final trans = results[1] as Map<String, dynamic>;
        _transparency = trans['summary'];
        _allRequests = trans['items'] as List<MBGRequest>;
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
      body: NestedScrollView(
        headerSliverBuilder: (ctx, inner) => [
          SliverAppBar(
            pinned: true,
            expandedHeight: 160,
            backgroundColor: AppTheme.dark,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppTheme.darkGradient),
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pengadaan MBG',
                        style: GoogleFonts.syne(
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            color: Colors.white)),
                    Text('Program Makan Bergizi Gratis',
                        style: GoogleFonts.dmSans(
                            fontSize: 13, color: AppTheme.primaryLight)),
                  ],
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppTheme.primaryLight,
              indicatorWeight: 3,
              labelColor: AppTheme.primaryLight,
              unselectedLabelColor: Colors.white54,
              labelStyle: GoogleFonts.syne(
                  fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: '📋 Pengadaan Aktif'),
                Tab(text: '📊 Transparansi'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOpenRequests(),
            _buildTransparency(),
          ],
        ),
      ),
    );
  }

  Widget _buildOpenRequests() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.primary));
    }
    if (_openRequests.isEmpty) {
      return const EmptyState(
        emoji: '📭',
        title: 'Tidak ada pengadaan aktif',
        subtitle: 'Cek kembali nanti untuk pengadaan baru dari dapur MBG.',
      );
    }
    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _loadData,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, MediaQuery.of(context).padding.bottom + 80),
        itemCount: _openRequests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) => _MBGRequestCard(
          request: _openRequests[i],
          onTap: () => Navigator.push(ctx,
              MaterialPageRoute(
                  builder: (_) => MBGDetailScreen(request: _openRequests[i]))),
        ),
      ),
    );
  }

  Widget _buildTransparency() {
    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, MediaQuery.of(context).padding.bottom + 80),
        child: Column(children: [
          if (_transparency != null) ...[
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                StatCard(icon: '📋', label: 'Total Pengadaan',
                    value: '${_transparency!['total_procurement'] ?? 0}',
                    gradient: const [Color(0xFF1A7A4A), Color(0xFF0F5C35)]),
                StatCard(icon: '🟢', label: 'Pengadaan Aktif',
                    value: '${_transparency!['active_requests'] ?? 0}',
                    gradient: const [Color(0xFF0EA5E9), Color(0xFF0284C7)]),
                StatCard(icon: '🧑‍🌾', label: 'Petani Terlibat',
                    value: '${_transparency!['total_farmers_involved'] ?? 0}',
                    gradient: const [Color(0xFF7C3AED), Color(0xFF6D28D9)]),
                StatCard(icon: '💰', label: 'Total Anggaran',
                    value: 'Rp ${_formatNumber(_transparency!['total_budget_rp'] ?? 0)}',
                    gradient: const [Color(0xFFD97706), Color(0xFFB45309)]),
              ],
            ),
            const SizedBox(height: 20),
          ],
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF93C5FD), width: 1.5),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ℹ️', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(child: Text(
                'Semua data pengadaan MBG ditampilkan secara terbuka untuk mencegah manipulasi harga dan memastikan akuntabilitas anggaran.',
                style: GoogleFonts.dmSans(
                    fontSize: 13, color: const Color(0xFF1D4ED8), height: 1.5),
              )),
            ]),
          ),
          const SizedBox(height: 20),
          if (_allRequests.isNotEmpty) ...[
            const SectionHeader(title: 'Riwayat Pengadaan'),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _allRequests.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) => _MBGRequestCard(
                request: _allRequests[i],
                onTap: () => Navigator.push(ctx, MaterialPageRoute(
                    builder: (_) => MBGDetailScreen(request: _allRequests[i]))),
              ),
            ),
          ] else
            const EmptyState(
              emoji: '📊',
              title: 'Belum ada data pengadaan',
              subtitle: 'Data akan muncul setelah pengadaan selesai.',
            ),
        ]),
      ),
    );
  }

  String _formatNumber(dynamic val) {
    final num = double.tryParse(val.toString()) ?? 0;
    if (num >= 1000000000) return '${(num / 1000000000).toStringAsFixed(1)}M';
    if (num >= 1000000) return '${(num / 1000000).toStringAsFixed(1)}Jt';
    if (num >= 1000) return '${(num / 1000).toStringAsFixed(0)}Rb';
    return num.toStringAsFixed(0);
  }
}

// ── MBG Request Card ─────────────────────────────────────────────────────────

class _MBGRequestCard extends StatelessWidget {
  final MBGRequest request;
  final VoidCallback onTap;

  const _MBGRequestCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2F0E2), width: 1.5),
          boxShadow: const [BoxShadow(
              color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Status + Deadline row
          Row(children: [
            Flexible(child: _statusBadge(request.status, request.statusLabel)),
            if (request.isOpen) ...[
              const SizedBox(width: 6),
              Flexible(child: Text(
                '⏱ ${request.bidDeadline.length > 10 ? request.bidDeadline.substring(0, 10) : request.bidDeadline}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: GoogleFonts.dmSans(
                    fontSize: 10,
                    color: const Color(0xFFDC2626),
                    fontWeight: FontWeight.w600),
              )),
            ],
          ]),
          const SizedBox(height: 8),

          // Title
          Text(request.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.syne(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppTheme.textDark)),
          const SizedBox(height: 4),

          // Kitchen & Location
          Row(children: [
            const Text('🏫', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Expanded(child: Text(
              request.kitchenName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textLight),
            )),
          ]),
          Row(children: [
            const Text('📍', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Expanded(child: Text(
              '${request.deliveryCity}, ${request.deliveryProvince}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textLight),
            )),
          ]),
          const SizedBox(height: 10),

          // Items chips — pakai Wrap agar tidak overflow
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: request.items.take(2).map((item) {
              return Container(
                constraints: const BoxConstraints(maxWidth: 200),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFD1FAE5)),
                ),
                child: Text(
                  '${item.categoryIcon} ${item.itemName} (${item.quantity.toStringAsFixed(0)} ${item.unit})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(fontSize: 10, color: AppTheme.textMid),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),

          // Footer
          Row(children: [
            Expanded(child: Text(
              '${request.bids.length} penawaran',
              style: GoogleFonts.syne(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary),
            )),
            Text('Lihat Detail →',
                style: GoogleFonts.syne(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary)),
          ]),
        ]),
      ),
    );
  }

  Widget _statusBadge(String status, String label) {
    final colors = switch (status) {
      'open'       => [const Color(0xFF15803D), const Color(0xFFDCFCE7)],
      'evaluating' => [const Color(0xFFA16207), const Color(0xFFFEF9C3)],
      'awarded'    => [const Color(0xFF1D4ED8), const Color(0xFFDBEAFE)],
      'completed'  => [const Color(0xFF065F46), const Color(0xFFD1FAE5)],
      _            => [const Color(0xFF374151), const Color(0xFFF3F4F6)],
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: colors[1], borderRadius: BorderRadius.circular(999)),
      child: Text(label,
          style: GoogleFonts.syne(
              fontSize: 10, fontWeight: FontWeight.w700, color: colors[0])),
    );
  }
}