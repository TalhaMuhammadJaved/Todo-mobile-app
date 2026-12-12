class Todo {
  String id;
  String title;
  String? description;
  DateTime? dateTime;
  bool isCompleted;

  Todo({
    String? id,
    required this.title,
    this.description,
    this.isCompleted = false,
    DateTime? dateTime,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
       dateTime = dateTime ?? DateTime.now();

  /// Reads a saved todo. Older saves have no `id`, so one is generated
  /// (it is stored the next time the list is saved).
  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as String?,
      title: (map['title'] as String?) ?? '',
      description: map['description'] as String?,
      dateTime: DateTime.tryParse((map['dateTime'] as String?) ?? ''),
      isCompleted: (map['isCompleted'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'dateTime': dateTime?.toIso8601String(),
    'isCompleted': isCompleted,
  };
}
