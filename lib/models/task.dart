import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 1)
enum TaskPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

@HiveType(typeId: 2)
enum TaskCategory {
  @HiveField(0)
  work,
  @HiveField(1)
  personal,
  @HiveField(2)
  study,
}

@HiveType(typeId: 3)
class Task extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String? notes;

  /// The actual date+time of the task.
  @HiveField(2)
  DateTime dateTime;

  @HiveField(3)
  TaskPriority priority;

  @HiveField(4)
  TaskCategory category;

  @HiveField(5)
  bool completed;

  /// Kept only for backward compatibility with older boxes.
  /// We no longer use notifications, but we don't remove the field to avoid migrations.
  @HiveField(6)
  int? notificationId;

  Task({
    required this.title,
    this.notes,
    required this.dateTime,
    required this.priority,
    required this.category,
    this.completed = false,
    this.notificationId,
  });
}
