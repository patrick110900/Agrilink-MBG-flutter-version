import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/mbg_request.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class MBGDetailScreen extends StatefulWidget {
  final MBGRequest request;
  const MBGDetailScreen({super.key, required this.request});

  @override
  State<MBGDetailScreen> createState() => _MBGDetailScreenState();
}

class _MBGDetailScreenState extends State<MBGDetailScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _bids = [];
  bool _loadingBids = true;
  Map<String, dynamic>? _requestInfo;

  @override
  void initState() {
    super.initState();
    _loadBids();
  }

  Future<void> _loadBids() async {
    try {
      final res = await _api.getMBGRequestBids(widget.request.id);
      setState(() {
        _bids = res['data'] as List? ?? [];
        _requestInfo = res['request'];
        _loadingBids = false;
      });
    } catch (_) {
      setState(() => _loadingBids = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: Text(req.requestNumber),
        backgroundColor: AppTheme.dark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF0F1F0F), Color(0xFF1A3D1A)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                            color: AppTheme.primaryLight.withOpacity(0.3)),
                      ),
                      child: Text(req.statusLabel,
                          style: GoogleFonts.syne(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryLight)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Text(req.title,
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: Colors.white)),
                  const SizedBox(height: 12),
                  _infoRow('🏫', req.kitchenName),
                  _infoRow('📍',
                      '${req.deliveryCity}, ${req.deliveryProvince}'),
                  _infoRow('🗓', 'Kirim: ${req.deliveryDate}'),
                  _infoRow('⏱', 'Batas: ${req.bidDeadline}'),
                  if (req.estimatedBudget != null)
                    _infoRow('💰', 'Anggaran: ${req.formattedBudget}'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Items needed
            Text('Kebutuhan Bahan Pangan',
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppTheme.textDark)),
            const SizedBox(height: 10),
            ...req.items.map((item) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: const Color(0xFFE2F0E2), width: 1.5),
                  ),
                  child: Row(children: [
                    Text(item.categoryIcon,
                        style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.itemName,
                              style: GoogleFonts.syne(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppTheme.textDark)),
                          Text(
                              '${item.quantity.toStringAsFixed(0)} ${item.unit}',
                              style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  color: AppTheme.textMid)),
                          if (item.specifications != null)
                            Text('Spek: ${item.specifications}',
                                style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    color: AppTheme.textLight)),
                        ],
                      ),
                    ),
                    if (item.maxPricePerUnit != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Maks.',
                              style: GoogleFonts.dmSans(
                                  fontSize: 10,
                                  color: AppTheme.textLight)),
                          Text(
                              'Rp ${item.maxPricePerUnit!.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                              style: GoogleFonts.syne(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: const Color(0xFFD97706))),
                        ],
                      ),
                  ]),
                )),

            const SizedBox(height: 20),

            // Bids (transparent)
            Row(children: [
              Expanded(
                  child: Text('Daftar Penawaran',
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppTheme.textDark))),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('${_bids.length} penawaran',
                    style: GoogleFonts.syne(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary)),
              ),
            ]),
            const SizedBox(height: 10),

            if (_loadingBids)
              const Center(
                  child:
                      CircularProgressIndicator(color: AppTheme.primary))
            else if (_bids.isEmpty)
              const EmptyState(
                emoji: '📭',
                title: 'Belum ada penawaran',
                subtitle: 'Jadilah yang pertama mengajukan!',
              )
            else
              ...List.generate(_bids.length, (i) {
                final bid = _bids[i];
                final isWinner = bid['status'] == 'accepted';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isWinner
                        ? const Color(0xFFF0FDF4)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: isWinner
                            ? const Color(0xFFBBF7D0)
                            : const Color(0xFFE2F0E2),
                        width: 1.5),
                  ),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: i == 0
                            ? const Color(0xFFFEF9C3)
                            : const Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(i == 0 ? '🥇' : '${i + 1}',
                            style: GoogleFonts.syne(
                                fontWeight: FontWeight.w800,
                                fontSize: i == 0 ? 16 : 13)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(
                                  bid['farmer_name'] ?? '-',
                                  style: GoogleFonts.syne(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: AppTheme.textDark)),
                            ),
                            if (isWinner)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius:
                                      BorderRadius.circular(999),
                                ),
                                child: Text('🏆 Pemenang',
                                    style: GoogleFonts.syne(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primary)),
                              ),
                          ]),
                          Text(bid['farmer_location'] ?? '',
                              style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  color: AppTheme.textLight)),
                          if (bid['farmer_rating'] != null)
                            Row(children: [
                              const Icon(Icons.star_rounded,
                                  color: Color(0xFFF59E0B), size: 12),
                              Text(
                                  double.tryParse(bid['farmer_rating']
                                              .toString())
                                          ?.toStringAsFixed(1) ??
                                      '-',
                                  style: GoogleFonts.syne(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textMid)),
                            ]),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                            _formatRupiah(bid['total_price'] ?? 0),
                            style: GoogleFonts.syne(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: AppTheme.primary)),
                        Text('total penawaran',
                            style: GoogleFonts.dmSans(
                                fontSize: 10,
                                color: AppTheme.textLight)),
                      ],
                    ),
                  ]),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 8),
          Text(text,
              style: GoogleFonts.dmSans(
                  fontSize: 13, color: Colors.white.withOpacity(0.75))),
        ]),
      );

  String _formatRupiah(dynamic val) {
    final num = double.tryParse(val.toString()) ?? 0;
    return 'Rp ${num.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }
}
