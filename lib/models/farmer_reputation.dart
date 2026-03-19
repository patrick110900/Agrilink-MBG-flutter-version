import 'package:flutter/material.dart';

class FarmerReputation {
  final int id;
  final String farmName;
  final String farmCity;
  final String farmProvince;
  final double averageRating;
  final int totalRatings;
  final int totalTransactions;
  final String verificationStatus;
  final List<String> commodities;
  final ReputationUser? user;

  FarmerReputation({
    required this.id,
    required this.farmName,
    required this.farmCity,
    required this.farmProvince,
    required this.averageRating,
    required this.totalRatings,
    required this.totalTransactions,
    required this.verificationStatus,
    required this.commodities,
    this.user,
  });

  factory FarmerReputation.fromJson(Map<String, dynamic> json) =>
      FarmerReputation(
        id: json['id'],
        farmName: json['farm_name'] ?? '',
        farmCity: json['farm_city'] ?? '',
        farmProvince: json['farm_province'] ?? '',
        averageRating: double.tryParse(json['average_rating'].toString()) ?? 0,
        totalRatings: json['total_ratings'] ?? 0,
        totalTransactions: json['total_transactions'] ?? 0,
        verificationStatus: json['verification_status'] ?? 'pending',
        commodities: List<String>.from(json['commodities'] ?? []),
        user: json['user'] != null ? ReputationUser.fromJson(json['user']) : null,
      );

  BadgeInfo get badge {
    if (averageRating >= 4.8 && totalTransactions >= 50) {
      return BadgeInfo('💎', 'Diamond', const Color(0xFF1E40AF), const Color(0xFFDBEAFE));
    }
    if (averageRating >= 4.5 && totalTransactions >= 20) {
      return BadgeInfo('🥇', 'Gold', const Color(0xFF92400E), const Color(0xFFFEF9C3));
    }
    if (averageRating >= 4.0 && totalTransactions >= 10) {
      return BadgeInfo('🥈', 'Silver', const Color(0xFF374151), const Color(0xFFF3F4F6));
    }
    if (averageRating >= 3.5 && totalTransactions >= 3) {
      return BadgeInfo('🥉', 'Bronze', const Color(0xFFB45309), const Color(0xFFFEF3C7));
    }
    return BadgeInfo('🌱', 'New Farmer', const Color(0xFF15803D), const Color(0xFFDCFCE7));
  }

  bool get isVerified => verificationStatus == 'verified';
}

class BadgeInfo {
  final String icon;
  final String label;
  final Color textColor;
  final Color bgColor;

  const BadgeInfo(this.icon, this.label, this.textColor, this.bgColor);
}

class ReputationUser {
  final String name;
  final String? avatarUrl;

  ReputationUser({required this.name, this.avatarUrl});

  factory ReputationUser.fromJson(Map<String, dynamic> json) => ReputationUser(
        name: json['name'] ?? '',
        avatarUrl: json['avatar_url'],
      );
}
