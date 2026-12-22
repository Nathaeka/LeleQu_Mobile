import 'package:lelequ/core/network/api_client.dart';

class MonitoringApiService {
  MonitoringApiService._();

  static final MonitoringApiService instance = MonitoringApiService._();

  Future<List<Map<String, dynamic>>> getLogs({
    String? pondId,
    String? periodId,
    String? resultStatus,
  }) async {
    final data = await ApiClient.instance.get(
      '/monitoring',
      queryParameters: {
        'pondId': ?pondId,
        'periodId': ?periodId,
        'resultStatus': ?resultStatus,
      },
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> getLogDetail(String id) async {
    final data = await ApiClient.instance.get('/monitoring/$id');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> createLog(Map<String, dynamic> payload) async {
    final data = await ApiClient.instance.post('/monitoring', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteLog(String id) async {
    await ApiClient.instance.delete('/monitoring/$id');
  }
}
