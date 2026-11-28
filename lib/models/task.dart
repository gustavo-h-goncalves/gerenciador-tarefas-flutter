class Task {
  Task({
    required this.title,
    required this.date,
    this.description,
    this.isCompleted = false,
    List<Subtask>? subtasks,
  }) : subtasks = subtasks ?? [];

  final String title;
  final DateTime date;
  final String? description;
  bool isCompleted;
  final List<Subtask> subtasks;
}

class Subtask {
  Subtask({required this.title, this.isCompleted = false});

  final String title;
  bool isCompleted;
}
