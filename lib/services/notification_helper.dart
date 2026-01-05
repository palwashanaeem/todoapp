// // Create this file at: lib/services/notification_helper.dart

// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/material.dart';

// class NotificationHelper {
//   static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

//   /// Initialize notification settings and listeners
//   static Future<void> initialize() async {
//     // Request permissions
//     NotificationSettings settings = await _messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//       provisional: false,
//     );

//     if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//       debugPrint('✅ User granted notification permission');
//     } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
//       debugPrint('⚠️ User granted provisional notification permission');
//     } else {
//       debugPrint('❌ User declined notification permission');
//     }

//     // Get FCM token
//     String? token = await _messaging.getToken();
//     debugPrint('🔑 FCM Token: $token');

//     // Listen for token refresh
//     _messaging.onTokenRefresh.listen((newToken) {
//       debugPrint('🔄 FCM Token refreshed: $newToken');
//       // TODO: Update token in Firestore if user is logged in
//     });
//   }

//   /// Setup foreground notification handler with custom UI
//   static void setupForegroundNotificationHandler(BuildContext context) {
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       debugPrint('📬 Received foreground message');
//       debugPrint('Title: ${message.notification?.title}');
//       debugPrint('Body: ${message.notification?.body}');

//       // Show a SnackBar or custom notification UI
//       if (message.notification != null) {
//         _showInAppNotification(context, message);
//       }
//     });
//   }

//   /// Display in-app notification using SnackBar
//   static void _showInAppNotification(
//       BuildContext context, RemoteMessage message) {
//     final notification = message.notification;
//     if (notification == null) return;

//     // Show SnackBar
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               notification.title ?? 'Notification',
//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 16,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(notification.body ?? ''),
//           ],
//         ),
//         backgroundColor: Colors.amber[700],
//         duration: const Duration(seconds: 4),
//         behavior: SnackBarBehavior.floating,
//         action: SnackBarAction(
//           label: 'OK',
//           textColor: Colors.white,
//           onPressed: () {},
//         ),
//       ),
//     );
//   }

//   /// Handle notification when app is opened from background/terminated state
//   static Future<void> setupNotificationTapHandler() async {
//     // Handle notification tap when app is in background
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       debugPrint('🔔 App opened from notification tap');
//       debugPrint('Data: ${message.data}');
//       // You can navigate to specific screen based on message.data
//     });

//     // Handle notification tap when app was terminated
//     RemoteMessage? initialMessage =
//         await FirebaseMessaging.instance.getInitialMessage();
//     if (initialMessage != null) {
//       debugPrint('🔔 App opened from terminated state via notification');
//       debugPrint('Data: ${initialMessage.data}');
//       // Handle the message and navigate accordingly
//     }
//   }

//   /// Get current FCM token
//   static Future<String?> getToken() async {
//     try {
//       return await _messaging.getToken();
//     } catch (e) {
//       debugPrint('❌ Error getting FCM token: $e');
//       return null;
//     }
//   }

//   /// Delete FCM token (useful for logout)
//   static Future<void> deleteToken() async {
//     try {
//       await _messaging.deleteToken();
//       debugPrint('✅ FCM token deleted');
//     } catch (e) {
//       debugPrint('❌ Error deleting FCM token: $e');
//     }
//   }
// }

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ==============================
  // 🔑 INITIALIZE & GET FCM TOKEN
  // ==============================
  static Future<void> initialize() async {
    debugPrint('🔔 Initializing notifications...');

    // 1️⃣ Request notification permissions
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('✅ Notification permission granted');

      // 2️⃣ Get FCM token
      String? token = await _messaging.getToken();
      
      if (token != null) {
        debugPrint('🔑 FCM Token obtained: ${token.substring(0, 50)}...');
        
        // 3️⃣ Save token to Firestore
        await _saveFCMTokenToFirestore(token);
      } else {
        debugPrint('⚠️ Failed to get FCM token');
      }

      // 4️⃣ Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) {
        debugPrint('🔄 FCM Token refreshed');
        _saveFCMTokenToFirestore(newToken);
      });

    } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('❌ Notification permission denied');
    } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
      debugPrint('⚠️ Notification permission provisional');
    }

    // 5️⃣ Initialize local notifications for Android/iOS
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    debugPrint('✅ Local notifications initialized');
  }

  // ==============================
  // 💾 SAVE FCM TOKEN TO FIRESTORE
  // ==============================
  static Future<void> _saveFCMTokenToFirestore(String token) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'fcmToken': token,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
          'deviceInfo': {
            'platform': 'flutter',
            'lastUpdated': DateTime.now().toIso8601String(),
          }
        }, SetOptions(merge: true));

        debugPrint('✅ FCM Token saved to Firestore for user: ${user.uid}');
      } else {
        debugPrint('⚠️ No user logged in, token not saved');
      }
    } catch (e) {
      debugPrint('❌ Error saving FCM token to Firestore: $e');
    }
  }

  // ==============================
  // 📱 FOREGROUND NOTIFICATION HANDLER
  // ==============================
  static void setupForegroundNotificationHandler(BuildContext context) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📩 Foreground message received');
      debugPrint('   Title: ${message.notification?.title}');
      debugPrint('   Body: ${message.notification?.body}');

      // Show local notification when app is in foreground
      if (message.notification != null) {
        _showLocalNotification(
          title: message.notification!.title ?? 'New Notification',
          body: message.notification!.body ?? '',
          payload: message.data.toString(),
        );
      }
    });
  }

  // ==============================
  // 🔔 SHOW LOCAL NOTIFICATION
  // ==============================
  static Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'todo_channel',
      'Todo Notifications',
      channelDescription: 'Notifications for todo changes',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );

    debugPrint('🔔 Local notification shown: $title');
  }

  // ==============================
  // 👆 NOTIFICATION TAP HANDLER
  // ==============================
  static Future<void> setupNotificationTapHandler() async {
    // Handle notification tap when app is terminated/background
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      debugPrint('📬 App opened from notification (terminated state)');
      _handleNotificationTap(initialMessage);
    }

    // Handle notification tap when app is in background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📬 App opened from notification (background state)');
      _handleNotificationTap(message);
    });
  }

  static void _handleNotificationTap(RemoteMessage message) {
    debugPrint('   Notification data: ${message.data}');
    // Add navigation logic here if needed
    // Example: Navigate to specific todo item
  }

  static void _onNotificationTapped(NotificationResponse response) {
    debugPrint('📬 Local notification tapped');
    debugPrint('   Payload: ${response.payload}');
    // Handle local notification tap
  }

  // ==============================
  // 🔄 REFRESH FCM TOKEN MANUALLY
  // ==============================
  static Future<void> refreshFCMToken() async {
    try {
      String? token = await _messaging.getToken();
      if (token != null) {
        await _saveFCMTokenToFirestore(token);
        debugPrint('✅ FCM Token manually refreshed');
      }
    } catch (e) {
      debugPrint('❌ Error refreshing FCM token: $e');
    }
  }

  // ==============================
  // 🗑️ DELETE FCM TOKEN (for logout)
  // ==============================
  static Future<void> deleteFCMToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      
      if (user != null) {
        // Remove token from Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'fcmToken': FieldValue.delete(),
        });

        // Delete token from FCM
        await _messaging.deleteToken();
        
        debugPrint('✅ FCM Token deleted');
      }
    } catch (e) {
      debugPrint('❌ Error deleting FCM token: $e');
    }
  }
}