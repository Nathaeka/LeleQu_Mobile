import 'package:lelequ/core/network/api_client.dart';

class PondsApiService {
  PondsApiService._();

  static final PondsApiService instance = PondsApiService._();

  Future<List<Map<String, dynamic>>> getPonds({
    String? operationalStatus,
    String? healthStatus,
  }) async {
    final data = await ApiClient.instance.get(
      '/ponds',
      queryParameters: {
        'operationalStatus': ?operationalStatus,
        'healthStatus': ?healthStatus,
      },
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> getPondDetail(String id) async {
    final data = await ApiClient.instance.get('/ponds/$id');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> createPond(Map<String, dynamic> payload) async {
    final data = await ApiClient.instance.post('/ponds', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updatePond(
    String id,
    Map<String, dynamic> payload,
  ) async {
    final data = await ApiClient.instance.patch('/ponds/$id', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deletePond(String id) async {
    await ApiClient.instance.delete('/ponds/$id');
  }

  Future<List<Map<String, dynamic>>> getPeriods({
    String? pondId,
    String? status,
  }) async {
    final data = await ApiClient.instance.get(
      '/periods',
      queryParameters: {
        'pondId': ?pondId,
        'status': ?status,
      },
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> getPeriodDetail(String id) async {
    final data = await ApiClient.instance.get('/periods/$id');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> createPeriod(
    Map<String, dynamic> payload,
  ) async {
    final data = await ApiClient.instance.post('/periods', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updatePeriodStatus(
    String id, {
    required String status,
    String? endDate,
  }) async {
    final data = await ApiClient.instance.patch(
      '/periods/$id/status',
      body: {
        'status': status,
        'endDate': ?endDate,
      },
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> getPeriodRequests({
    String? pondId,
    String? status,
  }) async {
    final data = await ApiClient.instance.get(
      '/periods/requests',
      queryParameters: {
        'pondId': ?pondId,
        'status': ?status,
      },
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> createPeriodRequest(
    Map<String, dynamic> payload,
  ) async {
    final data = await ApiClient.instance.post(
      '/periods/requests',
      body: payload,
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> approvePeriodRequest(String id) async {
    final data = await ApiClient.instance.patch('/periods/requests/$id/approve');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> rejectPeriodRequest(String id) async {
    final data = await ApiClient.instance.patch('/periods/requests/$id/reject');
    return Map<String, dynamic>.from(data as Map);
  }
}
