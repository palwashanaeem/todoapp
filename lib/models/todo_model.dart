class TodoModel {
  final String id;
  final String task;
  final bool completed;
  final String attachmentUrl;
  final DateTime? createdAt;

  TodoModel({
    required this.id,
    required this.task,
    required this.completed,
    required this.attachmentUrl,
    this.createdAt,
  });

  factory TodoModel.fromFirestore(String id, Map<String, dynamic> data) {
    return TodoModel(
      id: id,
      task: data['task'] ?? '',
      completed: data['completed'] ?? false,
      attachmentUrl: data['attachmentUrl'] ?? '',
      createdAt: data['createdAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'task': task,
      'completed': completed,
      'attachmentUrl': attachmentUrl,
      'createdAt': createdAt,
    };
  }
}