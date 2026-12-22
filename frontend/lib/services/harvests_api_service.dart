import 'package:lelequ/core/network/api_client.dart';

class HarvestsApiService {
  HarvestsApiService._();

  static final HarvestsApiService instance = HarvestsApiService._();

  Future<List<Map<String, dynamic>>> getHarvests({
    String? pondId,
    String? periodId,
    String? confirmationStatus,
    String? harvestType,
  }) async {
    final data = await ApiClient.instance.get(
      '/harvests',
      queryParameters: {
        'pondId': ?pondId,
        'periodId': ?periodId,
        'confirmationStatus': ?confirmationStatus,
        'harvestType': ?harvestType,
      },
    );
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<Map<String, dynamic>> getHarvestDetail(String id) async {
    final data = await ApiClient.instance.get('/harvests/$id');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> createHarvest(
    Map<String, dynamic> payload,
  ) async {
    final data = await ApiClient.instance.post('/harvests', body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> confirmHarvest(String id) async {
    final data = await ApiClient.instance.patch('/harvests/$id/confirm');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> rejectHarvest(String id) async {
    final data = await ApiClient.instance.patch('/harvests/$id/reject');
    return Map<String, dynamic>.from(data as Map);
  }
}
