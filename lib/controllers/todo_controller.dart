import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/todo_service.dart';

class TodoController extends ChangeNotifier {
  final TodoService _todoService = TodoService();
  bool isUploading = false;

  /// ✅ Typed stream (VERY IMPORTANT)
  Stream<QuerySnapshot> get todosStream {
    return _todoService.getTodosStream()!;
  }

  Future<bool> addTodo(String task, File? image) async {
    isUploading = true;
    notifyListeners();

    final result = await _todoService.addTodo(task, image);

    isUploading = false;
    notifyListeners();
    return result;
  }

  Future<void> toggleComplete(String docId, bool currentStatus) async {
    await _todoService.toggleComplete(docId, currentStatus);
  }

  Future<void> deleteTodo(String docId) async {
    await _todoService.deleteTodo(docId);
  }
}
