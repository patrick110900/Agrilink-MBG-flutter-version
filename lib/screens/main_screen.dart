import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import 'dashboard/home_tab.dart';
import 'marketplace/marketplace_screen.dart';
import 'mbg/mbg_list_screen.dart';
import 'orders/orders_screen.dart';
import 'reputation/leaderboard_screen.dart';
import 'profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeTab(),
    MarketplaceScreen(),
    MBGListScreen(),
    OrdersScreen(),
    LeaderboardScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, -4))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_rounded,         Icons.home_outlined,          'Beranda'),
                _navItem(1, Icons.storefront_rounded,   Icons.storefront_outlined,    'Produk'),
                _navItem(2, Icons.receipt_long_rounded, Icons.receipt_long_outlined,  'MBG'),
                _navItem(3, Icons.shopping_bag_rounded, Icons.shopping_bag_outlined,  'Pesanan'),
                _navItem(4, Icons.star_rounded,         Icons.star_border_rounded,    'Reputasi'),
                _navItem(5, Icons.person_rounded,       Icons.person_outline,         'Profil'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(isActive ? activeIcon : inactiveIcon,
              color: isActive ? AppTheme.primary : const Color(0xFF9CA3AF), size: 22),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.syne(
              fontSize: 9,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppTheme.primary : const Color(0xFF9CA3AF))),
        ]),
      ),
    );
  }
}
