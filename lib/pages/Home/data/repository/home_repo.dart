import 'dart:convert';


import '../../../../config/config.dart';
import '../../../../services/api_service.dart';
import '../models/home_model.dart';
import '../models/journey_details.dart';

class HomeRepo {
  final ApiService apiService = ApiService(URL: AppConfig.URL, HOST: AppConfig.HOST, API_PREFIX: AppConfig.API_PREFIX);

  Future<GetAssignBookingModel> getAssignBooking(
      Map<String, dynamic> data,
      ) async {
    return GetAssignBookingModel.fromJson(
      await apiService.makeRequest(
        HttpMethod.get.value,
        '8084',
        'service/booking',
        body: data,
      ),
    );
  }

  Future<int?> getVehicleSno(String vehicleId) async {
    try {
      final response = await apiService.makeRequest(
        HttpMethod.get.value,
        '8084',
        'service/vehiclesno',
        body: {'vehicle_id': vehicleId},
      );

      print('getVehicleSno API Response: ${jsonEncode(response)}');

      if (response == null) {
        print('Error: Response is null');
        return null;
      }

      if (response['json'] == null) {
        print('Error: json field is null');
        return null;
      }

      if (response['json'] is! List || response['json'].isEmpty) {
        print('Error: json is not a non-empty list');
        return null;
      }

      final jsonData = response['json'][0];
      if (jsonData['getvehiclesno'] == null) {
        print('Error: getvehiclesno field is null');
        return null;
      }

      if (jsonData['getvehiclesno'] is! List || jsonData['getvehiclesno'].isEmpty) {
        print('Error: getvehiclesno is not a non-empty list');
        return null;
      }

      final vehicleData = jsonData['getvehiclesno'][0] as Map<String, dynamic>;
      print('vehicleData: $vehicleData');

      final vehicleSno = vehicleData['vehicle_sno'];
      if (vehicleSno == null) {
        print('Error: vehicle_sno is null');
        return null;
      }

      if (vehicleSno is int) {
        return vehicleSno;
      } else if (vehicleSno is String) {
        final parsedSno = int.tryParse(vehicleSno);
        if (parsedSno == null) {
          print('Error: vehicle_sno is a string but cannot be parsed to int: $vehicleSno');
          return null;
        }
        return parsedSno;
      } else {
        print('Error: vehicle_sno is of unexpected type: ${vehicleSno.runtimeType}');
        return null;
      }
    } catch (e) {
      print('getVehicleSno Error: $e');
      return null;
    }
  }

  Future<bool> updateVehicleLocation(Map<String, dynamic> locationData) async {
    try {
      final response = await apiService.makeRequest(
        HttpMethod.post.value,
        '8084',
        'serviceproviders/vehiclelocation',
        body: locationData,
      );

      print('Location update response: $response');

      if (response != null && response['isSuccess'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating vehicle location: $e');
      return false;
    }
  }

  Future<bool> updateBookingStatus(Map<String, dynamic> data) async {
    try {
      final response = await apiService.makeRequest(
        HttpMethod.put.value,
        '8084',
        'service/booking',
        body: data,
      );
      print('Update booking status response: $response');
      if (response != null && response['isSuccess'] == true) {
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating booking status: $e');
      return false;
    }
  }

  // New method to get vehicle location history
  Future<List<Map<String, dynamic>>> getVehicleLocationHistory(
      int vehicleSno,
      DateTime startDate,
      DateTime endDate
      ) async {
    try {
      final response = await apiService.makeRequest(
        HttpMethod.get.value,
        '8084',
        'serviceproviders/vehiclelocationhistory',
        body: {
          'vehicle_sno': vehicleSno,
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
        },
      );

      if (response != null && response['data'] != null) {
        final List<dynamic> locationData = response['data'];
        return locationData.map((item) => item as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching vehicle location history: $e');
      return [];
    }
  }

  // New method to get last known vehicle location
  Future<Map<String, dynamic>?> getLastVehicleLocation(int vehicleSno) async {
    try {
      final response = await apiService.makeRequest(
        HttpMethod.get.value,
        '8084',
        'serviceproviders/lastvehiclelocation',
        body: {
          'vehicle_sno': vehicleSno,
        },
      );

      if (response != null && response['data'] != null && response['data'].isNotEmpty) {
        return response['data'][0] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error fetching last vehicle location: $e');
      return null;
    }
  }

  Future<List<VehicleBooking>> fetchVehicleBookings(Map<String, dynamic> data) async {
    try {
      final response = await apiService.makeRequest(
        HttpMethod.get.value,
        '8084',
        'service/vehiclebooking',
        body: data,
      );
      print('fetchVehicleBookings API response: $response');
      if (response != null && response['data'] != null) {
        final List<dynamic> dataList = response['data'];
        if (dataList.isNotEmpty) {
          final Map<String, dynamic> getBookingsByVehicle = dataList[0]['getbookingsbyvehicle'];
          print('getBookingsByVehicle: $getBookingsByVehicle');
          if (getBookingsByVehicle['status'] == 'success') {
            final List<dynamic> bookingsJson = getBookingsByVehicle['bookings'];
            print('bookingsJson: $bookingsJson');
            return bookingsJson.map((json) => VehicleBooking.fromJson(json)).toList();
          }
        }
      }
      print('Error: Invalid response structure');
      return [];
    } catch (e) {
      print('Error fetching vehicle bookings: $e');
      return [];
    }
  }

  Future<JourneyDetailsModel> getTrackOrder(Map<String, dynamic> data) async {
    // Make the API request
    final response = await apiService.makeRequest(
      HttpMethod.get.value,
      '8084',
      'users/get_track_order',
      body: data,
    );

    // Print or log the raw response
    print('API Response: $response');

    // Handle potential errors in the response
    if (response == null) {
      return JourneyDetailsModel(isSuccess: false);
    }

    try {
      // Validate that drop_location and pickup_location exist and have complete data
      if (response['json'] != null && response['json'] is List && response['json'].isNotEmpty) {
        var firstJourney = response['json'][0];
        if (firstJourney['pickup_location'] == null || firstJourney['drop_location'] == null) {
          print('Missing location data in response');
          // You could try to fix the data here or return an error model
        }
      }

      // Parse the response into JourneyDetailsModel
      return JourneyDetailsModel.fromJson(response);
    } catch (e) {
      print('Error parsing journey details: $e');
      return JourneyDetailsModel(isSuccess: false);
    }
  }
}

