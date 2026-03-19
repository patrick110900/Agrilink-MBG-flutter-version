import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/order.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import '../payment/payment_method_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  late TabController _tabController;
  final Map<String, List<Order>> _orders = {};
  final Map<String, bool> _loading = {};

  final _tabs = [
    {'key': '', 'label': 'Semua'},
    {'key': 'pending', 'label': 'Menunggu'},
    {'key': 'shipped', 'label': 'Dikirim'},
    {'key': 'completed', 'label': 'Selesai'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _loadOrders('');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders(String status) async {
    if (_loading[status] == true) return;
    setState(() => _loading[status] = true);
    try {
      final orders = await _api.getMyOrders(status: status.isEmpty ? null : status);
      setState(() {
        _orders[status] = orders;
        _loading[status] = false;
      });
    } catch (_) {
      setState(() => _loading[status] = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        backgroundColor: AppTheme.dark,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryLight,
          labelColor: AppTheme.primaryLight,
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          labelStyle: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 12),
          onTap: (i) => _loadOrders(_tabs[i]['key']!),
          tabs: _tabs.map((t) => Tab(text: t['label'])).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) {
          final status = tab['key']!;
          final isLoading = _loading[status] == true;
          final orders = _orders[status] ?? [];

          return RefreshIndicator(
            color: AppTheme.primary,
            onRefresh: () => _loadOrders(status),
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : orders.isEmpty
                    ? const EmptyState(
                        emoji: '📦',
                        title: 'Belum ada pesanan',
                        subtitle: 'Pesanan Anda akan muncul di sini',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (ctx, i) => _OrderCard(
                          order: orders[i],
                          onPayTap: () => Navigator.push(
                            ctx,
                            MaterialPageRoute(
                              builder: (_) => PaymentMethodScreen(order: orders[i]),
                            ),
                          ).then((_) => _loadOrders(status)),
                        ),
                      ),
          );
        }).toList(),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onPayTap;

  const _OrderCard({required this.order, required this.onPayTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: order.needsPayment
              ? const Color(0xFFFDE68A)
              : const Color(0xFFE2F0E2),
          width: order.needsPayment ? 2 : 1.5,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(order.orderNumber,
                    style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                Text(order.farmer?.farmName ?? '-',
                    style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textLight)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor(order.status)['bg'],
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(order.statusLabel,
                  style: GoogleFonts.syne(fontSize: 10, fontWeight: FontWeight.w700,
                      color: _statusColor(order.status)['text'])),
            ),
          ]),
        ),

        // Items preview
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            order.items.map((i) => i.productName).take(2).join(', ') +
                (order.items.length > 2 ? ' +${order.items.length - 2} lainnya' : ''),
            style: GoogleFonts.dmSans(fontSize: 12, color: AppTheme.textMid),
            maxLines: 1, overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 10),

        // Footer
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: Color(0xFFF8FDF8),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Total', style: GoogleFonts.dmSans(fontSize: 11, color: AppTheme.textLight)),
              Text(order.formattedTotal,
                  style: GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.w800,
                      color: AppTheme.primary)),
            ])),
            if (order.needsPayment)
              ElevatedButton(
                onPressed: onPayTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('💳 Bayar',
                    style: GoogleFonts.syne(fontSize: 12, fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
          ]),
        ),
      ]),
    );
  }

  Map<String, Color> _statusColor(String status) {
    return switch (status) {
      'pending'    => {'bg': const Color(0xFFF3F4F6), 'text': const Color(0xFF374151)},
      'confirmed'  => {'bg': const Color(0xFFDBEAFE), 'text': const Color(0xFF1D4ED8)},
      'processing' => {'bg': const Color(0xFFF3E8FF), 'text': const Color(0xFF7C3AED)},
      'shipped'    => {'bg': const Color(0xFFFEF9C3), 'text': const Color(0xFF92400E)},
      'completed'  => {'bg': const Color(0xFFDCFCE7), 'text': const Color(0xFF15803D)},
      'cancelled'  => {'bg': const Color(0xFFFEE2E2), 'text': const Color(0xFFB91C1C)},
      _ => {'bg': const Color(0xFFF3F4F6), 'text': const Color(0xFF374151)},
    };
  }
}
