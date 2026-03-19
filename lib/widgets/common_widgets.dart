import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../utils/theme.dart';

// ── APP BUTTON ──────────────────────────────────────────────────────────────

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool outline;
  final IconData? icon;
  final Color? color;

  const AppButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.outline = false,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? AppTheme.primary;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outline
          ? OutlinedButton.icon(
              onPressed: isLoading ? null : onTap,
              icon: icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: bg,
                side: BorderSide(color: bg, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                textStyle: GoogleFonts.syne(fontWeight: FontWeight.w700),
              ),
            )
          : ElevatedButton(
              onPressed: isLoading ? null : onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 18),
                          const SizedBox(width: 8),
                        ],
                        Text(label,
                            style: GoogleFonts.syne(fontWeight: FontWeight.w700)),
                      ],
                    ),
            ),
    );
  }
}

// ── STAT CARD ───────────────────────────────────────────────────────────────

class StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final String? sub;
  final List<Color> gradient;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.sub,
    this.gradient = const [AppTheme.primary, AppTheme.primaryDark],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: gradient.first.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(value,
              style: GoogleFonts.syne(
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: Colors.white)),
          Text(label,
              style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.9))),
          if (sub != null)
            Text(sub!,
                style: GoogleFonts.dmSans(
                    fontSize: 11, color: Colors.white.withOpacity(0.65))),
        ],
      ),
    );
  }
}

// ── PRODUCT CARD ─────────────────────────────────────────────────────────────

class ProductCard extends StatelessWidget {
  final dynamic product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2F0E2), width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
  child: ClipRRect(
    borderRadius:
        const BorderRadius.vertical(top: Radius.circular(16)),
    child: product.primaryImage != null
        ? CachedNetworkImage(
            imageUrl: product.primaryImage!,
            fit: BoxFit.cover,
            placeholder: (_, __) => _shimmer(),
            errorWidget: (_, __, ___) => _placeholder(),
          )
        : _placeholder(),
  ),
),
            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (product.isOrganic)
                        _chip('🌱 Organik', const Color(0xFF16A34A),
                            const Color(0xFFDCFCE7)),
                      if (product.availableForMbg) ...[
                        const SizedBox(width: 4),
                        _chip('MBG', const Color(0xFF0EA5E9),
                            const Color(0xFFDBEAFE)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.syne(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: const Color(0xFF0F1F0F))),
                  const SizedBox(height: 2),
                  Text(
                      '${product.farmer?.farmName ?? ''} · ${product.originCity ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                          fontSize: 10, color: AppTheme.textLight)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${product.formattedPrice}/${product.unit}',
                          style: GoogleFonts.syne(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: AppTheme.primary),
                        ),
                      ),
                      if (product.averageRating > 0)
                        Row(children: [
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFF59E0B), size: 13),
                          Text(
                              product.averageRating.toStringAsFixed(1),
                              style: GoogleFonts.syne(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMid)),
                        ]),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color color, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(label,
            style: GoogleFonts.syne(
                fontSize: 9, fontWeight: FontWeight.w700, color: color)),
      );

  Widget _placeholder() => Container(
        color: const Color(0xFFDCFCE7),
        child: const Center(
            child: Text('🌾', style: TextStyle(fontSize: 32))),
      );

  Widget _shimmer() => Shimmer.fromColors(
        baseColor: const Color(0xFFE8F5E9),
        highlightColor: const Color(0xFFF0FDF4),
        child: Container(color: Colors.white),
      );
}

// ── SECTION HEADER ───────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtitle != null)
                Text(subtitle!,
                    style: GoogleFonts.syne(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryLight,
                        letterSpacing: 1.2)),
              Text(title,
                  style: GoogleFonts.syne(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark)),
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!,
                style: GoogleFonts.syne(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary)),
          ),
      ],
    );
  }
}

// ── APP BADGE ────────────────────────────────────────────────────────────────

class AppBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;

  const AppBadge({
    super.key,
    required this.label,
    this.color = AppTheme.primary,
    this.backgroundColor = const Color(0xFFDCFCE7),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: GoogleFonts.syne(
              fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

// ── EMPTY STATE ──────────────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String? subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;

  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    this.subtitle,
    this.buttonLabel,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: GoogleFonts.syne(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppTheme.textDark)),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                      fontSize: 13, color: AppTheme.textLight)),
            ],
            if (buttonLabel != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: 200,
                child: AppButton(label: buttonLabel!, onTap: onButton),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
