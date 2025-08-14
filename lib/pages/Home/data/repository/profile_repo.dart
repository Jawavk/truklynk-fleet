

import 'dart:convert';

import '../../../../config/config.dart';
import '../../../../services/api_service.dart';
import '../models/blocked_service_providers_model.dart';
import '../models/profile_model.dart';
import '../models/remove_service_provider_model.dart';

class ProfileRepo {
  final ApiService apiService = ApiService(URL: AppConfig.URL,HOST: AppConfig.HOST,API_PREFIX: AppConfig.API_PREFIX,); // Accept ApiService as a dependency


  Future<BlockedServiceProvidersModel> getBlockedServiceProvider(
      Map<String, dynamic> data) async {
    return BlockedServiceProvidersModel.fromJson(await apiService.makeRequest(
        HttpMethod.get.value,  '8084', 'users/blocked_service_provider',
        body: data));
  }

  Future<RemoveServiceProvidersModel> removeBlockedServiceProvider(
      Map<String, dynamic> data) async {
    return RemoveServiceProvidersModel.fromJson(await apiService.makeRequest(
        HttpMethod.put.value,  '8084', 'users/remove_blocked_service_provider',
        body: data));
  }

  Future<VehicleData?> getVehicleData(String vehicleId) async {
    try {
      final response = await apiService.makeRequest(
        HttpMethod.get.value,
        '8084',
        'service/vehiclesno',
        body: {'vehicle_id': vehicleId},
      );

      print('Raw API Response: ${jsonEncode(response)}');

      if (response == null || response['json'] == null) {
        print('Response or json is null');
        return null;
      }

      if (response['json'] is! List || response['json'].isEmpty) {
        print('json is not a non-empty list');
        return null;
      }

      final jsonData = response['json'][0];
      if (jsonData['getvehiclesno'] == null || jsonData['getvehiclesno'] is! List || jsonData['getvehiclesno'].isEmpty) {
        print('getvehiclesno is null, not a list, or empty');
        return null;
      }

      final vehicleData = jsonData['getvehiclesno'][0] as Map<String, dynamic>;
      print('vehicleDataStructure: $vehicleData');

      final vehicle = VehicleData.fromJson(vehicleData);
      print('vehicleDatass: ${vehicle.toString()}');
      return vehicle;
    } catch (e) {
      print('Error fetching vehicle data: $e');
      return null;
    }
  }

  Future<void> logOut(Map<String, dynamic> data) async {
    await apiService.makeRequest(HttpMethod.post.value,  '8084', 'users/logout',body: data);
    return;
  }
}
