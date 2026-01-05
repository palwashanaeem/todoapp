

// // services/auth_service.dart
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';
// import '../models/user_model.dart';

// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseMessaging _messaging = FirebaseMessaging.instance;

//   Stream<User?> authStateChanges() {
//     return _auth.authStateChanges();
//   }

//   // ================= EMAIL LOGIN =================
//   Future<bool> login(String email, String password) async {
//     try {
//       final userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       if (userCredential.user != null) {
//         debugPrint('✅ Login successful for: ${userCredential.user!.email}');
        
//         // Save FCM token after successful login
//         await saveFcmToken();
        
//         // Ensure user document exists
//         await _ensureUserDocumentExists(userCredential.user!);
//       }

//       return true;
//     } on FirebaseAuthException catch (e) {
//       debugPrint('❌ Login error: ${e.code} - ${e.message}');
//       return false;
//     } catch (e) {
//       debugPrint('❌ Unexpected login error: $e');
//       return false;
//     }
//   }

//   // ================= EMAIL SIGNUP =================
//   Future<bool> signup(String email, String password) async {
//     try {
//       final userCredential = await _auth.createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       final user = userCredential.user;
//       if (user != null) {
//         debugPrint('✅ Signup successful for: ${user.email}');
        
//         // Create user document
//         await _firestore.collection('users').doc(user.uid).set({
//           'uid': user.uid,
//           'email': user.email,
//           'createdAt': FieldValue.serverTimestamp(),
//           'isProfileComplete': false,
//         });

//         // Save FCM token after signup
//         await saveFcmToken();
//       }
//       return true;
//     } on FirebaseAuthException catch (e) {
//       debugPrint('❌ Signup error: ${e.code} - ${e.message}');
//       return false;
//     } catch (e) {
//       debugPrint('❌ Unexpected signup error: $e');
//       return false;
//     }
//   }

//   // ================= ENSURE USER DOCUMENT =================
//   Future<void> _ensureUserDocumentExists(User user) async {
//     try {
//       final docRef = _firestore.collection('users').doc(user.uid);
//       final doc = await docRef.get();

//       if (!doc.exists) {
//         await docRef.set({
//           'uid': user.uid,
//           'email': user.email,
//           'phoneNumber': user.phoneNumber,
//           'createdAt': FieldValue.serverTimestamp(),
//           'isProfileComplete': false,
//         });
//         debugPrint('✅ User document created for: ${user.uid}');
//       }
//     } catch (e) {
//       debugPrint('❌ Error ensuring user document: $e');
//     }
//   }

//   // ================= PHONE VERIFICATION =================
//   Future<void> verifyPhoneNumber(
//     String phoneNumber,
//     Function(String) onCodeSent,
//     Function(String) onError,
//     Function() onAutoVerified,
//   ) async {
//     try {
//       await _auth.verifyPhoneNumber(
//         phoneNumber: phoneNumber,
//         timeout: const Duration(seconds: 120),
//         verificationCompleted: (PhoneAuthCredential credential) async {
//           try {
//             debugPrint('🔄 Auto-verification started...');
//             await _signInWithPhoneCredential(credential);
//             onAutoVerified();
//           } catch (e) {
//             debugPrint('❌ Auto verification error: $e');
//             // Don't show error to user for auto-verification failures
//             // They can still enter OTP manually
//           }
//         },
//         verificationFailed: (FirebaseAuthException e) {
//           debugPrint('❌ Verification failed: ${e.code} - ${e.message}');
//           onError(e.message ?? 'Verification failed');
//         },
//         codeSent: (String verificationId, int? resendToken) {
//           debugPrint('✅ OTP sent successfully: $verificationId');
//           onCodeSent(verificationId);
//         },
//         codeAutoRetrievalTimeout: (String verificationId) {
//           debugPrint('⏱️ Auto retrieval timeout: $verificationId');
//         },
//       );
//     } catch (e) {
//       debugPrint('❌ Phone verification error: $e');
//       onError(e.toString());
//     }
//   }

//   // ================= OTP VERIFICATION =================
//   Future<bool> verifyOTP(String verificationId, String otp) async {
//     try {
//       debugPrint('🔐 Verifying OTP...');
      
//       final credential = PhoneAuthProvider.credential(
//         verificationId: verificationId,
//         smsCode: otp,
//       );

//       await _signInWithPhoneCredential(credential);
//       return true;
//     } on FirebaseAuthException catch (e) {
//       debugPrint('❌ OTP verification error: ${e.code} - ${e.message}');
//       return false;
//     } catch (e) {
//       debugPrint('❌ Unexpected OTP error: $e');
//       return false;
//     }
//   }

//   // ================= PRIVATE SIGN-IN =================
//   Future<void> _signInWithPhoneCredential(PhoneAuthCredential credential) async {
//     final userCredential = await _auth.signInWithCredential(credential);
//     final user = userCredential.user;

//     if (user == null) {
//       throw Exception('User is null after sign in');
//     }

//     debugPrint('✅ Phone sign-in successful: ${user.uid}');

//     // Check if user document exists
//     final userDoc = await _firestore.collection('users').doc(user.uid).get();

//     // Create or update user document
//     final existingData = userDoc.exists ? userDoc.data() : null;
    
//     await _firestore.collection('users').doc(user.uid).set({
//       'uid': user.uid,
//       'phoneNumber': user.phoneNumber,
//       'createdAt': existingData?['createdAt'] ?? FieldValue.serverTimestamp(),
//       'isProfileComplete': existingData?['isProfileComplete'] ?? false,
//     }, SetOptions(merge: true));

//     debugPrint('✅ User document updated in Firestore');

//     // Save FCM token
//     await saveFcmToken();
//   }

//   // ================= SAVE FCM TOKEN =================
//   Future<void> saveFcmToken() async {
//     try {
//       final user = _auth.currentUser;
//       if (user == null) {
//         debugPrint('⚠️ No user logged in, cannot save FCM token');
//         return;
//       }

//       final token = await _messaging.getToken();
//       if (token == null) {
//         debugPrint('⚠️ FCM token is null');
//         return;
//       }

//       await _firestore.collection('users').doc(user.uid).set({
//         'fcmToken': token,
//         'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
//       }, SetOptions(merge: true));

//       debugPrint('✅ FCM token saved for user: ${user.uid}');
//       debugPrint('🔑 Token: $token');
//     } catch (e) {
//       debugPrint('❌ Save FCM token error: $e');
//     }
//   }

//   // ================= PROFILE =================
//   Future<bool> completeProfile(String name, String? email) async {
//     try {
//       final user = _auth.currentUser;
//       if (user == null) {
//         debugPrint('❌ No user logged in');
//         return false;
//       }

//       final updates = <String, dynamic>{
//         'name': name,
//         'isProfileComplete': true,
//         'profileUpdatedAt': FieldValue.serverTimestamp(),
//       };

//       if (email != null && email.isNotEmpty) {
//         updates['email'] = email;
//       }

//       await _firestore.collection('users').doc(user.uid).set(
//         updates,
//         SetOptions(merge: true),
//       );

//       debugPrint('✅ Profile completed for user: ${user.uid}');
//       return true;
//     } catch (e) {
//       debugPrint('❌ Complete profile error: $e');
//       return false;
//     }
//   }

//   // ================= GET USER =================
//   Future<UserModel?> getUserData() async {
//     try {
//       final user = _auth.currentUser;
//       if (user == null) {
//         debugPrint('⚠️ No user logged in');
//         return null;
//       }

//       final doc = await _firestore.collection('users').doc(user.uid).get();
      
//       if (!doc.exists) {
//         debugPrint('⚠️ User document does not exist, creating...');
//         await _ensureUserDocumentExists(user);
        
//         // Fetch again
//         final newDoc = await _firestore.collection('users').doc(user.uid).get();
//         if (!newDoc.exists) return null;
        
//         return UserModel.fromFirebase(newDoc.data()!);
//       }

//       return UserModel.fromFirebase(doc.data()!);
//     } catch (e) {
//       debugPrint('❌ Get user data error: $e');
//       return null;
//     }
//   }

//   // ================= LOGOUT =================
//   Future<void> logout() async {
//     try {
//       await _auth.signOut();
//       debugPrint('✅ User logged out successfully');
//     } catch (e) {
//       debugPrint('❌ Logout error: $e');
//     }
//   }

//   User? get currentUser => _auth.currentUser;
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  // ================= EMAIL LOGIN =================
  Future<bool> login(String email, String password) async {
    try {
      debugPrint('🔐 Starting login for: $email');
      
      if (email.isEmpty || password.isEmpty) {
        debugPrint('❌ Email or password is empty');
        return false;
      }

      debugPrint('📡 Calling Firebase signInWithEmailAndPassword...');
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      debugPrint('✅ Firebase signInWithEmailAndPassword completed');
      debugPrint('   User: ${userCredential.user?.uid}');
      debugPrint('   Email: ${userCredential.user?.email}');

      if (userCredential.user != null) {
        debugPrint('✅ Login successful for: ${userCredential.user!.email}');
        
        // Ensure user document exists
        debugPrint('📄 Ensuring user document exists...');
        await _ensureUserDocumentExists(userCredential.user!);
        
        // Save FCM token after successful login
        debugPrint('🔔 Saving FCM token...');
        await saveFcmToken();
        
        debugPrint('✅ Login process completed successfully');
        return true;
      }

      debugPrint('❌ User credential is null');
      return false;
      
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuthException during login');
      debugPrint('   Code: ${e.code}');
      debugPrint('   Message: ${e.message}');
      debugPrint('   Plugin: ${e.plugin}');
      
      // Log specific error cases
      switch (e.code) {
        case 'user-not-found':
          debugPrint('   → User does not exist');
          break;
        case 'wrong-password':
          debugPrint('   → Invalid password');
          break;
        case 'invalid-email':
          debugPrint('   → Invalid email format');
          break;
        case 'user-disabled':
          debugPrint('   → User account has been disabled');
          break;
        default:
          debugPrint('   → Unknown error code');
      }
      
      return false;
    } catch (e, stackTrace) {
      debugPrint('❌ Unexpected error during login');
      debugPrint('   Error: $e');
      debugPrint('   Type: ${e.runtimeType}');
      debugPrint('   Stack trace: $stackTrace');
      return false;
    }
  }

  // ================= EMAIL SIGNUP =================
  Future<bool> signup(String email, String password) async {
    try {
      debugPrint('📝 Starting signup for: $email');
      
      if (email.isEmpty || password.isEmpty) {
        debugPrint('❌ Email or password is empty');
        return false;
      }

      debugPrint('📡 Calling Firebase createUserWithEmailAndPassword...');
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      debugPrint('✅ Firebase createUserWithEmailAndPassword completed');
      
      final user = userCredential.user;
      if (user != null) {
        debugPrint('✅ Signup successful for: ${user.email}');
        debugPrint('   User ID: ${user.uid}');
        
        // Create user document
        debugPrint('📄 Creating user document in Firestore...');
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': user.email,
          'createdAt': FieldValue.serverTimestamp(),
          'isProfileComplete': false,
        });
        debugPrint('✅ User document created');

        // Save FCM token after signup
        debugPrint('🔔 Saving FCM token...');
        await saveFcmToken();
        
        debugPrint('✅ Signup process completed successfully');
        return true;
      }
      
      debugPrint('❌ User is null after signup');
      return false;
      
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ FirebaseAuthException during signup');
      debugPrint('   Code: ${e.code}');
      debugPrint('   Message: ${e.message}');
      
      switch (e.code) {
        case 'email-already-in-use':
          debugPrint('   → Email already registered');
          break;
        case 'weak-password':
          debugPrint('   → Password is too weak');
          break;
        case 'invalid-email':
          debugPrint('   → Invalid email format');
          break;
        default:
          debugPrint('   → Unknown error code');
      }
      
      return false;
    } catch (e, stackTrace) {
      debugPrint('❌ Unexpected error during signup');
      debugPrint('   Error: $e');
      debugPrint('   Type: ${e.runtimeType}');
      debugPrint('   Stack trace: $stackTrace');
      return false;
    }
  }

  // ================= ENSURE USER DOCUMENT =================
  Future<void> _ensureUserDocumentExists(User user) async {
    try {
      debugPrint('📄 Checking if user document exists for: ${user.uid}');
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();

      if (!doc.exists) {
        debugPrint('📝 User document does not exist, creating...');
        await docRef.set({
          'uid': user.uid,
          'email': user.email,
          'phoneNumber': user.phoneNumber,
          'createdAt': FieldValue.serverTimestamp(),
          'isProfileComplete': false,
        });
        debugPrint('✅ User document created for: ${user.uid}');
      } else {
        debugPrint('✅ User document already exists');
      }
    } catch (e) {
      debugPrint('❌ Error ensuring user document: $e');
    }
  }

  // ================= PHONE VERIFICATION =================
  Future<void> verifyPhoneNumber(
    String phoneNumber,
    Function(String) onCodeSent,
    Function(String) onError,
    Function() onAutoVerified,
  ) async {
    try {
      debugPrint('📱 Starting phone verification for: $phoneNumber');
      
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 120),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            debugPrint('🔄 Auto-verification started...');
            await _signInWithPhoneCredential(credential);
            onAutoVerified();
          } catch (e) {
            debugPrint('❌ Auto verification error: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('❌ Verification failed: ${e.code} - ${e.message}');
          onError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('✅ OTP sent successfully: $verificationId');
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('⏱️ Auto retrieval timeout: $verificationId');
        },
      );
    } catch (e) {
      debugPrint('❌ Phone verification error: $e');
      onError(e.toString());
    }
  }

  // ================= OTP VERIFICATION =================
  Future<bool> verifyOTP(String verificationId, String otp) async {
    try {
      debugPrint('🔐 Verifying OTP: $otp');
      debugPrint('   Verification ID: $verificationId');
      
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      await _signInWithPhoneCredential(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ OTP verification error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('❌ Unexpected OTP error: $e');
      return false;
    }
  }

  // ================= PRIVATE SIGN-IN =================
  Future<void> _signInWithPhoneCredential(PhoneAuthCredential credential) async {
    try {
      debugPrint('📱 Signing in with phone credential...');
      
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('User is null after sign in');
      }

      debugPrint('✅ Phone sign-in successful: ${user.uid}');

      // Check if user document exists
      debugPrint('📄 Checking for existing user document...');
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      // Create or update user document
      final existingData = userDoc.exists ? userDoc.data() : null;
      
      debugPrint('📝 Creating/updating user document...');
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'phoneNumber': user.phoneNumber,
        'createdAt': existingData?['createdAt'] ?? FieldValue.serverTimestamp(),
        'isProfileComplete': existingData?['isProfileComplete'] ?? false,
      }, SetOptions(merge: true));

      debugPrint('✅ User document updated in Firestore');

      // Save FCM token
      await saveFcmToken();
      
    } catch (e, stackTrace) {
      debugPrint('❌ Error in _signInWithPhoneCredential: $e');
      debugPrint('   Stack trace: $stackTrace');
      rethrow;
    }
  }

  // ================= SAVE FCM TOKEN =================
  Future<void> saveFcmToken() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        debugPrint('⚠️ No user logged in, cannot save FCM token');
        return;
      }

      debugPrint('🔔 Getting FCM token...');
      final token = await _messaging.getToken();
      if (token == null) {
        debugPrint('⚠️ FCM token is null');
        return;
      }

      debugPrint('📝 Saving FCM token to Firestore...');
      await _firestore.collection('users').doc(user.uid).set({
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('✅ FCM token saved for user: ${user.uid}');
      debugPrint('🔑 Token: ${token.substring(0, 20)}...');
    } catch (e) {
      debugPrint('❌ Save FCM token error: $e');
    }
  }

  // ================= PROFILE =================
  Future<bool> completeProfile(String name, String? email) async {
    try {
      debugPrint('📝 Completing profile for user...');
      
      final user = _auth.currentUser;
      if (user == null) {
        debugPrint('❌ No user logged in');
        return false;
      }

      final updates = <String, dynamic>{
        'name': name,
        'isProfileComplete': true,
        'profileUpdatedAt': FieldValue.serverTimestamp(),
      };

      if (email != null && email.isNotEmpty) {
        updates['email'] = email;
      }

      debugPrint('💾 Updating Firestore with profile data...');
      await _firestore.collection('users').doc(user.uid).set(
        updates,
        SetOptions(merge: true),
      );

      debugPrint('✅ Profile completed for user: ${user.uid}');
      return true;
    } catch (e) {
      debugPrint('❌ Complete profile error: $e');
      return false;
    }
  }

  // ================= GET USER =================
  Future<UserModel?> getUserData() async {
    try {
      debugPrint('📊 Getting user data...');
      
      final user = _auth.currentUser;
      if (user == null) {
        debugPrint('⚠️ No user logged in');
        return null;
      }

      debugPrint('📄 Fetching user document from Firestore...');
      final doc = await _firestore.collection('users').doc(user.uid).get();
      
      if (!doc.exists) {
        debugPrint('⚠️ User document does not exist, creating...');
        await _ensureUserDocumentExists(user);
        
        // Fetch again
        final newDoc = await _firestore.collection('users').doc(user.uid).get();
        if (!newDoc.exists) {
          debugPrint('❌ Failed to create user document');
          return null;
        }
        
        debugPrint('✅ User data fetched successfully');
        return UserModel.fromFirebase(newDoc.data()!);
      }

      debugPrint('✅ User data fetched successfully');
      return UserModel.fromFirebase(doc.data()!);
    } catch (e, stackTrace) {
      debugPrint('❌ Get user data error: $e');
      debugPrint('   Stack trace: $stackTrace');
      return null;
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    try {
      debugPrint('🚪 Logging out user...');
      await _auth.signOut();
      debugPrint('✅ User logged out successfully');
    } catch (e) {
      debugPrint('❌ Logout error: $e');
    }
  }

  User? get currentUser => _auth.currentUser;
}