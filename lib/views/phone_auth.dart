

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:pin_code_fields/pin_code_fields.dart';

// class PhoneAuthPage extends StatefulWidget {
//   const PhoneAuthPage({super.key});

//   @override
//   State<PhoneAuthPage> createState() => _PhoneAuthPageState();
// }

// class _PhoneAuthPageState extends State<PhoneAuthPage> {
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _otpController = TextEditingController();

//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   String _verificationId = '';
//   bool _codeSent = false;
//   bool _isLoading = false;
//   int _secondsRemaining = 120;
//   Timer? _timer;
//   int? _resendToken;

//   @override
//   void dispose() {
//     _phoneController.dispose();
//     _otpController.dispose();
//     _timer?.cancel();
//     super.dispose();
//   }

//   void _startTimer() {
//     _secondsRemaining = 120;
//     _timer?.cancel();
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_secondsRemaining > 0) {
//         setState(() => _secondsRemaining--);
//       } else {
//         timer.cancel();
//       }
//     });
//   }

//   // Format phone number to E.164 format
//   String _formatPhoneNumber(String phone) {
//     String digits = phone.replaceAll(RegExp(r'\D'), '');

//     if (!digits.startsWith('92')) {
//       if (digits.startsWith('0')) {
//         digits = digits.substring(1);
//       }
//       digits = '92$digits';
//     }

//     return '+$digits';
//   }

//   Future<void> _sendOTP() async {
//     if (_phoneController.text.trim().isEmpty) {
//       _showSnackBar('Please enter phone number', Colors.red);
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//       _verificationId = ''; // Clear stale ID
//     });

//     try {
//       final formattedPhone = _formatPhoneNumber(_phoneController.text.trim());
//       debugPrint('📱 Sending OTP to: $formattedPhone');
//       if (_codeSent) {
//         _otpController.clear(); // Clear old OTP input on resend
//       }

//       await _auth.verifyPhoneNumber(
//         phoneNumber: formattedPhone,
//         timeout: const Duration(seconds: 120),
//         forceResendingToken: _resendToken,
        
//         verificationCompleted: (PhoneAuthCredential credential) async {
//           debugPrint('✅ Auto verification completed');
//           await _signInWithCredential(credential);
//         },

//         verificationFailed: (FirebaseAuthException e) {
//           debugPrint('❌ Verification failed: ${e.code} - ${e.message}');
//           setState(() => _isLoading = false);
          
//           String errorMessage = 'Verification failed';
//           if (e.code == 'invalid-phone-number') {
//             errorMessage = 'Invalid phone number format';
//           } else if (e.code == 'too-many-requests') {
//             errorMessage = 'Too many requests. Please try again later';
//           } else {
//             errorMessage = e.message ?? 'Verification failed';
//           }
          
//           _showSnackBar(errorMessage, Colors.red);
//         },

//         codeSent: (String verificationId, int? resendToken) {
//           debugPrint('📨 OTP sent successfully. Verification ID: $verificationId');
//           setState(() {
//             _verificationId = verificationId;
//             _resendToken = resendToken;
//             _codeSent = true;
//             _isLoading = false;
//           });
//           _startTimer();
//           _showSnackBar('OTP sent to $formattedPhone', Colors.green);
//         },

//         codeAutoRetrievalTimeout: (String verificationId) {
//           debugPrint('⏱️ Auto retrieval timeout. Verification ID: $verificationId');
//           _verificationId = verificationId;
//         },
//       );
//     } catch (e) {
//       debugPrint('❌ Error sending OTP: $e');
//       setState(() => _isLoading = false);
//       _showSnackBar('Error: $e', Colors.red);
//     }
//   }

//   Future<void> _verifyOTP() async {
//     final otp = _otpController.text.trim();
    
//     if (otp.length != 6) {
//       _showSnackBar('Please enter 6-digit OTP', Colors.red);
//       return;
//     }

//     if (_verificationId.isEmpty) {
//       _showSnackBar('Verification ID is missing. Please resend OTP', Colors.red);
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       debugPrint('🔐 Verifying OTP: $otp with ID: $_verificationId');

//       final credential = PhoneAuthProvider.credential(
//         verificationId: _verificationId,
//         smsCode: otp,
//       );

//       await _signInWithCredential(credential);
//     } on FirebaseAuthException catch (e) {
//       debugPrint('❌ Firebase Auth Error: ${e.code} - ${e.message}');
//       setState(() => _isLoading = false);
      
//       String errorMessage = 'Verification failed';
//       if (e.code == 'invalid-verification-code') {
//         errorMessage = 'Invalid OTP. Please check and try again';
//         _otpController.clear();
//       } else if (e.code == 'session-expired') {
//         errorMessage = 'OTP expired. Click "Resend OTP" to get a new code';
//         _otpController.clear();
//         // Don't reset _codeSent, keep the user on OTP screen
//       } else {
//         errorMessage = e.message ?? 'Verification failed';
//       }
      
//       _showSnackBar(errorMessage, Colors.red);
//     } catch (e) {
//       debugPrint('❌ Error verifying OTP: $e');
//       setState(() => _isLoading = false);
//       _showSnackBar('An error occurred. Please try again.', Colors.red);
//     }
//   }

//   Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
//     try {
//       debugPrint('🔑 Signing in with credential...');
//       final userCredential = await _auth.signInWithCredential(credential);
//       final user = userCredential.user;

//       if (user == null) {
//         throw Exception('User is null after sign in');
//       }

//       debugPrint('✅ User signed in: ${user.uid}');

//       // Check if user document exists
//       final userDoc = await _firestore.collection('users').doc(user.uid).get();

//       // Create/update user document
//       await _firestore.collection('users').doc(user.uid).set({
//         'uid': user.uid,
//         'phoneNumber': user.phoneNumber,
//         'createdAt': FieldValue.serverTimestamp(),
//         'isProfileComplete': userDoc.exists 
//             ? (userDoc.data()?['isProfileComplete'] ?? false) 
//             : false,
//       }, SetOptions(merge: true));

//       debugPrint('✅ User document created/updated in Firestore');

//       setState(() => _isLoading = false);

//       if (mounted) {
//         _showSnackBar('Phone verified successfully!', Colors.green);
//         // Pop back to let AuthWrapper handle navigation
//         Navigator.of(context).popUntil((route) => route.isFirst);
//       }
//     } catch (e) {
//       debugPrint('❌ Error signing in: $e');
//       setState(() => _isLoading = false);
//       _showSnackBar('Sign in failed: ${e.toString()}', Colors.red);
//     }
//   }

//   void _showSnackBar(String message, Color backgroundColor) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: backgroundColor,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Phone Login'),
//         backgroundColor: Colors.amber,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const SizedBox(height: 40),

//             const Icon(
//               Icons.phone_android,
//               size: 80,
//               color: Colors.amber,
//             ),

//             const SizedBox(height: 20),

//             const Text(
//               'Phone Verification',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),

//             const SizedBox(height: 10),

//             Text(
//               _codeSent
//                   ? 'Enter the 6-digit code sent to your phone'
//                   : 'Enter your phone number to receive OTP',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey[600],
//               ),
//             ),

//             const SizedBox(height: 40),

//             if (!_codeSent) ...[
//               TextField(
//                 controller: _phoneController,
//                 keyboardType: TextInputType.phone,
//                 decoration: InputDecoration(
//                   labelText: 'Phone Number',
//                   hintText: '3012345678',
//                   prefixText: '+92 ',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   prefixIcon: const Icon(Icons.phone),
//                 ),
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 'Enter your phone number without country code',
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey[600],
//                   fontStyle: FontStyle.italic,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _isLoading ? null : _sendOTP,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.amber,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: _isLoading
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Send OTP',
//                         style: TextStyle(fontSize: 16),
//                       ),
//               ),
//             ],

//             if (_codeSent) ...[
//               Text(
//                 _secondsRemaining > 0 
//                     ? 'Code expires in: ${_secondsRemaining}s'
//                     : 'Code expired! Click Resend OTP',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.bold,
//                   color: _secondsRemaining > 0 ? Colors.green : Colors.red,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               PinCodeTextField(
//                 appContext: context,
//                 length: 6,
//                 controller: _otpController,
//                 keyboardType: TextInputType.number,
//                 animationType: AnimationType.fade,
//                 pinTheme: PinTheme(
//                   shape: PinCodeFieldShape.box,
//                   borderRadius: BorderRadius.circular(8),
//                   fieldHeight: 50,
//                   fieldWidth: 45,
//                   activeFillColor: Colors.white,
//                   inactiveFillColor: Colors.white,
//                   selectedFillColor: Colors.amber[50],
//                   activeColor: Colors.amber,
//                   inactiveColor: Colors.grey,
//                   selectedColor: Colors.amber,
//                 ),
//                 animationDuration: const Duration(milliseconds: 300),
//                 enableActiveFill: true,
//                 onCompleted: (code) {
//                   debugPrint('OTP completed: $code');
//                 },
//                 onChanged: (value) {},
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _isLoading ? null : _verifyOTP,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.amber,
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: _isLoading
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text(
//                         'Verify OTP',
//                         style: TextStyle(fontSize: 16),
//                       ),
//               ),
//               const SizedBox(height: 16),
//               TextButton(
//                 onPressed: _isLoading
//                     ? null
//                     : () {
//                         setState(() {
//                           _codeSent = false;
//                           _otpController.clear();
//                           _verificationId = '';
//                         });
//                       },
//                 child: const Text('Change Phone Number'),
//               ),
//               TextButton(
//                 onPressed: _isLoading ? null : _sendOTP,
//                 child: const Text('Resend OTP'),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';  
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class PhoneAuthPage extends StatefulWidget {
  const PhoneAuthPage({super.key});

  @override
  State<PhoneAuthPage> createState() => _PhoneAuthPageState();
}

class _PhoneAuthPageState extends State<PhoneAuthPage> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _verificationId = '';
  bool _codeSent = false;
  bool _isLoading = false;
  int _secondsRemaining = 120;
  Timer? _timer;
  int? _resendToken;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _secondsRemaining = 120;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  String _formatPhoneNumber(String phone) {
    String digits = phone.replaceAll(RegExp(r'\D'), '');

    if (!digits.startsWith('92')) {
      if (digits.startsWith('0')) {
        digits = digits.substring(1);
      }
      digits = '92$digits';
    }

    return '+$digits';
  }

  Future<void> _sendOTP() async {
    if (_phoneController.text.trim().isEmpty) {
      _showSnackBar('Please enter phone number', Colors.red);
      return;
    }

    setState(() {
      _isLoading = true;
      _verificationId = '';
    });

    try {
      final formattedPhone = _formatPhoneNumber(_phoneController.text.trim());
      debugPrint('📱 Sending OTP to: $formattedPhone');
      
      if (_codeSent) {
        _otpController.clear();
      }

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        timeout: const Duration(seconds: 120),
        forceResendingToken: _resendToken,
        
        // IMPORTANT: Don't rely on auto-verification
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('🔄 Auto-verification triggered (will be ignored)');
          // Don't auto-sign in, let user enter OTP manually
        },

        verificationFailed: (FirebaseAuthException e) {
          debugPrint('❌ Verification failed: ${e.code} - ${e.message}');
          setState(() => _isLoading = false);
          
          String errorMessage = 'Verification failed';
          if (e.code == 'invalid-phone-number') {
            errorMessage = 'Invalid phone number format';
          } else if (e.code == 'too-many-requests') {
            errorMessage = 'Too many requests. Please try again later';
          } else {
            errorMessage = e.message ?? 'Verification failed';
          }
          
          _showSnackBar(errorMessage, Colors.red);
        },

        codeSent: (String verificationId, int? resendToken) {
          debugPrint('📨 OTP sent successfully. Verification ID: $verificationId');
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _codeSent = true;
            _isLoading = false;
          });
          _startTimer();
          _showSnackBar('OTP sent to $formattedPhone', Colors.green);
        },

        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('⏱️ Auto retrieval timeout. Verification ID: $verificationId');
          if (_verificationId.isEmpty) {
            _verificationId = verificationId;
          }
        },
      );
    } catch (e) {
      debugPrint('❌ Error sending OTP: $e');
      setState(() => _isLoading = false);
      _showSnackBar('Error: ${e.toString()}', Colors.red);
    }
  }

  Future<void> _verifyOTP() async {
    final otp = _otpController.text.trim();
    
    if (otp.length != 6) {
      _showSnackBar('Please enter 6-digit OTP', Colors.red);
      return;
    }

    if (_verificationId.isEmpty) {
      _showSnackBar('Verification ID is missing. Please resend OTP', Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      debugPrint('🔐 Verifying OTP: $otp with ID: $_verificationId');

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: otp,
      );

      // Sign in with credential
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('User is null after sign in');
      }

      debugPrint('✅ User signed in: ${user.uid}');

      // Check if user document exists
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      // Create/update user document
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'phoneNumber': user.phoneNumber,
        'createdAt': userDoc.exists && userDoc.data()?['createdAt'] != null
            ? userDoc.data()!['createdAt']
            : FieldValue.serverTimestamp(),
        'isProfileComplete': userDoc.exists
            ? (userDoc.data()?['isProfileComplete'] ?? false)
            : false,
      }, SetOptions(merge: true));

      debugPrint('✅ User document created/updated in Firestore');

      setState(() => _isLoading = false);

      if (mounted) {
        _showSnackBar('Phone verified successfully!', Colors.green);
        // Pop back to let AuthWrapper handle navigation
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      setState(() => _isLoading = false);
      
      String errorMessage = 'Verification failed';
      if (e.code == 'invalid-verification-code') {
        errorMessage = 'Invalid OTP. Please check and try again';
        _otpController.clear();
      } else if (e.code == 'session-expired') {
        errorMessage = 'OTP expired. Click "Resend OTP" to get a new code';
        _otpController.clear();
      } else {
        errorMessage = e.message ?? 'Verification failed';
      }
      
      _showSnackBar(errorMessage, Colors.red);
    } catch (e) {
      debugPrint('❌ Error verifying OTP: $e');
      setState(() => _isLoading = false);
      _showSnackBar('An error occurred. Please try again.', Colors.red);
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Login'),
        backgroundColor: Colors.amber,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),

            const Icon(
              Icons.phone_android,
              size: 80,
              color: Colors.amber,
            ),

            const SizedBox(height: 20),

            const Text(
              'Phone Verification',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              _codeSent
                  ? 'Enter the 6-digit code sent to your phone'
                  : 'Enter your phone number to receive OTP',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 40),

            if (!_codeSent) ...[
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '3012345678',
                  prefixText: '+92 ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Enter your phone number without country code',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _sendOTP,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Send OTP',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],

            if (_codeSent) ...[
              Text(
                _secondsRemaining > 0 
                    ? 'Code expires in: ${_secondsRemaining}s'
                    : 'Code expired! Click Resend OTP',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _secondsRemaining > 0 ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 20),
              PinCodeTextField(
                appContext: context,
                length: 6,
                controller: _otpController,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(8),
                  fieldHeight: 50,
                  fieldWidth: 45,
                  activeFillColor: Colors.white,
                  inactiveFillColor: Colors.white,
                  selectedFillColor: Colors.amber[50],
                  activeColor: Colors.amber,
                  inactiveColor: Colors.grey,
                  selectedColor: Colors.amber,
                ),
                animationDuration: const Duration(milliseconds: 300),
                enableActiveFill: true,
                onCompleted: (code) {
                  debugPrint('OTP completed: $code');
                },
                onChanged: (value) {},
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _verifyOTP,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Verify OTP',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() {
                          _codeSent = false;
                          _otpController.clear();
                          _verificationId = '';
                        });
                      },
                child: const Text('Change Phone Number'),
              ),
              TextButton(
                onPressed: _isLoading ? null : _sendOTP,
                child: const Text('Resend OTP'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}