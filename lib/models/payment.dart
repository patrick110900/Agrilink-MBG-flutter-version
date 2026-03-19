class Payment {
  final int id;
  final String paymentCode;
  final int orderId;
  final double amount;
  final String method;
  final String status;
  final String? virtualAccount;
  final String? qrisImageUrl;
  final String? qrisCode;
  final double? codFee;
  final String? courierName;
  final String? transferProof;
  final DateTime? expiredAt;
  final DateTime? paidAt;

  Payment({
    required this.id,
    required this.paymentCode,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.status,
    this.virtualAccount,
    this.qrisImageUrl,
    this.qrisCode,
    this.codFee,
    this.courierName,
    this.transferProof,
    this.expiredAt,
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json['id'] as int? ?? 0,
        paymentCode: json['payment_code']?.toString() ?? '',
        orderId: json['order_id'] as int? ?? 0,
        amount: double.tryParse(json['amount'].toString()) ?? 0,
        method: json['method']?.toString() ?? '',
        status: json['status']?.toString() ?? 'pending',
        virtualAccount: json['virtual_account']?.toString(),
        qrisImageUrl: json['qris_image_url']?.toString(),
        qrisCode: json['qris_code']?.toString(),
        codFee: json['cod_fee'] != null
            ? double.tryParse(json['cod_fee'].toString())
            : null,
        courierName: json['courier_name']?.toString(),
        transferProof: json['transfer_proof']?.toString(),
        expiredAt: json['expired_at'] != null
            ? DateTime.tryParse(json['expired_at'])
            : null,
        paidAt: json['paid_at'] != null
            ? DateTime.tryParse(json['paid_at'])
            : null,
      );

  String get methodLabel => switch (method) {
        'transfer_bri'     => 'Transfer BRI',
        'transfer_bni'     => 'Transfer BNI',
        'transfer_bca'     => 'Transfer BCA',
        'transfer_mandiri' => 'Transfer Mandiri',
        'qris'             => 'QRIS',
        'cod'              => 'COD (Bayar di Tempat)',
        _ => method,
      };

  String get statusLabel => switch (status) {
        'pending'              => 'Menunggu',
        'waiting_confirmation' => 'Menunggu Konfirmasi',
        'confirmed'            => '✓ Terkonfirmasi',
        'failed'               => 'Gagal',
        'refunded'             => 'Dikembalikan',
        'expired'              => 'Kadaluarsa',
        _ => status,
      };

  String get formattedAmount =>
      'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';

  bool get isConfirmed => status == 'confirmed';
  bool get isExpired =>
      expiredAt != null &&
      expiredAt!.isBefore(DateTime.now()) &&
      status != 'confirmed';
  bool get isBank => method.startsWith('transfer_');
}
