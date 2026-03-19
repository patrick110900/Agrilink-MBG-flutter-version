class MBGRequest {
  final int id;
  final String requestNumber;
  final String title;
  final String? description;
  final String deliveryCity;
  final String deliveryProvince;
  final String deliveryDate;
  final String bidDeadline;
  final double? estimatedBudget;
  final String status;
  final Map<String, dynamic>? kitchen;
  final List<MBGRequestItem> items;
  final List<dynamic> bids;

  MBGRequest({
    required this.id,
    required this.requestNumber,
    required this.title,
    this.description,
    required this.deliveryCity,
    required this.deliveryProvince,
    required this.deliveryDate,
    required this.bidDeadline,
    this.estimatedBudget,
    required this.status,
    this.kitchen,
    required this.items,
    required this.bids,
  });

  factory MBGRequest.fromJson(Map<String, dynamic> json) => MBGRequest(
        id: json['id'],
        requestNumber: json['request_number'] ?? '',
        title: json['title'] ?? '',
        description: json['description'],
        deliveryCity: json['delivery_city'] ?? '',
        deliveryProvince: json['delivery_province'] ?? '',
        deliveryDate: json['delivery_date'] ?? '',
        bidDeadline: json['bid_deadline'] ?? '',
        estimatedBudget: json['estimated_budget'] != null
            ? double.tryParse(json['estimated_budget'].toString())
            : null,
        status: json['status'] ?? 'open',
        kitchen: json['kitchen'],
        items: (json['items'] as List? ?? [])
            .map((e) => MBGRequestItem.fromJson(e))
            .toList(),
        bids: json['bids'] as List? ?? [],
      );

  bool get isOpen => status == 'open';
  String get kitchenName => kitchen?['name'] ?? '-';

  String get statusLabel => switch (status) {
        'draft' => 'Draft',
        'open' => 'Menerima Penawaran',
        'evaluating' => 'Evaluasi',
        'awarded' => 'Pemenang Dipilih',
        'completed' => 'Selesai',
        'cancelled' => 'Dibatalkan',
        _ => status,
      };

  String get formattedBudget {
    if (estimatedBudget == null) return '-';
    final val = estimatedBudget!.toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return 'Rp $val';
  }
}

class MBGRequestItem {
  final int id;
  final String itemName;
  final double quantity;
  final String unit;
  final String? specifications;
  final double? maxPricePerUnit;
  final Map<String, dynamic>? category;

  MBGRequestItem({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.unit,
    this.specifications,
    this.maxPricePerUnit,
    this.category,
  });

  factory MBGRequestItem.fromJson(Map<String, dynamic> json) => MBGRequestItem(
        id: json['id'],
        itemName: json['item_name'] ?? '',
        quantity: double.tryParse(json['quantity'].toString()) ?? 0,
        unit: json['unit'] ?? 'kg',
        specifications: json['specifications'],
        maxPricePerUnit: json['max_price_per_unit'] != null
            ? double.tryParse(json['max_price_per_unit'].toString())
            : null,
        category: json['category'],
      );

  String get categoryIcon => category?['icon'] ?? '📦';
}
