class Task {
  const Task({
    required this.title,
    required this.description,
    required this.isPublic,
    this.id,
    this.completed = false,
  });

  final int? id;
  final String title;
  final String description;
  final bool completed;
  final bool isPublic;

  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? completed,
    bool? isPublic,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      isPublic: isPublic ?? this.isPublic,
    );
  }
}
