import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product.dart';
import 'checkout_screen.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  double _quantity = 1;

  @override
  void initState() {
    super.initState();
    _quantity = widget.product.minOrder;
  }

  String get _totalFormatted {
    final total = _quantity * widget.product.price;
    return 'Rp ${total.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: CustomScrollView(
        slivers: [
          // App Bar with image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppTheme.dark,
            flexibleSpace: FlexibleSpaceBar(
              background: p.primaryImage != null
                  ? CachedNetworkImage(
                      imageUrl: p.primaryImage!,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFFDCFCE7),
                        child: const Center(
                            child: Text('🌾',
                                style: TextStyle(fontSize: 64))),
                      ),
                    )
                  : Container(
                      color: const Color(0xFFDCFCE7),
                      child: const Center(
                          child:
                              Text('🌾', style: TextStyle(fontSize: 64))),
                    ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badges
                    Row(children: [
                      if (p.isOrganic)
                        AppBadge(
                            label: '🌱 Organik',
                            color: const Color(0xFF15803D),
                            backgroundColor: const Color(0xFFDCFCE7)),
                      if (p.availableForMbg) ...[
                        const SizedBox(width: 8),
                        AppBadge(
                            label: 'MBG',
                            color: const Color(0xFF0284C7),
                            backgroundColor: const Color(0xFFDBEAFE)),
                      ],
                    ]),
                    const SizedBox(height: 10),

                    // Name
                    Text(p.name,
                        style: GoogleFonts.syne(
                            fontWeight: FontWeight.w800,
                            fontSize: 22,
                            color: AppTheme.textDark)),

                    // Rating
                    if (p.averageRating > 0) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.star_rounded,
                            color: Color(0xFFF59E0B), size: 16),
                        const SizedBox(width: 4),
                        Text(p.averageRating.toStringAsFixed(1),
                            style: GoogleFonts.syne(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppTheme.textDark)),
                        Text(
                            ' · ${p.totalSold} terjual',
                            style: GoogleFonts.dmSans(
                                fontSize: 13,
                                color: AppTheme.textLight)),
                      ]),
                    ],
                    const SizedBox(height: 16),

                    // Price box
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFFBBF7D0), width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Row(children: [
                            Text(p.formattedPrice,
                                style: GoogleFonts.syne(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 24,
                                    color: AppTheme.primary)),
                            Text('/${p.unit}',
                                style: GoogleFonts.dmSans(
                                    fontSize: 14,
                                    color: AppTheme.textLight)),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(
                                child: Text(
                                    'Min. ${p.minOrder} ${p.unit}',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        color: AppTheme.textMid))),
                            Text('Stok: ${p.stock} ${p.unit}',
                                style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textDark)),
                          ]),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Farmer info
                    if (p.farmer != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFE2F0E2), width: 1.5),
                        ),
                        child: Row(children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: const Color(0xFFDCFCE7),
                            child: Text(
                                p.farmer!.farmName.isNotEmpty
                                    ? p.farmer!.farmName[0]
                                    : '🌾',
                                style: GoogleFonts.syne(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.farmer!.farmName,
                                    style: GoogleFonts.syne(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: AppTheme.textDark)),
                                Text(
                                    '${p.farmer!.farmCity}, ${p.farmer!.farmProvince}',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        color: AppTheme.textLight)),
                              ],
                            ),
                          ),
                          Row(children: [
                            const Icon(Icons.star_rounded,
                                color: Color(0xFFF59E0B), size: 14),
                            Text(
                                p.farmer!.averageRating.toStringAsFixed(1),
                                style: GoogleFonts.syne(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark)),
                          ]),
                        ]),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Description
                    if (p.description != null) ...[
                      Text('Deskripsi',
                          style: GoogleFonts.syne(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppTheme.textDark)),
                      const SizedBox(height: 8),
                      Text(p.description!,
                          style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: AppTheme.textMid,
                              height: 1.6)),
                      const SizedBox(height: 16),
                    ],

                    // Quantity selector
                    Text('Jumlah (${p.unit})',
                        style: GoogleFonts.syne(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppTheme.textDark)),
                    const SizedBox(height: 10),
                    Row(children: [
                      _qtyBtn(Icons.remove, () {
                        if (_quantity > p.minOrder) {
                          setState(() => _quantity -= 1);
                        }
                      }),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FDF8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFFD1FAE5), width: 1.5),
                          ),
                          child: Text(
                            _quantity.toStringAsFixed(
                                _quantity == _quantity.roundToDouble()
                                    ? 0
                                    : 1),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.syne(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: AppTheme.textDark),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      _qtyBtn(Icons.add, () {
                        if (_quantity < p.stock) {
                          setState(() => _quantity += 1);
                        }
                      }),
                    ]),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // Bottom Order Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x10000000), blurRadius: 20)],
        ),
        child: Row(children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total',
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppTheme.textLight)),
                Text(_totalFormatted,
                    style: GoogleFonts.syne(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: AppTheme.primary)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: () {
                if (p.farmer == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Info petani tidak tersedia'),
                    behavior: SnackBarBehavior.floating,
                  ));
                  return;
                }
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CheckoutScreen(product: p, quantity: _quantity),
                ));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text('🛒  Pesan Sekarang',
                  style: GoogleFonts.syne(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.white)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: const Color(0xFFD1FAE5), width: 1.5),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
      );
}
