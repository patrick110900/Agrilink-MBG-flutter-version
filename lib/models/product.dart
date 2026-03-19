class Product {
  final int id;
  final String name;
  final String slug;
  final String? description;
  final String unit;
  final double price;
  final double minOrder;
  final double stock;
  final List<String>? images;
  final String? originCity;
  final String? originProvince;
  final bool isOrganic;
  final bool availableForMbg;
  final String status;
  final double averageRating;
  final int totalSold;
  final ProductCategory? category;
  final ProductFarmer? farmer;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.unit,
    required this.price,
    required this.minOrder,
    required this.stock,
    this.images,
    this.originCity,
    this.originProvince,
    required this.isOrganic,
    required this.availableForMbg,
    required this.status,
    required this.averageRating,
    required this.totalSold,
    this.category,
    this.farmer,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        name: json['name'],
        slug: json['slug'] ?? '',
        description: json['description'],
        unit: json['unit'] ?? 'kg',
        price: double.tryParse(json['price'].toString()) ?? 0,
        minOrder: double.tryParse(json['min_order'].toString()) ?? 1,
        stock: double.tryParse(json['stock'].toString()) ?? 0,
        images: json['images'] != null
            ? List<String>.from(json['images'])
            : null,
        originCity: json['origin_city'],
        originProvince: json['origin_province'],
        isOrganic: json['is_organic'] == true || json['is_organic'] == 1,
        availableForMbg:
            json['available_for_mbg'] == true || json['available_for_mbg'] == 1,
        status: json['status'] ?? 'active',
        averageRating:
            double.tryParse(json['average_rating'].toString()) ?? 0,
        totalSold: json['total_sold'] ?? 0,
        category: json['category'] != null
            ? ProductCategory.fromJson(json['category'])
            : null,
        farmer: json['farmer'] != null
            ? ProductFarmer.fromJson(json['farmer'])
            : null,
      );

  String get formattedPrice =>
      'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  String? get primaryImage {
    if (images != null && images!.isNotEmpty) {
      final img = images!.first;
      if (img.startsWith('http')) return img;
      return '${AppBaseUrl.storage}/$img';
    }
    return null;
  }
}

class AppBaseUrl {
  static const String storage = 'http://10.0.2.2:8000/storage';
}

class ProductCategory {
  final int id;
  final String name;
  final String slug;
  final String? icon;

  ProductCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        id: json['id'],
        name: json['name'],
        slug: json['slug'],
        icon: json['icon'],
      );
}

class ProductFarmer {
  final int id;
  final String farmName;
  final String farmCity;
  final String farmProvince;
  final double averageRating;
  final Map<String, dynamic>? user;

  ProductFarmer({
    required this.id,
    required this.farmName,
    required this.farmCity,
    required this.farmProvince,
    required this.averageRating,
    this.user,
  });

  factory ProductFarmer.fromJson(Map<String, dynamic> json) => ProductFarmer(
        id: json['id'] as int? ?? 0,
        farmName: json['farm_name']?.toString() ?? '',
        farmCity: json['farm_city']?.toString() ?? '',
        farmProvince: json['farm_province']?.toString() ?? '',
        averageRating:
            double.tryParse(json['average_rating'].toString()) ?? 0,
        user: json['user'],
      );

  String get farmerName => user?['name'] ?? farmName;
  String? get avatarUrl => user?['avatar_url'];
}
