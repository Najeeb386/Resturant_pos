import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class ApiService {
  static String get defaultBaseUrl {
    return 'https://dinedesk.thezerobug.com/api/v1';
  }

  static String baseUrl = defaultBaseUrl;

  static String get serverDomain {
    return 'https://dinedesk.thezerobug.com';
  }

  static String getImageUrl(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    String cleanPath = path.trim();
    if (cleanPath.startsWith('http://') || cleanPath.startsWith('https://')) {
      return cleanPath;
    }
    if (cleanPath.startsWith('/')) {
      cleanPath = cleanPath.substring(1);
    }
    if (cleanPath.startsWith('storage/')) {
      return '$serverDomain/$cleanPath';
    }
    return '$serverDomain/storage/$cleanPath';
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('api_token');
  }

  static Future<bool> isLoggedIn() async {
    String? token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('api_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_token', token);
  }

  static Future<Map<String, dynamic>?> fetchAppVersion() async {
    try {
      await initUrl();
      final response = await http.get(Uri.parse('$baseUrl/app-version'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      if (kDebugMode) print('fetchAppVersion API error: $e');
    }
    return null;
  }

  static Future<void> saveBaseUrl(String url) async {
    String cleanUrl = url.trim();
    while (cleanUrl.endsWith('/')) {
      cleanUrl = cleanUrl.substring(0, cleanUrl.length - 1);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('base_url', cleanUrl);
    baseUrl = cleanUrl;
  }

  static Future<void> initUrl() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedUrl = prefs.getString('base_url');
    if (savedUrl != null && savedUrl.isNotEmpty && (!kIsWeb || !savedUrl.contains('10.0.2.2'))) {
      String cleanUrl = savedUrl.trim();
      while (cleanUrl.endsWith('/')) {
        cleanUrl = cleanUrl.substring(0, cleanUrl.length - 1);
      }
      baseUrl = cleanUrl;
    } else {
      baseUrl = defaultBaseUrl;
    }
  }

  static Future<Map<String, String>> getHeaders() async {
    String? token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    await initUrl();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['token'] != null) {
          await saveToken(data['token']);
        }
        return data;
      } else {
        try {
          final err = jsonDecode(response.body);
          throw Exception(err['message'] ?? 'Login failed (${response.statusCode})');
        } catch (e) {
          if (e.toString().contains('Exception:')) rethrow;
          throw Exception('Login failed with status code ${response.statusCode}');
        }
      }
    } catch (e) {
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('Server Connection Error ($baseUrl): ${e.toString().replaceAll('ClientException: ', '')}');
    }
  }

  static Future<Map<String, dynamic>> fetchBootstrapData() async {
    await initUrl();
    final headers = await getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/bootstrap'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      await logout();
      throw Exception('UNAUTHORIZED_401');
    } else if (response.statusCode == 402 || response.statusCode == 403) {
      throw Exception('SUBSCRIPTION_LOCKED_${response.statusCode}');
    } else {
      throw Exception('Failed to fetch bootstrap data: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> syncOfflineOrders(List<Map<String, dynamic>> ordersJson) async {
    await initUrl();
    final headers = await getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/sync/orders'),
      headers: headers,
      body: jsonEncode({'orders': ordersJson}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Order sync failed: ${response.body}');
    }
  }

  static Future<bool> updateOrderStatus(int serverId, String status, {String? paymentStatus}) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final body = <String, dynamic>{'status': status};
      if (paymentStatus != null) body['payment_status'] = paymentStatus;

      final response = await http.patch(
        Uri.parse('$baseUrl/orders/$serverId/status'),
        headers: headers,
        body: jsonEncode(body),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Update status error: $e');
      return false;
    }
  }

  static Future<bool> confirmOrderUpdate(int serverId) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/orders/$serverId/confirm-update'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Confirm update error: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> createTable(String tableNumber, int capacity) async {
    await initUrl();
    final headers = await getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/tables'),
      headers: headers,
      body: jsonEncode({
        'table_number': tableNumber,
        'capacity': capacity,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to create table: ${response.body}');
    }
  }

  static Future<bool> updateTable(int id, {String? tableNumber, int? capacity, String? status}) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final body = <String, dynamic>{};
      if (tableNumber != null) body['table_number'] = tableNumber;
      if (capacity != null) body['capacity'] = capacity;
      if (status != null) body['status'] = status;

      final response = await http.patch(
        Uri.parse('$baseUrl/tables/$id'),
        headers: headers,
        body: jsonEncode(body),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Update table error: $e');
      return false;
    }
  }

  static Future<bool> deleteTable(int id) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/tables/$id'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) print('Delete table error: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> requestPasswordResetOtp(String email) async {
    await initUrl();
    final response = await http.post(
      Uri.parse('$baseUrl/forgot-password'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> verifyPasswordResetOtp(String email, String otp) async {
    await initUrl();
    final response = await http.post(
      Uri.parse('$baseUrl/verify-otp'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'otp': otp}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> resetPasswordWithOtp(String email, String otp, String newPassword) async {
    await initUrl();
    final response = await http.post(
      Uri.parse('$baseUrl/reset-password'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'email': email,
        'otp': otp,
        'password': newPassword,
        'password_confirmation': newPassword,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>?> saveMenuItem({
    int? id,
    required String name,
    required int categoryId,
    required double price,
    double costPrice = 0.0,
    int stockQuantity = 50,
    String? description,
    String? imageUrl,
    bool isDeal = false,
    List<MenuItemVariant>? variants,
    List<DealSubItem>? dealItems,
  }) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final body = <String, dynamic>{
        if (id != null && id > 0 && id < 2000000000) 'id': id,
        'name': name,
        'category_id': categoryId,
        'price': price,
        'cost_price': costPrice,
        'stock_quantity': stockQuantity,
        'description': description ?? '',
        'image_url': imageUrl ?? '',
        'is_deal': isDeal ? 1 : 0,
        if (variants != null) 'variants': variants.map((v) => v.toJson()).toList(),
        if (dealItems != null) 'dealItems': dealItems.map((d) => d.toJson()).toList(),
      };

      final response = await http.post(
        Uri.parse('$baseUrl/menu/items/save'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Save menu item error: $e');
      return null;
    }
  }

  static Future<bool> deleteMenuItem(int id) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/menu/items/$id'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) print('Delete menu item error: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> saveCategory({int? id, required String name}) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final body = <String, dynamic>{
        if (id != null && id > 0 && id < 2000000000) 'id': id,
        'name': name,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/categories/save'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      if (kDebugMode) print('Save category error: $e');
      return null;
    }
  }

  static Future<bool> deleteCategory(int id) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/categories/$id'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) print('Delete category error: $e');
      return false;
    }
  }

  static Future<bool> updateRestaurantSettings({
    String? name,
    String? phone,
    String? email,
    String? gstNumber,
    String? address,
    String? currency,
    String? currencySymbol,
    double? taxPercentage,
    String? primaryColor,
    List<String>? paymentMethods,
    bool? bypassKitchen,
    String? receiptHeader,
    String? receiptFooter,
    String? openingTime,
    String? closingTime,
    double? openingCash,
    Map<String, dynamic>? kotSettings,
  }) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final body = <String, dynamic>{
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (gstNumber != null) 'gst_number': gstNumber,
        if (address != null) 'address': address,
        if (currency != null) 'currency': currency,
        if (currencySymbol != null) 'currency_symbol': currencySymbol,
        if (taxPercentage != null) 'tax_percentage': taxPercentage,
        if (primaryColor != null) 'primary_color': primaryColor,
        if (paymentMethods != null) 'payment_methods': paymentMethods,
        if (bypassKitchen != null) 'kitchen_bypass': bypassKitchen,
        if (receiptHeader != null) 'receipt_header': receiptHeader,
        if (receiptFooter != null) 'receipt_footer': receiptFooter,
        if (openingTime != null) 'opening_time': openingTime,
        if (closingTime != null) 'closing_time': closingTime,
        if (openingCash != null) 'opening_cash': openingCash,
        if (kotSettings != null) 'kot_settings': kotSettings,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/settings/update'),
        headers: headers,
        body: jsonEncode(body),
      );

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) print('Update settings error: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword) async {
    await initUrl();
    final headers = await getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/change-password'),
      headers: headers,
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> closeShift(Map<String, dynamic> shiftData) async {
    await initUrl();
    final headers = await getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/shift/close'),
      headers: headers,
      body: jsonEncode(shiftData),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>?> saveExpense({
    int? id,
    required double amount,
    required String category,
    required String date,
    String? notes,
    String? title,
  }) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/expenses/save'),
        headers: headers,
        body: jsonEncode({
          if (id != null && id > 0 && id < 100000000) 'id': id,
          'amount': amount,
          'category': category,
          'date': date,
          'notes': notes ?? title,
          'title': title,
        }),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      if (kDebugMode) print('saveExpense API error: $e');
    }
    return null;
  }

  static Future<bool> deleteExpense(int id) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/expenses/$id'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) print('deleteExpense API error: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> saveInventoryItem({
    int? id,
    required String name,
    required String unit,
    required double quantity,
    required double minQuantity,
    String? expiryDate,
  }) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/inventory/save'),
        headers: headers,
        body: jsonEncode({
          if (id != null && id > 0 && id < 100000000) 'id': id,
          'name': name,
          'unit': unit,
          'quantity': quantity,
          'min_quantity': minQuantity,
          if (expiryDate != null) 'expiry_date': expiryDate,
        }),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      if (kDebugMode) print('saveInventoryItem API error: $e');
    }
    return null;
  }

  static Future<bool> deleteInventoryItem(int id) async {
    try {
      await initUrl();
      final headers = await getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/inventory/$id'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) print('deleteInventoryItem API error: $e');
      return false;
    }
  }
}

