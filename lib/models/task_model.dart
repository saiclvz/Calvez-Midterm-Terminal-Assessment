class Task {
  final int? id;
  final String title;
  final String description;
  final bool isSynced;
  final String userId;

  Task({
    this.id,
    required this.title,
    required this.description,
    this.isSynced = false,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isSynced': isSynced ? 1 : 0,
      'userId': userId,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isSynced: map['isSynced'] == 1,
      userId: map['userId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'userId': userId,
      'syncedAt': DateTime.now().toIso8601String(),
    };
  }
}