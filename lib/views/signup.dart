// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';


// class SignupPage extends StatelessWidget {
//   const SignupPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     TextEditingController emailController = TextEditingController();
//     TextEditingController passwordController = TextEditingController();

//     return Scaffold(
//       appBar: AppBar(title: const Text('Sign Up')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: emailController,
//               decoration: const InputDecoration(labelText: 'Email'),
//             ),
//             TextField(
//               controller: passwordController,
//               obscureText: true,
//               decoration: const InputDecoration(labelText: 'Password'),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () async {
//                 try {
//                   // 1️⃣ Create user in Firebase Auth
//                   await FirebaseAuth.instance.createUserWithEmailAndPassword(
//                     email: emailController.text.trim(),
//                     password: passwordController.text.trim(),
//                   );

//                   // 2️⃣ Get authenticated user (IMPORTANT)
//                   User? user = FirebaseAuth.instance.currentUser;

//                   if (user == null) {
//                     throw Exception("User is null after signup");
//                   }

//                   // 3️⃣ Create user document in Firestore
//                   await FirebaseFirestore.instance
//                       .collection('users')
//                       .doc(user.uid)
//                       .set({
//                     'uid': user.uid,
//                     'email': user.email,
//                     'createdAt': FieldValue.serverTimestamp(),
//                   });

//                   print("✅ USER CREATED IN FIRESTORE: ${user.uid}");

//                   Navigator.pop(context);
//                 } on FirebaseAuthException catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text(e.message ?? 'Auth failed')),
//                   );
//                 } on FirebaseException catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text(e.message ?? 'Firestore failed')),
//                   );
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text(e.toString())),
//                   );
//                 }
//               },

//               child: const Text('Sign Up'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up'), backgroundColor: Colors.amber),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: authController.isLoading
                  ? null
                  : () async {
                      final success = await authController.signup(
                        emailController.text.trim(),
                        passwordController.text.trim(),
                      );
                      if (success && context.mounted) {
                        Navigator.pop(context);
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Signup failed')),
                        );
                      }
                    },
              child: authController.isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Sign Up'),
            ),
          ],
        ),
      ),
    );
  }
}