
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:firebase_storage/firebase_storage.dart';
// // import 'todo_title.dart';

// // class MyHomePage extends StatefulWidget {
// //   const MyHomePage({super.key});

// //   @override
// //   State<MyHomePage> createState() => _MyHomePageState();
// // }

// // class _MyHomePageState extends State<MyHomePage> {
// //   final TextEditingController _textController = TextEditingController();
// //   File? _selectedImage;
// //   bool _isUploading = false;

// //   User? get currentUser => FirebaseAuth.instance.currentUser;

// //   CollectionReference? get userTodos {
// //     final user = FirebaseAuth.instance.currentUser;
// //     if (user == null) return null;
// //     return FirebaseFirestore.instance
// //         .collection('users')
// //         .doc(user.uid)
// //         .collection('todos');
// //   }

// //   Future<void> _pickImage() async {
// //     final picker = ImagePicker();
// //     final picked = await picker.pickImage(source: ImageSource.gallery);
// //     if (picked != null) {
// //       setState(() {
// //         _selectedImage = File(picked.path);
// //       });
// //     }
// //   }

// //   Future<String> _uploadImage(File file, String todoId) async {
// //     final uid = FirebaseAuth.instance.currentUser!.uid;
// //     final ref = FirebaseStorage.instance
// //         .ref()
// //         .child('users/$uid/todos/$todoId/${DateTime.now().millisecondsSinceEpoch}.jpg');
// //     await ref.putFile(file);
// //     return await ref.getDownloadURL();
// //   }

// //   void _addTodo() {
// //     if (currentUser == null || userTodos == null) return;

// //     showDialog(
// //       context: context,
// //       builder: (_) {
// //         bool isLocalUploading = false;

// //         return StatefulBuilder(
// //           builder: (context, setStateDialog) => AlertDialog(
// //             title: const Text('Add New Task'),
// //             content: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 TextField(
// //                   controller: _textController,
// //                   decoration: const InputDecoration(hintText: 'Task name'),
// //                 ),
// //                 const SizedBox(height: 10),
// //                 IconButton(
// //                   icon: const Icon(Icons.image),
// //                   onPressed: isLocalUploading
// //                       ? null
// //                       : () async {
// //                           await _pickImage();
// //                           setStateDialog(() {}); // update dialog
// //                         },
// //                 ),
// //                 if (_selectedImage != null) const Text("Image selected "),
// //               ],
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: isLocalUploading
// //                     ? null
// //                     : () {
// //                         _textController.clear();
// //                         _selectedImage = null;
// //                         Navigator.pop(context);
// //                       },
// //                 child: const Text('Cancel'),
// //               ),
// //               ElevatedButton(
// //                 onPressed: isLocalUploading
// //                     ? null
// //                     : () async {
// //                         if (_textController.text.isEmpty) return;
// //                         setStateDialog(() => isLocalUploading = true);

// //                         try {
// //                           final docRef = userTodos!.doc();
// //                           String? imageUrl;
// //                           if (_selectedImage != null) {
// //                             if (!_selectedImage!.existsSync()) {
// //                               throw Exception("Image file not found at path: ${_selectedImage!.path}");
// //                             }
// //                             imageUrl = await _uploadImage(_selectedImage!, docRef.id);
// //                           }

// //                           await docRef.set({
// //                             'task': _textController.text,
// //                             'completed': false,
// //                             'attachmentUrl': imageUrl ?? '',
// //                             'createdAt': FieldValue.serverTimestamp(),
// //                           });

// //                           if (context.mounted) {
// //                             Navigator.pop(context);
// //                             // Clear fields after successful close
// //                             setState(() {
// //                               _selectedImage = null;
// //                               _textController.clear();
// //                             });
// //                           }
// //                         } catch (e) {
// //                           debugPrint("Image Upload Error: $e"); // Debug print
// //                           setStateDialog(() => isLocalUploading = false);
// //                           if (context.mounted) {
// //                             showDialog(
// //                               context: context,
// //                               builder: (context) => AlertDialog(
// //                                 icon: const Icon(Icons.error, color: Colors.red),
// //                                 title: const Text('Upload Failed'),
// //                                 content: Text('Could not upload image.\n\nError: $e'),
// //                                 actions: [
// //                                   TextButton(
// //                                     onPressed: () => Navigator.pop(context),
// //                                     child: const Text('OK'),
// //                                   ),
// //                                 ],
// //                               ),
// //                             );
// //                           }
// //                         }
// //                       },
// //                 child: isLocalUploading
// //                     ? const SizedBox(
// //                         width: 20,
// //                         height: 20,
// //                         child: CircularProgressIndicator(strokeWidth: 2),
// //                       )
// //                     : const Text('Add'),
// //               ),
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (currentUser == null) {
// //       return const Scaffold(
// //         body: Center(child: Text("User not logged in")),
// //       );
// //     }

// //     return Scaffold(
// //       backgroundColor: Colors.amber[100],
// //       appBar: AppBar(
// //         title: const Text('TO DO'),
// //         backgroundColor: Colors.amber,
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.logout),
// //             onPressed: () async {
// //               await FirebaseAuth.instance.signOut();
// //             },
// //           ),
// //         ],
// //       ),
// //       floatingActionButton: FloatingActionButton(
// //         onPressed: _addTodo,
// //         backgroundColor: Colors.amber,
// //         child: const Icon(Icons.add),
// //       ),
// //       body: _isUploading
// //           ? const Center(child: CircularProgressIndicator())
// //           : StreamBuilder<QuerySnapshot>(
// //               stream: userTodos?.orderBy('createdAt', descending: true).snapshots(),
// //               builder: (context, snapshot) {
// //                 if (!snapshot.hasData) {
// //                   return const Center(child: CircularProgressIndicator());
// //                 }

// //                 final docs = snapshot.data!.docs;
// //                 if (docs.isEmpty) {
// //                   return const Center(child: Text("No tasks yet"));
// //                 }

// //                 return ListView.builder(
// //                   itemCount: docs.length,
// //                   itemBuilder: (_, i) {
// //                     final doc = docs[i];
// //                     final data = doc.data() as Map<String, dynamic>;

// //                     return TodoTitle(
// //                       taskName: data['task'] ?? 'No Title',
// //                       taskCompleted: data['completed'] ?? false,
// //                       attachmentUrl: data['attachmentUrl'], // Firebase URL
// //                       onChanged: (_) => userTodos!
// //                           .doc(doc.id)
// //                           .update({'completed': !data['completed']}),
// //                       onDelete: () => userTodos!.doc(doc.id).delete(),
// //                     );
// //                   },
// //                 );
// //               },
// //             ),
// //     );
// //   }
// // }
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:firebase_storage/firebase_storage.dart';
// // import 'todo_title.dart';

// // class MyHomePage extends StatefulWidget {
// //   const MyHomePage({super.key});

// //   @override
// //   State<MyHomePage> createState() => _MyHomePageState();
// // }

// // class _MyHomePageState extends State<MyHomePage> {
// //   final TextEditingController _textController = TextEditingController();

// //   User? get currentUser => FirebaseAuth.instance.currentUser;

// //   CollectionReference? get userTodos {
// //     final user = FirebaseAuth.instance.currentUser;
// //     if (user == null) return null;
// //     return FirebaseFirestore.instance
// //         .collection('users')
// //         .doc(user.uid)
// //         .collection('todos');
// //   }

// //   Future<String> _uploadImage(File file, String todoId) async {
// //     final uid = FirebaseAuth.instance.currentUser!.uid;
// //     final ref = FirebaseStorage.instance
// //         .ref()
// //         .child('users/$uid/todos/$todoId/${DateTime.now().millisecondsSinceEpoch}.jpg');
    
// //     final uploadTask = ref.putFile(file);
// //     final snapshot = await uploadTask.whenComplete(() => {});
// //     final downloadUrl = await snapshot.ref.getDownloadURL();
    
// //     debugPrint("Image uploaded successfully: $downloadUrl");
// //     return downloadUrl;
// //   }

// //   void _addTodo() {
// //     if (currentUser == null || userTodos == null) return;

// //     // Local variables for the dialog
// //     File? selectedImage;
// //     final textController = TextEditingController();

// //     showDialog(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (_) {
// //         bool isLocalUploading = false;

// //         return StatefulBuilder(
// //           builder: (context, setStateDialog) => AlertDialog(
// //             title: const Text('Add New Task'),
// //             content: SingleChildScrollView(
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   TextField(
// //                     controller: textController,
// //                     decoration: const InputDecoration(
// //                       hintText: 'Task name',
// //                       border: OutlineInputBorder(),
// //                     ),
// //                   ),
// //                   const SizedBox(height: 16),
                  
// //                   // Image picker button
// //                   ElevatedButton.icon(
// //                     icon: const Icon(Icons.image),
// //                     label: const Text('Pick Image'),
// //                     onPressed: isLocalUploading
// //                         ? null
// //                         : () async {
// //                             final picker = ImagePicker();
// //                             final picked = await picker.pickImage(
// //                               source: ImageSource.gallery,
// //                             );
// //                             if (picked != null) {
// //                               setStateDialog(() {
// //                                 selectedImage = File(picked.path);
// //                               });
// //                             }
// //                           },
// //                   ),
                  
// //                   const SizedBox(height: 10),
                  
// //                   // Image preview
// //                   if (selectedImage != null)
// //                     Column(
// //                       children: [
// //                         const Text(
// //                           "Image selected ✓",
// //                           style: TextStyle(
// //                             color: Colors.green,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 8),
// //                         ClipRRect(
// //                           borderRadius: BorderRadius.circular(8),
// //                           child: Image.file(
// //                             selectedImage!,
// //                             height: 150,
// //                             width: double.infinity,
// //                             fit: BoxFit.cover,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                 ],
// //               ),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: isLocalUploading
// //                     ? null
// //                     : () {
// //                         textController.clear();
// //                         Navigator.pop(context);
// //                       },
// //                 child: const Text('Cancel'),
// //               ),
// //               ElevatedButton(
// //                 onPressed: isLocalUploading
// //                     ? null
// //                     : () async {
// //                         if (textController.text.trim().isEmpty) {
// //                           ScaffoldMessenger.of(context).showSnackBar(
// //                             const SnackBar(
// //                               content: Text('Please enter a task name'),
// //                             ),
// //                           );
// //                           return;
// //                         }

// //                         setStateDialog(() => isLocalUploading = true);

// //                         try {
// //                           final docRef = userTodos!.doc();
// //                           String? imageUrl;

// //                           // Upload image if selected
// //                           if (selectedImage != null) {
// //                             if (!selectedImage!.existsSync()) {
// //                               throw Exception(
// //                                 "Image file not found at path: ${selectedImage!.path}",
// //                               );
// //                             }
                            
// //                             debugPrint("Starting image upload for doc: ${docRef.id}");
// //                             imageUrl = await _uploadImage(selectedImage!, docRef.id);
// //                             debugPrint("Image URL obtained: $imageUrl");
// //                           }

// //                           // Save to Firestore
// //                           await docRef.set({
// //                             'task': textController.text.trim(),
// //                             'completed': false,
// //                             'attachmentUrl': imageUrl ?? '',
// //                             'createdAt': FieldValue.serverTimestamp(),
// //                           });

// //                           debugPrint("Todo saved to Firestore successfully");

// //                           if (context.mounted) {
// //                             Navigator.pop(context);
// //                             ScaffoldMessenger.of(context).showSnackBar(
// //                               const SnackBar(
// //                                 content: Text('Task added successfully!'),
// //                                 backgroundColor: Colors.green,
// //                               ),
// //                             );
// //                           }
// //                         } catch (e) {
// //                           debugPrint("Error adding todo: $e");
// //                           setStateDialog(() => isLocalUploading = false);
                          
// //                           if (context.mounted) {
// //                             showDialog(
// //                               context: context,
// //                               builder: (context) => AlertDialog(
// //                                 icon: const Icon(Icons.error, color: Colors.red),
// //                                 title: const Text('Upload Failed'),
// //                                 content: Text(
// //                                   'Could not add task.\n\nError: $e',
// //                                   style: const TextStyle(fontSize: 14),
// //                                 ),
// //                                 actions: [
// //                                   TextButton(
// //                                     onPressed: () => Navigator.pop(context),
// //                                     child: const Text('OK'),
// //                                   ),
// //                                 ],
// //                               ),
// //                             );
// //                           }
// //                         }
// //                       },
// //                 child: isLocalUploading
// //                     ? const SizedBox(
// //                         width: 20,
// //                         height: 20,
// //                         child: CircularProgressIndicator(
// //                           strokeWidth: 2,
// //                           color: Colors.white,
// //                         ),
// //                       )
// //                     : const Text('Add'),
// //               ),
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     if (currentUser == null) {
// //       return const Scaffold(
// //         body: Center(child: Text("User not logged in")),
// //       );
// //     }

// //     return Scaffold(
// //       backgroundColor: Colors.amber[100],
// //       appBar: AppBar(
// //         title: const Text('TO DO'),
// //         backgroundColor: Colors.amber,
// //         actions: [
// //           IconButton(
// //             icon: const Icon(Icons.logout),
// //             onPressed: () async {
// //               await FirebaseAuth.instance.signOut();
// //             },
// //           ),
// //         ],
// //       ),
// //       floatingActionButton: FloatingActionButton(
// //         onPressed: _addTodo,
// //         backgroundColor: Colors.amber,
// //         child: const Icon(Icons.add),
// //       ),
// //       body: StreamBuilder<QuerySnapshot>(
// //         stream: userTodos?.orderBy('createdAt', descending: true).snapshots(),
// //         builder: (context, snapshot) {
// //           if (snapshot.connectionState == ConnectionState.waiting) {
// //             return const Center(child: CircularProgressIndicator());
// //           }

// //           if (snapshot.hasError) {
// //             return Center(child: Text("Error: ${snapshot.error}"));
// //           }

// //           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
// //             return const Center(child: Text("No tasks yet"));
// //           }

// //           final docs = snapshot.data!.docs;

// //           return ListView.builder(
// //             itemCount: docs.length,
// //             itemBuilder: (_, i) {
// //               final doc = docs[i];
// //               final data = doc.data() as Map<String, dynamic>;

// //               return TodoTitle(
// //                 taskName: data['task'] ?? 'No Title',
// //                 taskCompleted: data['completed'] ?? false,
// //                 attachmentUrl: data['attachmentUrl'],
// //                 onChanged: (_) => userTodos!
// //                     .doc(doc.id)
// //                     .update({'completed': !(data['completed'] ?? false)}),
// //                 onDelete: () => userTodos!.doc(doc.id).delete(),
// //               );
// //             },
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   @override
// //   void dispose() {
// //     _textController.dispose();
// //     super.dispose();
// //   }
// // }
// import 'dart:io';
// import 'dart:async'; // Add this
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'todo_title.dart';

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key});

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   final TextEditingController _textController = TextEditingController();

//   User? get currentUser => FirebaseAuth.instance.currentUser;

//   CollectionReference? get userTodos {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return null;
//     return FirebaseFirestore.instance
//         .collection('users')
//         .doc(user.uid)
//         .collection('todos');
//   }

//   // Future<String> _uploadImage(File file, String todoId) async {
//   //   try {
//   //     final uid = FirebaseAuth.instance.currentUser!.uid;
//   //     debugPrint("Starting upload for user: $uid, todoId: $todoId");
      
//   //     final ref = FirebaseStorage.instance
//   //         .ref()
//   //         .child('users/$uid/todos/$todoId/${DateTime.now().millisecondsSinceEpoch}.jpg');
      
//   //     debugPrint("Storage path: ${ref.fullPath}");
//   //     debugPrint("File size: ${await file.length()} bytes");
      
//   //     final uploadTask = ref.putFile(file);
      
//   //     // Monitor upload progress
//   //     uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
//   //       double progress = snapshot.bytesTransferred / snapshot.totalBytes;
//   //       debugPrint('Upload progress: ${(progress * 100).toStringAsFixed(2)}%');
//   //     });
      
//   //     // Add timeout of 60 seconds
//   //     final snapshot = await uploadTask.timeout(
//   //       const Duration(seconds: 60),
//   //       onTimeout: () {
//   //         throw TimeoutException('Upload timed out after 60 seconds');
//   //       },
//   //     );
      
//   //     final downloadUrl = await snapshot.ref.getDownloadURL();
      
//   //     debugPrint("Image uploaded successfully: $downloadUrl");
//   //     return downloadUrl;
//   //   } catch (e, stackTrace) {
//   //     debugPrint("Upload error: $e");
//   //     debugPrint("Stack trace: $stackTrace");
//   //     rethrow;
//   //   }
//   // }
// Future<String> _uploadImage(File file, String todoId) async {
//   try {
//     final uid = FirebaseAuth.instance.currentUser!.uid;
//     debugPrint("Starting upload for user: $uid, todoId: $todoId");
    
//     final ref = FirebaseStorage.instance
//         .ref()
//         .child('users/$uid/todos/$todoId/${DateTime.now().millisecondsSinceEpoch}.jpg');
    
//     debugPrint("Storage path: ${ref.fullPath}");
//     debugPrint("File size: ${await file.length()} bytes");
    
//     // FIX: Add metadata parameter instead of passing nothing
//     final uploadTask = ref.putFile(
//       file,
//       SettableMetadata(
//         contentType: 'image/jpeg',
//       ),
//     );
    
//     // Monitor upload progress
//     uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
//       double progress = snapshot.bytesTransferred / snapshot.totalBytes;
//       debugPrint('Upload progress: ${(progress * 100).toStringAsFixed(2)}%');
//     });
    
//     // Add timeout of 60 seconds
//     final snapshot = await uploadTask.timeout(
//       const Duration(seconds: 60),
//       onTimeout: () {
//         throw TimeoutException('Upload timed out after 60 seconds');
//       },
//     );
    
//     final downloadUrl = await snapshot.ref.getDownloadURL();
    
//     debugPrint("Image uploaded successfully: $downloadUrl");
//     return downloadUrl;
//   } catch (e, stackTrace) {
//     debugPrint("Upload error: $e");
//     debugPrint("Stack trace: $stackTrace");
//     rethrow;
//   }
// }
//   void _addTodo() {
//     if (currentUser == null || userTodos == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please log in first')),
//       );
//       return;
//     }

//     // Local variables for the dialog
//     File? selectedImage;
//     final textController = TextEditingController();

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) {
//         bool isLocalUploading = false;
//         String uploadStatus = '';

//         return StatefulBuilder(
//           builder: (context, setStateDialog) => AlertDialog(
//             title: const Text('Add New Task'),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextField(
//                     controller: textController,
//                     decoration: const InputDecoration(
//                       hintText: 'Task name',
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
                  
//                   // Image picker button
//                   ElevatedButton.icon(
//                     icon: const Icon(Icons.image),
//                     label: const Text('Pick Image'),
//                     onPressed: isLocalUploading
//                         ? null
//                         : () async {
//                             final picker = ImagePicker();
//                             final picked = await picker.pickImage(
//                               source: ImageSource.gallery,
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 selectedImage = File(picked.path);
//                               });
//                               debugPrint("Image selected: ${picked.path}");
//                             }
//                           },
//                   ),
                  
//                   const SizedBox(height: 10),
                  
//                   // Upload status
//                   if (isLocalUploading && uploadStatus.isNotEmpty)
//                     Padding(
//                       padding: const EdgeInsets.symmetric(vertical: 8.0),
//                       child: Text(
//                         uploadStatus,
//                         style: const TextStyle(fontSize: 12, color: Colors.blue),
//                       ),
//                     ),
                  
//                   // Image preview
//                   if (selectedImage != null)
//                     Column(
//                       children: [
//                         const Text(
//                           "Image selected ✓",
//                           style: TextStyle(
//                             color: Colors.green,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(8),
//                           child: Image.file(
//                             selectedImage!,
//                             height: 150,
//                             width: double.infinity,
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ],
//                     ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: isLocalUploading
//                     ? null
//                     : () {
//                         textController.clear();
//                         Navigator.pop(context);
//                       },
//                 child: const Text('Cancel'),
//               ),
//               ElevatedButton(
//                 onPressed: isLocalUploading
//                     ? null
//                     : () async {
//                         if (textController.text.trim().isEmpty) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             const SnackBar(
//                               content: Text('Please enter a task name'),
//                             ),
//                           );
//                           return;
//                         }

//                         setStateDialog(() {
//                           isLocalUploading = true;
//                           uploadStatus = 'Starting...';
//                         });

//                         try {
//                           debugPrint("=== Starting todo creation ===");
//                           debugPrint("User ID: ${currentUser!.uid}");
                          
//                           final docRef = userTodos!.doc();
//                           debugPrint("Document ID: ${docRef.id}");
                          
//                           String? imageUrl;

//                           // Upload image if selected
//                           if (selectedImage != null) {
//                             setStateDialog(() {
//                               uploadStatus = 'Checking file...';
//                             });
                            
//                             if (!selectedImage!.existsSync()) {
//                               throw Exception(
//                                 "Image file not found at path: ${selectedImage!.path}",
//                               );
//                             }
                            
//                             setStateDialog(() {
//                               uploadStatus = 'Uploading image...';
//                             });
                            
//                             debugPrint("Starting image upload for doc: ${docRef.id}");
//                             imageUrl = await _uploadImage(selectedImage!, docRef.id);
//                             debugPrint("Image URL obtained: $imageUrl");
                            
//                             setStateDialog(() {
//                               uploadStatus = 'Saving to database...';
//                             });
//                           } else {
//                             setStateDialog(() {
//                               uploadStatus = 'Saving task...';
//                             });
//                           }

//                           // Save to Firestore
//                           await docRef.set({
//                             'task': textController.text.trim(),
//                             'completed': false,
//                             'attachmentUrl': imageUrl ?? '',
//                             'createdAt': FieldValue.serverTimestamp(),
//                           });

//                           debugPrint("Todo saved to Firestore successfully");

//                           if (context.mounted) {
//                             Navigator.pop(context);
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text('Task added successfully!'),
//                                 backgroundColor: Colors.green,
//                               ),
//                             );
//                           }
//                         } catch (e, stackTrace) {
//                           debugPrint("=== ERROR adding todo ===");
//                           debugPrint("Error: $e");
//                           debugPrint("Stack trace: $stackTrace");
                          
//                           setStateDialog(() {
//                             isLocalUploading = false;
//                             uploadStatus = '';
//                           });
                          
//                           if (context.mounted) {
//                             showDialog(
//                               context: context,
//                               builder: (context) => AlertDialog(
//                                 icon: const Icon(Icons.error, color: Colors.red),
//                                 title: const Text('Upload Failed'),
//                                 content: SingleChildScrollView(
//                                   child: Column(
//                                     mainAxisSize: MainAxisSize.min,
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       const Text(
//                                         'Could not add task.',
//                                         style: TextStyle(fontWeight: FontWeight.bold),
//                                       ),
//                                       const SizedBox(height: 8),
//                                       Text(
//                                         'Error: $e',
//                                         style: const TextStyle(fontSize: 12),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 actions: [
//                                   TextButton(
//                                     onPressed: () => Navigator.pop(context),
//                                     child: const Text('OK'),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }
//                         }
//                       },
//                 child: isLocalUploading
//                     ? const SizedBox(
//                         width: 20,
//                         height: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : const Text('Add'),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (currentUser == null) {
//       return const Scaffold(
//         body: Center(child: Text("User not logged in")),
//       );
//     }

//     return Scaffold(
//       backgroundColor: Colors.amber[100],
//       appBar: AppBar(
//         title: const Text('TO DO'),
//         backgroundColor: Colors.amber,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () async {
//               await FirebaseAuth.instance.signOut();
//             },
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _addTodo,
//         backgroundColor: Colors.amber,
//         child: const Icon(Icons.add),
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: userTodos?.orderBy('createdAt', descending: true).snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (snapshot.hasError) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.error, color: Colors.red, size: 48),
//                   const SizedBox(height: 16),
//                   Text("Error: ${snapshot.error}"),
//                 ],
//               ),
//             );
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("No tasks yet"));
//           }

//           final docs = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: docs.length,
//             itemBuilder: (_, i) {
//               final doc = docs[i];
//               final data = doc.data() as Map<String, dynamic>;

//               return TodoTitle(
//                 taskName: data['task'] ?? 'No Title',
//                 taskCompleted: data['completed'] ?? false,
//                 attachmentUrl: data['attachmentUrl'],
//                 onChanged: (_) => userTodos!
//                     .doc(doc.id)
//                     .update({'completed': !(data['completed'] ?? false)}),
//                 onDelete: () => userTodos!.doc(doc.id).delete(),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _textController.dispose();
//     super.dispose();
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/auth_controller.dart';
import '../controllers/todo_controller.dart';
import 'todo_title.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  void _addTodo(BuildContext context) {
    File? selectedImage;
    final textController = TextEditingController();
    final todoController = Provider.of<TodoController>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        bool isLocalUploading = false;

        return StatefulBuilder(
          builder: (context, setStateDialog) => AlertDialog(
            title: const Text('Add New Task'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: textController,
                    decoration: const InputDecoration(
                      hintText: 'Task name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.image),
                    label: const Text('Pick Image'),
                    onPressed: isLocalUploading
                        ? null
                        : () async {
                            final picker = ImagePicker();
                            final picked = await picker.pickImage(source: ImageSource.gallery);
                            if (picked != null) {
                              setStateDialog(() {
                                selectedImage = File(picked.path);
                              });
                            }
                          },
                  ),
                  const SizedBox(height: 10),
                  if (selectedImage != null)
                    Column(
                      children: [
                        const Text("Image selected ✓",
                            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(selectedImage!, height: 150, width: double.infinity, fit: BoxFit.cover),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isLocalUploading ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isLocalUploading
                    ? null
                    : () async {
                        if (textController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter a task name')),
                          );
                          return;
                        }

                        setStateDialog(() => isLocalUploading = true);

                        final success = await todoController.addTodo(
                          textController.text.trim(),
                          selectedImage,
                        );

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(success ? 'Task added successfully!' : 'Failed to add task'),
                              backgroundColor: success ? Colors.green : Colors.red,
                            ),
                          );
                        }
                      },
                child: isLocalUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Add'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);
    final todoController = Provider.of<TodoController>(context);

    return Scaffold(
      backgroundColor: Colors.amber[100],
      appBar: AppBar(
        title: const Text('TO DO'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authController.logout();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTodo(context),
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: todoController.todosStream as Stream<QuerySnapshot>?,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No tasks yet"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final doc = docs[i];
              final data = doc.data() as Map<String, dynamic>;

              return TodoTitle(
                taskName: data['task'] ?? 'No Title',
                taskCompleted: data['completed'] ?? false,
                attachmentUrl: data['attachmentUrl'],
                onChanged: (_) => todoController.toggleComplete(doc.id, data['completed'] ?? false),
                onDelete: () => todoController.deleteTodo(doc.id),
              );
            },
          );
        },
      ),
    );
  }
}