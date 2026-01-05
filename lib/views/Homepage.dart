import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/auth_controller.dart';
import '../controllers/todo_controller.dart';
import 'profile_page.dart';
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
                            final picked = await picker.pickImage(
                                source: ImageSource.gallery);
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
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(selectedImage!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed:
                    isLocalUploading ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isLocalUploading
                    ? null
                    : () async {
                        if (textController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Please enter a task name')),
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
                              content: Text(success
                                  ? 'Task added successfully!'
                                  : 'Failed to add task'),
                              backgroundColor:
                                  success ? Colors.green : Colors.red,
                            ),
                          );
                        }
                      },
                child: isLocalUploading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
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
      // appBar: AppBar(
      //   title: const Text('TO DO'),
      //   backgroundColor: Colors.amber,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.logout),
      //       onPressed: () async {
      //         await authController.logout();
      //       },
      //     ),
      //   ],
      // ),
      appBar: AppBar(
        title: const Text('TO DO'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()),
              );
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
                onChanged: (_) => todoController.toggleComplete(
                    doc.id, data['completed'] ?? false),
                onDelete: () => todoController.deleteTodo(doc.id),
              );
            },
          );
        },
      ),
    );
  }
}
