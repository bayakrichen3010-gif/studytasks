import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;
  final VoidCallback onEdit;
  final ValueChanged<bool?> onChecked;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onEdit,
    required this.onChecked,
  });

  Color get _color {
    switch (task.priority) {
      case Priority.haute:
        return Colors.red;
      case Priority.moyenne:
        return Colors.orange;
      case Priority.basse:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Container(width: 6, height: 50, color: _color),
              Checkbox(value: task.done, onChanged: onChecked),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        decoration:
                            task.done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      task.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Text(task.priority.name.toUpperCase(),
                  style: TextStyle(color: _color, fontSize: 11)),
              IconButton(
                icon: const Icon(Icons.edit, size: 20),
                tooltip: 'Modifier',
                onPressed: onEdit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
