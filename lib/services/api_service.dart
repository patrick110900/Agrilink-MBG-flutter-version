import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/mbg_request.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../models/farmer_reputation.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  late Dio _dio;

  ApiService._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.tokenKey);
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) => handler.next(error),
    ));
  }

  // ── AUTH ──────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await _dio.post('/login', data: {
        'email': email, 'password': password, 'device_name': 'agrilink-flutter',
      });
      return res.data;
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<void> logout() async {
    try { await _dio.post('/logout'); } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
  }

  Future<User> getMe() async {
    try {
      final res = await _dio.get('/me');
      return User.fromJson(res.data['data']);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  Future<bool> isLoggedIn() async => (await getToken()) != null;

  // ── PRODUCTS ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getProducts({
    String? query, String? category, int page = 1,
    bool mbgOnly = false, String sort = 'latest',
  }) async {
    try {
      final params = <String, dynamic>{'page': page};
      if (query != null && query.isNotEmpty) params['q'] = query;
      if (category != null && category.isNotEmpty) params['category'] = category;
      if (mbgOnly) params['mbg_only'] = 1;
      if (sort != 'latest') params['sort'] = sort;

      final res = await _dio.get('/products', queryParameters: params);
      return {
        'items': (res.data['data'] as List).map((e) => Product.fromJson(e)).toList(),
        'meta': res.data['meta'],
      };
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Product> getProduct(int id) async {
    try {
      final res = await _dio.get('/products/$id');
      return Product.fromJson(res.data['data']);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<List<ProductCategory>> getCategories() async {
    try {
      final res = await _dio.get('/categories');
      return (res.data['data'] as List).map((e) => ProductCategory.fromJson(e)).toList();
    } on DioException catch (e) { throw _handleError(e); }
  }

  // ── MBG ───────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getMBGTransparency({int page = 1}) async {
    try {
      final res = await _dio.get('/mbg/transparency', queryParameters: {'page': page});
      return {
        'summary': res.data['summary'],
        'items': ((res.data['data']?['data']) as List? ?? [])
            .map((e) => MBGRequest.fromJson(e)).toList(),
        'meta': res.data['data']?['meta'],
      };
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<List<MBGRequest>> getOpenMBGRequests() async {
    try {
      final res = await _dio.get('/mbg/open');
      return ((res.data['data']?['data']) as List? ?? [])
          .map((e) => MBGRequest.fromJson(e)).toList();
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Map<String, dynamic>> getMBGRequestBids(int requestId) async {
    try {
      final res = await _dio.get('/mbg/$requestId/bids');
      return res.data;
    } on DioException catch (e) { throw _handleError(e); }
  }

  // ── ORDERS ────────────────────────────────────────────────────────────────

  Future<List<Order>> getMyOrders({String? status}) async {
    try {
      final params = <String, dynamic>{};
      if (status != null) params['status'] = status;
      final res = await _dio.get('/orders', queryParameters: params);
      return ((res.data['data']) as List? ?? [])
          .map((e) => Order.fromJson(e)).toList();
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Order> getOrder(int id) async {
    try {
      final res = await _dio.get('/orders/$id');
      return Order.fromJson(res.data['data']);
    } on DioException catch (e) { throw _handleError(e); }
  }

  // ── PAYMENTS ──────────────────────────────────────────────────────────────

  Future<Payment> createPayment(int orderId, String method) async {
    try {
      final res = await _dio.post('/payments', data: {
        'order_id': orderId,
        'method': method,
      });
      return Payment.fromJson(res.data['data']);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Payment> getPayment(int paymentId) async {
    try {
      final res = await _dio.get('/payments/$paymentId');
      return Payment.fromJson(res.data['data']);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Map<String, dynamic>> getPaymentInstructions(int paymentId) async {
    try {
      final res = await _dio.get('/payments/$paymentId/instructions');
      return res.data['data'];
    } on DioException catch (e) { throw _handleError(e); }
  }

  // ── REPUTATION / LEADERBOARD ──────────────────────────────────────────────

  Future<Map<String, dynamic>> getLeaderboard({int page = 1}) async {
    try {
      final res = await _dio.get('/reputation/leaderboard', queryParameters: {'page': page});
      final top = ((res.data['top_farmers']) as List? ?? [])
          .map((e) => FarmerReputation.fromJson(e)).toList();
      final all = ((res.data['data']?['data']) as List? ?? [])
          .map((e) => FarmerReputation.fromJson(e)).toList();
      return {'top': top, 'all': all, 'meta': res.data['data']?['meta']};
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Map<String, dynamic>> getFarmerReputation(int farmerId) async {
    try {
      final res = await _dio.get('/reputation/farmer/$farmerId');
      return res.data['data'];
    } on DioException catch (e) { throw _handleError(e); }
  }

  // ── ERROR ─────────────────────────────────────────────────────────────────

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map) {
        if (data['message'] != null) return data['message'].toString();
        if (data['errors'] != null) {
          final errors = data['errors'] as Map;
          return errors.values.first is List
              ? (errors.values.first as List).first.toString()
              : errors.values.first.toString();
        }
      }
      return 'Error ${e.response!.statusCode}';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Tidak dapat terhubung ke server. Pastikan Laravel berjalan.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}

// Extension to expose dio for register (workaround)
extension ApiServiceRegister on ApiService {
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required String role,
  }) async {
    try {
      final res = await _dio.post('/register', data: {
        'name'                 : name,
        'email'                : email,
        'phone'                : phone,
        'password'             : password,
        'password_confirmation': passwordConfirmation,
        'role'                 : role,
        'device_name'          : 'agrilink-flutter',
      });
      return res.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
}

extension ApiServiceOrders on ApiService {
  Future<dynamic> createOrder({
    required int farmerId,
    required List<Map<String, dynamic>> items,
    required String recipientName,
    required String recipientPhone,
    required String shippingAddress,
    required String shippingCity,
    required String shippingProvince,
    String? notes,
  }) async {
    try {
      final res = await _dio.post('/orders', data: {
        'farmer_id'        : farmerId,
        'items'            : items,
        'recipient_name'   : recipientName,
        'recipient_phone'  : recipientPhone,
        'shipping_address' : shippingAddress,
        'shipping_city'    : shippingCity,
        'shipping_province': shippingProvince,
        'notes'            : notes,
      });

      if (res.data['success'] == true) {
        return Order.fromJson(res.data['data']);
      }
      throw res.data['message'] ?? 'Gagal membuat pesanan';
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }
}

extension ApiServiceFarmer on ApiService {
  // Produk milik petani yang login
  Future<List<Product>> getMyProducts() async {
    try {
      final res = await _dio.get('/farmer/products');
      return (res.data['data'] as List)
          .map((e) => Product.fromJson(e))
          .toList();
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Product> addProduct(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/farmer/products', data: data);
      return Product.fromJson(res.data['data']);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<Product> updateProduct(int id, Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/farmer/products/$id', data: data);
      return Product.fromJson(res.data['data']);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _dio.delete('/farmer/products/$id');
    } on DioException catch (e) { throw _handleError(e); }
  }
}

extension ApiServiceProfile on ApiService {
  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      await _dio.patch('/profile', data: data);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<void> updateFarmerProfile(Map<String, dynamic> data) async {
    try {
      await _dio.patch('/profile/farmer', data: data);
    } on DioException catch (e) { throw _handleError(e); }
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      await _dio.patch('/profile/password', data: {
        'current_password'      : currentPassword,
        'password'              : newPassword,
        'password_confirmation' : confirmPassword,
      });
    } on DioException catch (e) { throw _handleError(e); }
  }
}
