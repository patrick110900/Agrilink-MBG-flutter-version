import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/product.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import 'add_product_screen.dart';

class FarmerProductsScreen extends StatefulWidget {
  const FarmerProductsScreen({super.key});

  @override
  State<FarmerProductsScreen> createState() => _FarmerProductsScreenState();
}

class _FarmerProductsScreenState extends State<FarmerProductsScreen> {
  final ApiService _api = ApiService();
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    try {
      final res = await _api.getMyProducts();
      setState(() {
        _products = res;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteProduct(Product p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus Produk',
            style: GoogleFonts.syne(fontWeight: FontWeight.w700)),
        content: Text('Yakin hapus "${p.name}"?',
            style: GoogleFonts.dmSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal',
                style: GoogleFonts.syne(color: AppTheme.textMid)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error),
            child: Text('Hapus',
                style: GoogleFonts.syne(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _api.deleteProduct(p.id);
        _loadProducts();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Produk "${p.name}" dihapus',
                style: GoogleFonts.dmSans()),
            backgroundColor: AppTheme.primary,
            behavior: SnackBarBehavior.floating,
          ));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString(), style: GoogleFonts.dmSans()),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Produk Saya'),
        backgroundColor: AppTheme.dark,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.primaryLight),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddProductScreen()),
            ).then((_) => _loadProducts()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddProductScreen()),
        ).then((_) => _loadProducts()),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Tambah Produk',
            style: GoogleFonts.syne(
                fontWeight: FontWeight.w700, color: Colors.white)),
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: _loadProducts,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary))
            : _products.isEmpty
                ? EmptyState(
                    emoji: '📦',
                    title: 'Belum ada produk',
                    subtitle: 'Tambahkan produk pertama Anda',
                    buttonLabel: '+ Tambah Produk',
                    onButton: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddProductScreen()),
                    ).then((_) => _loadProducts()),
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                        16, 16, 16,
                        MediaQuery.of(context).padding.bottom + 80),
                    itemCount: _products.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) =>
                        _ProductCard(
                          product: _products[i],
                          onDelete: () => _deleteProduct(_products[i]),
                          onEdit: () => Navigator.push(
                            ctx,
                            MaterialPageRoute(
                              builder: (_) => AddProductScreen(
                                  product: _products[i]),
                            ),
                          ).then((_) => _loadProducts()),
                        ),
                  ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _ProductCard({
    required this.product,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2F0E2), width: 1.5),
      ),
      child: Row(children: [
        // Image
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
          child: SizedBox(
            width: 90, height: 90,
            child: product.primaryImage != null
                ? Image.network(product.primaryImage!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFDCFCE7),
                      child: const Center(
                          child: Text('🌾',
                              style: TextStyle(fontSize: 28))),
                    ))
                : Container(
                    color: const Color(0xFFDCFCE7),
                    child: const Center(
                        child:
                            Text('🌾', style: TextStyle(fontSize: 28))),
                  ),
          ),
        ),
        // Info
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(children: [
                Expanded(
                  child: Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppTheme.textDark)),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: product.status == 'active'
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    product.status == 'active' ? 'Aktif' : 'Nonaktif',
                    style: GoogleFonts.syne(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: product.status == 'active'
                            ? const Color(0xFF15803D)
                            : const Color(0xFFB91C1C)),
                  ),
                ),
              ]),
              const SizedBox(height: 4),
              Text(
                '${product.formattedPrice}/${product.unit}',
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppTheme.primary),
              ),
              Text(
                'Stok: ${product.stock} ${product.unit}',
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: AppTheme.textLight),
              ),
              const SizedBox(height: 8),
              Row(children: [
                // Edit
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: const Color(0xFFBBF7D0)),
                    ),
                    child: Text('Edit',
                        style: GoogleFonts.syne(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary)),
                  ),
                ),
                const SizedBox(width: 8),
                // Delete
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: const Color(0xFFFECACA)),
                    ),
                    child: Text('Hapus',
                        style: GoogleFonts.syne(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.error)),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
