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

  String _verificationId = '';
  bool _codeSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  // Format phone number to E.164 format
  String _formatPhoneNumber(String phone) {
    // Remove all non-digit characters
    String digits = phone.replaceAll(RegExp(r'\D'), '');

    // If doesn't start with country code, add Pakistan's +92
    if (!digits.startsWith('92')) {
      // Remove leading 0 if present
      if (digits.startsWith('0')) {
        digits = digits.substring(1);
      }
      digits = '92$digits';
    }

    return '+$digits';
  }

  Future<void> _sendOTP() async {
    if (_phoneController.text.trim().isEmpty) {
      _showSnackBar('Please enter phone number');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final formattedPhone = _formatPhoneNumber(_phoneController.text.trim());
      debugPrint('📱 Sending OTP to: $formattedPhone');

      await _auth.verifyPhoneNumber(
        phoneNumber: formattedPhone,
        timeout: const Duration(seconds: 60),

        // Verification completed automatically (Android only)
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('✅ Auto verification completed');
          await _signInWithCredential(credential);
        },

        // Verification failed
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('❌ Verification failed: ${e.message}');
          setState(() => _isLoading = false);
          _showSnackBar('Verification failed: ${e.message}');
        },

        // OTP sent successfully
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('📨 OTP sent successfully');
          setState(() {
            _verificationId = verificationId;
            _codeSent = true;
            _isLoading = false;
          });
          _showSnackBar('OTP sent to $formattedPhone');
        },

        // Auto-retrieval timeout
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('⏱️ Auto retrieval timeout');
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      debugPrint('❌ Error sending OTP: $e');
      setState(() => _isLoading = false);
      _showSnackBar('Error: $e');
    }
  }

  Future<void> _verifyOTP() async {
    if (_otpController.text.trim().length != 6) {
      _showSnackBar('Please enter 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    try {
      debugPrint('🔐 Verifying OTP: ${_otpController.text.trim()}');

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: _otpController.text.trim(),
      );

      await _signInWithCredential(credential);
    } catch (e) {
      debugPrint('❌ Error verifying OTP: $e');
      setState(() => _isLoading = false);
      _showSnackBar('Invalid OTP. Please try again.');
    }
  }

  // Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
  //   try {
  //     final userCredential = await _auth.signInWithCredential(credential);
  //     final user = userCredential.user;

  //     if (user == null) {
  //       throw Exception('User is null after sign in');
  //     }

  //     debugPrint('✅ User signed in: ${user.uid}');

  //     // Create user document in Firestore if it doesn't exist
  //     final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);
  //     final docSnapshot = await userDoc.get();

  //     if (!docSnapshot.exists) {
  //       await userDoc.set({
  //         'uid': user.uid,
  //         'phoneNumber': user.phoneNumber,
  //         'createdAt': FieldValue.serverTimestamp(),
  //       });
  //       debugPrint('✅ User document created in Firestore');
  //     }

  //     setState(() => _isLoading = false);

  //     if (mounted) {
  //       _showSnackBar('Login successful!');
  //       // Navigation will be handled by StreamBuilder in main.dart
  //     }
  //   } catch (e) {
  //     debugPrint('❌ Error signing in: $e');
  //     setState(() => _isLoading = false);
  //     _showSnackBar('Sign in failed: $e');
  //   }
  // }
  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      // Sign in with credential
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('User is null after sign in');
      }

      debugPrint('✅ User signed in: ${user.uid}');

      // Create user document in Firestore if it doesn't exist
      final userDoc =
          FirebaseFirestore.instance.collection('users').doc(user.uid);

      // Use set with merge option instead of checking existence first
      await userDoc.set({
        'uid': user.uid,
        'phoneNumber': user.phoneNumber,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)); // ← This merges instead of overwriting

      debugPrint('✅ User document created/updated in Firestore');

      setState(() => _isLoading = false);

      if (mounted) {
        _showSnackBar('Login successful!');
        // Navigation happens automatically via StreamBuilder
      }
    } catch (e) {
      debugPrint('❌ Error signing in: $e');
      setState(() => _isLoading = false);
      _showSnackBar('Sign in failed: ${e.toString()}');
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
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

            // Icon
            const Icon(
              Icons.phone_android,
              size: 80,
              color: Colors.amber,
            ),

            const SizedBox(height: 20),

            // Title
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

            // Phone Number Input
            if (!_codeSent) ...[
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '03001234567',
                  prefixText: '+92 ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone),
                ),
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

            // OTP Input
            if (_codeSent) ...[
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
