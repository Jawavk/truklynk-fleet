import 'dart:async';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../config/config.dart';

class BackgroundLocationService {
  static const String _isolateName = 'locationIsolate';
  static SendPort? _uiSendPort;
  static final ApiService _apiService = ApiService(
    URL: AppConfig.URL,
    HOST: AppConfig.HOST,
    API_PREFIX: AppConfig.API_PREFIX,
  );

  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    // Initialize notifications plugin
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Configure the background service
    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: 'vehicle_tracking_channel',
        initialNotificationTitle: 'Vehicle Tracking',
        initialNotificationContent: 'Tracking your vehicle location',
        foregroundServiceNotificationId: 888,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }

  // For iOS background execution
  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  // The main background service function
  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    // Set up communication with the main app
    final ReceivePort receivePort = ReceivePort();
    IsolateNameServer.registerPortWithName(
      receivePort.sendPort,
      _isolateName,
    );

    // Listen for messages from the main app
    receivePort.listen((message) {
      if (message is SendPort) {
        _uiSendPort = message;
      } else if (message is Map) {
        // Handle configuration updates from main app
        if (message.containsKey('vehicleSno')) {
          _storeVehicleSno(message['vehicleSno']);
        }
      }
    });

    if (service is AndroidServiceInstance) {
      service.on('setAsForeground').listen((event) {
        service.setAsForegroundService();
      });

      service.on('setAsBackground').listen((event) {
        service.setAsBackgroundService();
      });
    }

    service.on('stopService').listen((event) {
      service.stopSelf();
    });

    // Setup periodic location updates
    Timer.periodic(const Duration(seconds: 30), (timer) async {
      await _updateLocation(service);
    });

    // Perform initial location update
    await _updateLocation(service);
  }

  static Future<void> _updateLocation(ServiceInstance service) async {
    try {
      final vehicleSno = await _getVehicleSno();

      if (vehicleSno == null) {
        debugPrint('No vehicle_sno stored');
        return;
      }

      // Check location permission
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('Location permissions are denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permissions are permanently denied');
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );

      // Send location to server
      final result = await _sendLocationToServer(
        vehicleSno: vehicleSno,
        lat: position.latitude,
        lng: position.longitude,
        heading: position.heading.toString(),
      );

      // Update service notification
      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: 'Vehicle Tracking Active',
          content: 'Location: ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
        );
      }

      // Send data to the UI if it's active
      _uiSendPort?.send({
        'lat': position.latitude,
        'lng': position.longitude,
        'heading': position.heading,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'success': result,
      });

      debugPrint('Location updated: ${position.latitude}, ${position.longitude}');
    } catch (e) {
      debugPrint('Error updating location: $e');
      _uiSendPort?.send({
        'error': e.toString(),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  static Future<bool> _sendLocationToServer({
    required int vehicleSno,
    required double lat,
    required double lng,
    required String heading,
  }) async {
    try {
      final locationData = {
        'vehicle_sno': vehicleSno,
        'lat': lat,
        'lng': lng,
        'heading': heading,
        'updated_on': DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
        'status': 81,
      };

      final response = await _apiService.makeRequest(
        HttpMethod.post.value,
        '8084',
        'serviceproviders/vehiclelocation',
        body: locationData,
      );

      return response != null && response['isSuccess'] == true;
    } catch (e) {
      debugPrint('Error sending location to server: $e');
      return false;
    }
  }

  static Future<void> _storeVehicleSno(int vehicleSno) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('vehicle_sno', vehicleSno);
  }

  static Future<int?> _getVehicleSno() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('vehicle_sno');
  }

  // Called from main app to set up vehicle information
  static Future<void> startTracking(int vehicleSno) async {
    final service = FlutterBackgroundService();

    // Start the service if it's not running
    await service.startService();

    // Store the vehicle sno
    await _storeVehicleSno(vehicleSno);

    // Send vehicle_sno to the background service
    _sendToBackground({'vehicleSno': vehicleSno});
  }

  // Called from main app to stop tracking
  static Future<void> stopTracking() async {
    final service = FlutterBackgroundService();
    service.invoke('stopService');
    IsolateNameServer.removePortNameMapping(_isolateName);
  }

  // Helper method to send messages to the background service
  static void _sendToBackground(Map<String, dynamic> data) {
    final SendPort? sendPort = IsolateNameServer.lookupPortByName(_isolateName);
    if (sendPort != null) {
      sendPort.send(data);
    }
  }

  // Connect UI with background service
  static void connectToBackground(Function(Map<String, dynamic>) onLocationUpdate) {
    // Set up a port to receive messages from the background
    final ReceivePort receivePort = ReceivePort();

    // Register the UI's SendPort with the background service
    if (IsolateNameServer.lookupPortByName(_isolateName) != null) {
      final sendPort = IsolateNameServer.lookupPortByName(_isolateName);
      sendPort?.send(receivePort.sendPort);

      // Listen for location updates from the background
      receivePort.listen((message) {
        if (message is Map<String, dynamic>) {
          onLocationUpdate(message);
        }
      });
    }
  }
}