import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import 'product_detail_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final ApiService _api = ApiService();
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<Product> _products = [];
  List<ProductCategory> _categories = [];
  String _selectedCategory = '';
  String _selectedSort = 'latest';
  bool _loading = true;
  bool _loadingMore = false;
  int _currentPage = 1;
  bool _hasMore = true;

  final _sortOptions = {
    'latest': 'Terbaru',
    'popular': 'Terpopuler',
    'rating': 'Rating Tertinggi',
    'price_asc': 'Harga Terendah',
    'price_desc': 'Harga Tertinggi',
  };

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadProducts(reset: true);
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 200 &&
        !_loadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _api.getCategories();
      setState(() => _categories = cats);
    } catch (_) {}
  }

  Future<void> _loadProducts({bool reset = false}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _currentPage = 1;
        _products = [];
        _hasMore = true;
      });
    }

    try {
      final res = await _api.getProducts(
        query: _searchCtrl.text.trim(),
        category: _selectedCategory,
        sort: _selectedSort,
        page: _currentPage,
      );
      final items = res['items'] as List<Product>;
      final meta = res['meta'] as Map<String, dynamic>?;

      setState(() {
        if (reset) {
          _products = items;
        } else {
          _products.addAll(items);
        }
        _hasMore = meta != null &&
            (meta['current_page'] ?? 1) < (meta['last_page'] ?? 1);
        _loading = false;
        _loadingMore = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() {
      _loadingMore = true;
      _currentPage++;
    });
    await _loadProducts();
  }

  void _onSearch() => _loadProducts(reset: true);

  void _onCategorySelect(String slug) {
    setState(() => _selectedCategory = slug == _selectedCategory ? '' : slug);
    _loadProducts(reset: true);
  }

  void _onSortSelect(String sort) {
    setState(() => _selectedSort = sort);
    _loadProducts(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, inner) => [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: AppTheme.dark,
            expandedHeight: 130,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppTheme.darkGradient),
                padding: const EdgeInsets.fromLTRB(16, 55, 16, 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Search Bar
                    Row(children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2)),
                          ),
                          child: TextField(
                            controller: _searchCtrl,
                            onSubmitted: (_) => _onSearch(),
                            style: GoogleFonts.dmSans(
                                color: Colors.white, fontSize: 14),
                            decoration: InputDecoration(
                              hintText: 'Cari produk...',
                              hintStyle: GoogleFonts.dmSans(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 14),
                              prefixIcon: const Icon(Icons.search,
                                  color: Colors.white54, size: 20),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              filled: false,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Sort button
                      GestureDetector(
                        onTap: () => _showSortSheet(),
                        child: Container(
                          height: 44,
                          width: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.2)),
                          ),
                          child: const Icon(Icons.tune_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
            // Category Pills
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: Container(
                color: AppTheme.dark,
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  itemCount: _categories.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (ctx, i) {
                    if (i == 0) {
                      final isSelected = _selectedCategory.isEmpty;
                      return _categoryChip(
                          'Semua', '', '🌿', isSelected);
                    }
                    final cat = _categories[i - 1];
                    final isSelected = _selectedCategory == cat.slug;
                    return _categoryChip(
                        cat.name, cat.slug, cat.icon ?? '📦', isSelected);
                  },
                ),
              ),
            ),
          ),
        ],
        body: RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () => _loadProducts(reset: true),
          child: _loading
              ? const Center(
                  child:
                      CircularProgressIndicator(color: AppTheme.primary))
              : _products.isEmpty
                  ? EmptyState(
                      emoji: '🔍',
                      title: 'Produk tidak ditemukan',
                      subtitle: 'Coba ubah kata kunci atau filter',
                      buttonLabel: 'Reset Filter',
                      onButton: () {
                        _searchCtrl.clear();
                        setState(() {
                          _selectedCategory = '';
                          _selectedSort = 'latest';
                        });
                        _loadProducts(reset: true);
                      },
                    )
                  : GridView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount:
                          _products.length + (_loadingMore ? 2 : 0),
                      itemBuilder: (ctx, i) {
                        if (i >= _products.length) {
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                  color: AppTheme.primary, strokeWidth: 2),
                            ),
                          );
                        }
                        return ProductCard(
                          product: _products[i],
                          onTap: () => Navigator.push(
                            ctx,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(
                                  product: _products[i]),
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }

  Widget _categoryChip(
      String label, String slug, String icon, bool isSelected) {
    return GestureDetector(
      onTap: () => _onCategorySelect(slug),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryLight
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
              color: isSelected
                  ? AppTheme.primaryLight
                  : Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 5),
            Text(label,
                style: GoogleFonts.syne(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? AppTheme.dark : Colors.white)),
          ],
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Text('Urutkan Berdasarkan',
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppTheme.textDark)),
            const SizedBox(height: 12),
            ..._sortOptions.entries.map((e) => ListTile(
                  onTap: () {
                    Navigator.pop(ctx);
                    _onSortSelect(e.key);
                  },
                  leading: Icon(
                    e.key == _selectedSort
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: e.key == _selectedSort
                        ? AppTheme.primary
                        : AppTheme.textLight,
                  ),
                  title: Text(e.value,
                      style: GoogleFonts.syne(
                          fontWeight: e.key == _selectedSort
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: e.key == _selectedSort
                              ? AppTheme.primary
                              : AppTheme.textDark)),
                  dense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 0),
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
