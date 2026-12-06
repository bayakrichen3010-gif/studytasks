enum Priority { basse, moyenne, haute }

class Task {
  final String title;
  final String description;
  final Priority priority;
  final String link;
  bool done;

  Task({
    required this.title,
    required this.description,
    required this.priority,
    this.link = '',
    this.done = false,
  });
}
