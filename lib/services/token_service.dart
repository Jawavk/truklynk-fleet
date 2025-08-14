import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../pages/Auth/data/models/auth_model.dart';
import '../utils/helper_functions.dart';
import 'package:logger/logger.dart'; // For logging

class TokenService {
  // Constants for storage keys
  static const String _isIntroKey = "isIntro";
  static const String _isUser = "isUser";
  static const String _FCMToken = "FCMToken";
  static const String _profileBusinessName = 'profileBusinessName';
  static const String _profileFullName = 'profileFullName';
  static const String _profilePhoneNumber = 'profilePhoneNumber';
  static const String _serviceProviderSno = 'serviceProviderSno';
  static const String _driverNameKey = 'driverNameKey';
  static const String _driverContactKey = 'driverContactKey';
  static const String _serviceProvidersSnoKey = 'serviceProvidersSnoKey';
  static const String _activeFlagKey = 'activeFlagKey';
  static const String _driverLicenseKey = 'driverLicense';
  static const String _driverProfileImageKey = 'driverProfileImage';
  static const String _vehicleCompanyKey = 'vehicleCompanyKey';
  static const String _vehicleModelKey = 'vehicleModelKey';
  static const String _vehicleToneCapacityKey = 'vehicleToneCapacityKey';
  static const String _vehicleNumberPlateKey = 'vehicleNumberPlateKey';
  static const String _vehicleServiceProviderSnoKey = 'vehicleServiceProviderSnoKey';
  static const String _vehicleSubCategorySnoKey = 'vehicleSubCategorySnoKey';
  static const String _vehicleStatusKey = 'vehicleStatusKey';
  static const String _vehicleUpdatedOnKey = 'vehicleUpdatedOnKey';
  static const String _vehicleStateKey = 'vehicleStateKey';
  static const String _vehicleRtoKey = 'vehicleRtoKey';
  static const String _vehicleDocumentKey = 'vehicleDocuments';
  static const String _vehicleSnoKey = 'vehicleSnoKey';

  final storage = const FlutterSecureStorage();
  final logger = Logger(); // Logger for debugging

  // Save intro status
  Future<void> saveIntro(String value) async {
    try {
      await storage.write(key: _isIntroKey, value: value);
    } catch (e) {
      logger.e('Error saving intro status: $e');
    }
  }

  // Get intro status
  Future<String?> getIntro() async {
    try {
      return await storage.read(key: _isIntroKey);
    } catch (e) {
      logger.e('Error retrieving intro status: $e');
      return null;
    }
  }

  // Clear intro status
  Future<void> clearIntro() async {
    try {
      await storage.delete(key: _isIntroKey);
    } catch (e) {
      logger.e('Error clearing intro status: $e');
    }
  }

  // Save user data
  Future<void> saveUser(String jsonString) async {
    try {
      await storage.write(key: _isUser, value: jsonString);
      logger.i('User data saved successfully');
    } catch (e) {
      logger.e('Error saving user data: $e');
    }
  }

  // Get user data
  Future<Createuser?> getUser() async {
    try {
      String? response = await storage.read(key: _isUser);
      if (response == null || response.isEmpty) {
        logger.w('No user found in local storage for key $_isUser');
        return null;
      }
      Map<String, dynamic> decodedJson = jsonDecode(response);

      // Fetch the vehicle_sno from secure storage
      int? vehicleSno = await getVehicleSno();

      // Add vehicle_sno to the user object
      decodedJson['vehicleSno'] = vehicleSno;

      return Createuser.fromJson(decodedJson);
    } catch (e) {
      logger.e('Error retrieving user data: $e');
      return null;
    }
  }

  // Save vehicle SNO
  Future<void> saveVehicleSno(int vehicleSno) async {
    try {
      await storage.write(key: _vehicleSnoKey, value: vehicleSno.toString());
      logger.i('Vehicle SNO saved successfully');
    } catch (e) {
      logger.e('Error saving vehicle SNO: $e');
    }
  }

  // Get vehicle SNO
  Future<int?> getVehicleSno() async {
    try {
      String? vehicleSnoString = await storage.read(key: _vehicleSnoKey);
      if (vehicleSnoString != null) {
        return int.tryParse(vehicleSnoString);
      }
      return null;
    } catch (e) {
      logger.e('Error retrieving vehicle SNO: $e');
      return null;
    }
  }

  // Clear vehicle SNO
  Future<void> clearVehicleSno() async {
    try {
      await storage.delete(key: _vehicleSnoKey);
      logger.i('Vehicle SNO cleared successfully');
    } catch (e) {
      logger.e('Error clearing vehicle SNO: $e');
    }
  }

  // Clear user data
  Future<void> clearUser() async {
    try {
      await storage.delete(key: _isUser);
      logger.i('User data cleared successfully');
    } catch (e) {
      logger.e('Error clearing user data: $e');
    }
  }

  // Clear all data
  Future<void> clearAll() async {
    try {
      await storage.deleteAll();
      logger.i('All data cleared successfully');
    } catch (e) {
      logger.e('Error clearing all data: $e');
    }
  }

  // Clear profile, driver, and vehicle data
  Future<void> clearAllData() async {
    try {
      await storage.delete(key: _profileBusinessName);
      await storage.delete(key: _profileFullName);
      await storage.delete(key: _profilePhoneNumber);
      await storage.delete(key: _serviceProviderSno);
      await storage.delete(key: _driverNameKey);
      await storage.delete(key: _driverContactKey);
      await storage.delete(key: _serviceProvidersSnoKey);
      await storage.delete(key: _activeFlagKey);
      await storage.delete(key: _driverLicenseKey);
      await storage.delete(key: _driverProfileImageKey);
      await storage.delete(key: _vehicleCompanyKey);
      await storage.delete(key: _vehicleModelKey);
      await storage.delete(key: _vehicleToneCapacityKey);
      await storage.delete(key: _vehicleNumberPlateKey);
      await storage.delete(key: _vehicleServiceProviderSnoKey);
      await storage.delete(key: _vehicleSubCategorySnoKey);
      await storage.delete(key: _vehicleStatusKey);
      await storage.delete(key: _vehicleUpdatedOnKey);
      await storage.delete(key: _vehicleStateKey);
      await storage.delete(key: _vehicleRtoKey);
      await storage.delete(key: _vehicleDocumentKey);

      logger.i('All profile, driver, and vehicle data cleared successfully');
    } catch (e) {
      logger.e('Error clearing all data: $e');
    }
  }

  // Save FCM token
  Future<void> saveFCMToken(String value) async {
    try {
      await storage.write(key: _FCMToken, value: value);
      logger.i('FCM token saved successfully');
    } catch (e) {
      logger.e('Error saving FCM token: $e');
    }
  }

  // Get FCM token
  Future<String?> getFCMToken() async {
    try {
      return await storage.read(key: _FCMToken);
    } catch (e) {
      logger.e('Error retrieving FCM token: $e');
      return null;
    }
  }

  // Clear FCM token
  Future<void> clearFCMToken() async {
    try {
      await storage.delete(key: _FCMToken);
      logger.i('FCM token cleared successfully');
    } catch (e) {
      logger.e('Error clearing FCM token: $e');
    }
  }
}