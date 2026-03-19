class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? role;
  final String? roleDisplay;
  final String? avatarUrl;
  final String? address;
  final String? province;
  final String? city;
  final Farmer? farmer;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role,
    this.roleDisplay,
    this.avatarUrl,
    this.address,
    this.province,
    this.city,
    this.farmer,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int? ?? 0,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString(),
        role: json['role']?.toString(),
        roleDisplay: json['role_display']?.toString(),
        avatarUrl: json['avatar_url']?.toString(),
        address: json['address']?.toString(),
        province: json['province']?.toString(),
        city: json['city']?.toString(),
        farmer: json['farmer'] != null ? Farmer.fromJson(json['farmer']) : null,
      );

  bool get isFarmer    => role == 'farmer';
  bool get isBuyer     => role == 'buyer';
  bool get isMBGKitchen => role == 'mbg_kitchen';
  bool get isAdmin     => role == 'admin';

  String get displayRole => switch (role) {
        'farmer'      => 'Petani / Supplier',
        'buyer'       => 'Pembeli',
        'mbg_kitchen' => 'Dapur MBG',
        'admin'       => 'Administrator',
        _             => 'Pengguna',
      };
}

class Farmer {
  final int id;
  final String farmName;
  final String farmCity;
  final String farmProvince;
  final String? farmAddress;
  final double? farmArea;
  final String? bankName;
  final String? bankAccount;
  final String? bankHolder;
  final String? npwp;
  final String verificationStatus;
  final double averageRating;
  final int totalTransactions;
  final List<String> commodities;

  Farmer({
    required this.id,
    required this.farmName,
    required this.farmCity,
    required this.farmProvince,
    this.farmAddress,
    this.farmArea,
    this.bankName,
    this.bankAccount,
    this.bankHolder,
    this.npwp,
    required this.verificationStatus,
    required this.averageRating,
    required this.totalTransactions,
    required this.commodities,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        id: json['id'] as int? ?? 0,
        farmName: json['farm_name']?.toString() ?? '',
        farmCity: json['farm_city']?.toString() ?? '',
        farmProvince: json['farm_province']?.toString() ?? '',
        farmAddress: json['farm_address']?.toString(),
        farmArea: json['farm_area'] != null
            ? double.tryParse(json['farm_area'].toString())
            : null,
        bankName: json['bank_name']?.toString(),
        bankAccount: json['bank_account']?.toString(),
        bankHolder: json['bank_holder']?.toString(),
        npwp: json['npwp']?.toString(),
        verificationStatus: json['verification_status']?.toString() ?? 'pending',
        averageRating: double.tryParse(json['average_rating'].toString()) ?? 0,
        totalTransactions: json['total_transactions'] as int? ?? 0,
        commodities: List<String>.from(json['commodities'] ?? []),
      );

  bool get isVerified => verificationStatus == 'verified';
}
