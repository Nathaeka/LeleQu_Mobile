import 'dart:typed_data';

import 'package:lelequ/core/network/api_client.dart';

class BusinessApiService {
  BusinessApiService._();

  static final BusinessApiService instance = BusinessApiService._();

  // Orders
  Future<List<Map<String, dynamic>>> getOrders({
    String? status,
    String? paymentStatus,
    String? productType,
  }) async {
    final data = await ApiClient.instance.get(
      '/orders',
      queryParameters: {
        'status': ?status,
        'paymentStatus': ?paymentStatus,
        'productType': ?productType,
      },
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload) async {
    final data = await ApiClient.instance.post('/orders', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateOrder(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final data = await ApiClient.instance.patch('/orders/$id', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteOrder(String id) async {
    await ApiClient.instance.delete('/orders/$id');
  }

  // Stock
  Future<Map<String, dynamic>> getStockSummary() async {
    final data = await ApiClient.instance.get('/stock/summary');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> getStockMutations({String? type}) async {
    final data = await ApiClient.instance.get(
      '/stock/mutations',
      queryParameters: {
        'type': ?type,
      },
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> createStockMutation(
    Map<String, dynamic> payload,
  ) async {
    final data = await ApiClient.instance.post(
      '/stock/mutations',
      body: payload,
    );
    return Map<String, dynamic>.from(data as Map);
  }

  // Reports
  Future<Map<String, dynamic>> getDashboardReport() async {
    final data = await ApiClient.instance.get('/reports/dashboard');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> getIncomeReport({String period = 'month'}) async {
    final data = await ApiClient.instance.get(
      '/reports/income',
      queryParameters: {'period': period},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Uint8List> exportMonthlyRecapExcel({
    required int year,
    required int month,
  }) {
    return ApiClient.instance.getBytes(
      '/reports/monthly-recap/export',
      queryParameters: {
        'year': year.toString(),
        'month': month.toString(),
      },
    );
  }

  Future<Map<String, dynamic>> getHistoryReport({
    String category = 'all',
  }) async {
    final data = await ApiClient.instance.get(
      '/reports/history',
      queryParameters: {'category': category},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  // Notifications
  Future<Map<String, dynamic>> getNotifications({bool? isRead}) async {
    final data = await ApiClient.instance.get(
      '/notifications',
      queryParameters: {
        if (isRead != null) 'isRead': isRead.toString(),
      },
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> markNotificationRead(String id) async {
    await ApiClient.instance.patch('/notifications/$id/read');
  }

  Future<void> markAllNotificationsRead() async {
    await ApiClient.instance.patch('/notifications/read-all');
  }

  // Users
  Future<List<Map<String, dynamic>>> getUsers() async {
    final data = await ApiClient.instance.get('/users');
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> payload) async {
    final data = await ApiClient.instance.post('/users', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateUser(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final data = await ApiClient.instance.patch('/users/$id', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteUser(String id) async {
    await ApiClient.instance.delete('/users/$id');
  }
}
