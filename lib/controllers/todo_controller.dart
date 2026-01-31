

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/todo_service.dart';
import '../services/connectivity_service.dart';

class TodoController extends ChangeNotifier {
  final TodoService _todoService = TodoService();
  final ConnectivityService _connectivityService;
  
  bool isUploading = false;
  bool isLoading = true;

  TodoController(this._connectivityService) {
    _initializeLoading();
  }

  void _initializeLoading() async {
    // Simulate initial loading for skeleton effect
    await Future.delayed(const Duration(milliseconds: 800));
    isLoading = false;
    notifyListeners();
  }

  Stream<QuerySnapshot> get todosStream {
    return _todoService.getTodosStream() ?? const Stream.empty();
  }

  Future<bool> addTodo(String task, File? image, BuildContext context) async {
    // Check connectivity first
    if (!await _connectivityService.checkConnectivity()) {
      if (context.mounted) {
        _connectivityService.showNoInternetSnackBar(context);
      }
      return false;
    }

    isUploading = true;
    notifyListeners();

    final result = await _todoService.addTodo(task, image);

    isUploading = false;
    notifyListeners();
    return result;
  }

  Future<void> toggleComplete(String docId, bool currentStatus, BuildContext context) async {
    // Check connectivity first
    if (!await _connectivityService.checkConnectivity()) {
      if (context.mounted) {
        _connectivityService.showNoInternetSnackBar(context);
      }
      return;
    }

    await _todoService.toggleComplete(docId, currentStatus);
  }

  Future<void> deleteTodo(String docId, BuildContext context) async {
    // Check connectivity first
    if (!await _connectivityService.checkConnectivity()) {
      if (context.mounted) {
        _connectivityService.showNoInternetSnackBar(context);
      }
      return;
    }

    await _todoService.deleteTodo(docId);
  }
}