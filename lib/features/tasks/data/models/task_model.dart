import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

class TaskModel {
  const TaskModel({
    required this.title,
    required this.description,
    required this.isPublic,
    this.id,
    this.completed = false,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as int?,
      title: json['title'] as String,
      description: json['description'] as String,
      completed: json['completed'] as bool? ?? false,
      isPublic: json['isPublic'] as bool? ?? false,
    );
  }

  factory TaskModel.fromEntity(Task entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      completed: entity.completed,
      isPublic: entity.isPublic,
    );
  }

  final int? id;
  final String title;
  final String description;
  final bool completed;
  final bool isPublic;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'completed': completed,
      'isPublic': isPublic,
    };
  }

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      description: description,
      completed: completed,
      isPublic: isPublic,
    );
  }
}
