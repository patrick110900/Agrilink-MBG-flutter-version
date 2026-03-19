import 'payment.dart';

class Order {
  final int id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final double total;
  final double subtotal;
  final double shippingCost;
  final String? notes;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String shippingCity;
  final String? shippingProvince;
  final DateTime createdAt;
  final List<OrderItem> items;
  final OrderFarmer? farmer;
  final Payment? latestPayment;

  Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.total,
    required this.subtotal,
    required this.shippingCost,
    this.notes,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.shippingCity,
    this.shippingProvince,
    required this.createdAt,
    required this.items,
    this.farmer,
    this.latestPayment,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as int? ?? 0,
        orderNumber: json['order_number'] ?? '',
        status: json['status'] ?? 'pending',
        paymentStatus: json['payment_status'] ?? 'unpaid',
        total: double.tryParse(json['total'].toString()) ?? 0,
        subtotal: double.tryParse(json['subtotal'].toString()) ?? 0,
        shippingCost: double.tryParse(json['shipping_cost'].toString()) ?? 0,
        notes: json['notes'],
        recipientName: json['recipient_name'] ?? '',
        recipientPhone: json['recipient_phone'] ?? '',
        shippingAddress: json['shipping_address'] ?? '',
        shippingCity: json['shipping_city'] ?? '',
        shippingProvince: json['shipping_province'],
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        items: (json['items'] as List? ?? [])
            .map((e) => OrderItem.fromJson(e))
            .toList(),
        farmer: json['farmer'] != null
            ? OrderFarmer.fromJson(json['farmer'])
            : null,
        latestPayment: json['latest_payment'] != null
            ? Payment.fromJson(json['latest_payment'])
            : null,
      );

  String get formattedTotal =>
      'Rp ${total.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  bool get needsPayment =>
      paymentStatus == 'unpaid' &&
      !['cancelled', 'refunded'].contains(status);

  String get statusLabel => switch (status) {
        'pending'    => 'Menunggu',
        'confirmed'  => 'Dikonfirmasi',
        'processing' => 'Diproses',
        'shipped'    => 'Dikirim',
        'completed'  => 'Selesai',
        'cancelled'  => 'Dibatalkan',
        _ => status,
      };
}

class OrderItem {
  final int id;
  final String productName;
  final double quantity;
  final String unit;
  final double price;
  final double subtotal;
  final String? productImage;

  OrderItem({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.price,
    required this.subtotal,
    this.productImage,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        id: json['id'] as int? ?? 0,
        productName: json['product_name'] ?? '',
        quantity: double.tryParse(json['quantity'].toString()) ?? 0,
        unit: json['unit'] ?? 'kg',
        price: double.tryParse(json['price'].toString()) ?? 0,
        subtotal: double.tryParse(json['subtotal'].toString()) ?? 0,
        productImage: json['product']?['primary_image'],
      );
}

class OrderFarmer {
  final int id;
  final String farmName;
  final String farmCity;
  final String? avatarUrl;

  OrderFarmer({
    required this.id,
    required this.farmName,
    required this.farmCity,
    this.avatarUrl,
  });

  factory OrderFarmer.fromJson(Map<String, dynamic> json) => OrderFarmer(
        id: json['id'] as int? ?? 0,
        farmName: json['farm_name'] ?? '',
        farmCity: json['farm_city'] ?? '',
        avatarUrl: json['user']?['avatar_url'],
      );
}
