
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_app_check/firebase_app_check.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:provider/provider.dart';
// import 'controllers/auth_controller.dart';
// import 'controllers/todo_controller.dart';
// import 'services/notification_helper.dart';
// import 'views/Homepage.dart';
// import 'views/login.dart';
// import 'views/complete_profile.dart';

// // Background message handler (must be top-level function)
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   debugPrint('📩 Background message: ${message.notification?.title}');
// }

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
  
//   try {
//     // Initialize Firebase
//     await Firebase.initializeApp();
//     debugPrint('✅ Firebase initialized');

//     // Initialize App Check (with debug provider for development)
//     await FirebaseAppCheck.instance.activate(
//       androidProvider: AndroidProvider.debug, // Use .playIntegrity for production
//       appleProvider: AppleProvider.appAttest,
//     );
//     debugPrint('✅ App Check activated');

//     // Setup Firebase Messaging background handler
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

//     // Initialize notification helper
//     await NotificationHelper.initialize();
    
//     // Setup notification tap handlers
//     await NotificationHelper.setupNotificationTapHandler();

//   } catch (e) {
//     debugPrint('❌ Firebase initialization error: $e');
//   }

//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AuthController()),
//         ChangeNotifierProvider(create: (_) => TodoController()),
//       ],
//       child: MaterialApp(
//         title: 'MY TODO APP!',
//         debugShowCheckedModeBanner: false,
//         theme: ThemeData(
//           colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
//           useMaterial3: true,
//         ),
//         home: const AuthWrapper(),
//       ),
//     );
//   }
// }

// class AuthWrapper extends StatefulWidget {
//   const AuthWrapper({super.key});

//   @override
//   State<AuthWrapper> createState() => _AuthWrapperState();
// }

// class _AuthWrapperState extends State<AuthWrapper> {
//   late Stream<User?> _authStream;

//   @override
//   void initState() {
//     super.initState();
//     _authStream = Provider.of<AuthController>(context, listen: false).authStateChanges();
    
//     // Setup foreground notification handler after first frame
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       NotificationHelper.setupForegroundNotificationHandler(context);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authController = Provider.of<AuthController>(context);

//     return StreamBuilder<User?>(
//       stream: _authStream,
//       builder: (context, snapshot) {
//         // 1. Waiting for auth state
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Scaffold(
//             backgroundColor: Colors.amber,
//             body: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.task_alt, size: 80, color: Colors.white),
//                   SizedBox(height: 20),
//                   CircularProgressIndicator(color: Colors.white),
//                   SizedBox(height: 16),
//                   Text(
//                     'Loading...',
//                     style: TextStyle(color: Colors.white, fontSize: 16),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }

//         final user = snapshot.data;

//         // 2. Not logged in
//         if (user == null) {
//           return const LoginPage();
//         }

//         // 3. Logged in - check user data
//         final userData = authController.userData;

//         // If no data or data is for different user, load it
//         if (userData == null || userData.uid != user.uid) {
//           if (!authController.isLoading) {
//             Future.microtask(() => authController.loadUserData());
//           }
//           return const Scaffold(
//             backgroundColor: Colors.amber,
//             body: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.account_circle, size: 80, color: Colors.white),
//                   SizedBox(height: 20),
//                   CircularProgressIndicator(color: Colors.white),
//                   SizedBox(height: 16),
//                   Text(
//                     'Loading profile...',
//                     style: TextStyle(color: Colors.white, fontSize: 16),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         }

//         // 4. Profile not complete - show profile completion
//         if (!userData.isProfileComplete) {
//           return const CompleteProfilePage();
//         }

//         // 5. Everything ready - show home page
//         return const MyHomePage();
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/todo_controller.dart';
import 'services/notification_helper.dart';
import 'views/Homepage.dart';
import 'views/login.dart';
import 'views/complete_profile.dart';

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('📩 Background message: ${message.notification?.title}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    debugPrint('✅ Firebase initialized');

    // Initialize App Check (with debug provider for development)
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug, // Use .playIntegrity for production
      appleProvider: AppleProvider.appAttest,
    );
    debugPrint('✅ App Check activated');

    // Setup Firebase Messaging background handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Initialize notification helper
    await NotificationHelper.initialize();
    
    // Setup notification tap handlers
    await NotificationHelper.setupNotificationTapHandler();

  } catch (e) {
    debugPrint('❌ Firebase initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => TodoController()),
      ],
      child: MaterialApp(
        title: 'MY TODO APP!',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late Stream<User?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = Provider.of<AuthController>(context, listen: false).authStateChanges();
    
    // Setup foreground notification handler after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationHelper.setupForegroundNotificationHandler(context);
    });

    // 🔑 Listen for auth changes and refresh FCM token when user logs in
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user != null) {
        debugPrint('👤 User logged in: ${user.uid}');
        // Refresh and save FCM token to Firestore
        NotificationHelper.refreshFCMToken();
      } else {
        debugPrint('👤 User logged out');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);

    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        // 1. Waiting for auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.amber,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 80, color: Colors.white),
                  SizedBox(height: 20),
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Loading...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        final user = snapshot.data;

        // 2. Not logged in
        if (user == null) {
          return const LoginPage();
        }

        // 3. Logged in - check user data
        final userData = authController.userData;

        // If no data or data is for different user, load it
        if (userData == null || userData.uid != user.uid) {
          if (!authController.isLoading) {
            Future.microtask(() => authController.loadUserData());
          }
          return const Scaffold(
            backgroundColor: Colors.amber,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_circle, size: 80, color: Colors.white),
                  SizedBox(height: 20),
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Loading profile...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        // 4. Profile not complete - show profile completion
        if (!userData.isProfileComplete) {
          return const CompleteProfilePage();
        }

        // 5. Everything ready - show home page
        return const MyHomePage();
      },
    );
  }
}