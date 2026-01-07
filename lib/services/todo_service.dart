
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/todo_model.dart';

class TodoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference? getUserTodos() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return _firestore.collection('users').doc(user.uid).collection('todos');
  }
  
  Stream<QuerySnapshot>? getTodosStream() {
    return getUserTodos()?.orderBy('createdAt', descending: true).snapshots();
  }

  Future<String?> uploadImage(File file, String todoId) async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final ref = _storage.ref().child(
          'users/$uid/todos/$todoId/${DateTime.now().millisecondsSinceEpoch}.jpg');

      await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      return await ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  Future<bool> addTodo(String task, File? image) async {
    try {
      final todos = getUserTodos();
      if (todos == null) return false;

      final docRef = todos.doc();
      String? imageUrl;

      if (image != null) {
        imageUrl = await uploadImage(image, docRef.id);
      }

      await docRef.set({
        'task': task,
        'completed': false,
        'attachmentUrl': imageUrl ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> toggleComplete(String docId, bool currentStatus) async {
    await getUserTodos()?.doc(docId).update({'completed': !currentStatus});
  }

  Future<void> deleteTodo(String docId) async {
    await getUserTodos()?.doc(docId).delete();
  }
}