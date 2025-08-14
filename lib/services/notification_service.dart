import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class ReceivedNotification {
  ReceivedNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final String? title;
  final String? body;
  final String? payload;
}

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();
  final StreamController<ReceivedNotification>
  didReceiveLocalNotificationStream =
  StreamController<ReceivedNotification>.broadcast();

  Future<void> localNotification() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    final InitializationSettings initializationSettings =
    InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        didReceiveLocalNotificationStream.add(ReceivedNotification(
          id: response.id ?? 0, // Use a default value if response.id is null
          title: 'Notification Clicked', // Use a default title
          body: response.payload, // Use the payload as the body
          payload: response.payload,
        ));
      },
    );
  }

  Future<void> show(RemoteMessage message) async {
    if (message.notification != null) {
      await flutterLocalNotificationsPlugin.show(
        0,
        message.notification!.title,
        message.notification!.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'high importanceNotifications',
            channelDescription: 'high importanceNotifications',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: false,
          ),
          iOS: DarwinNotificationDetails(), // Add this line for iOS
        ),
        payload: message.data['payload'], // Pass payload if available
      );
    }
  }
}