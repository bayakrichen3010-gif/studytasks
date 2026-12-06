import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> _tasks = [
    Task(
      title: 'Réviser Flutter',
      description: 'Widgets, navigation et gestion d\'état',
      priority: Priority.haute,
      link: 'https://docs.flutter.dev',
    ),
    Task(
      title: 'Rapport IA',
      description: 'Documenter 3 cas d\'utilisation',
      priority: Priority.moyenne,
    ),
  ];

  Future<void> _addTask() async {
    final Task? newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (newTask != null) setState(() => _tasks.add(newTask));
  }

  void _openDetail(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(task: task)),
    );
  }

  Future<void> _confirmDelete(int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text(_tasks[index].title),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true) setState(() => _tasks.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _tasks.where((t) => t.done).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyTasks'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('$doneCount / ${_tasks.length} terminées',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          const Text(
              'Appui simple : détail • Double appui : terminer\n'
              'Appui long ou balayage : supprimer',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12)),
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, i) {
                final task = _tasks[i];
                return Dismissible(
                  key: ObjectKey(task),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => setState(() => _tasks.removeAt(i)),
                  child: TaskCard(
                    task: task,
                    onTap: () => _openDetail(task),
                    onDoubleTap: () => setState(() => task.done = !task.done),
                    onLongPress: () => _confirmDelete(i),
                    onChecked: (v) => setState(() => task.done = v ?? false),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTask,
        tooltip: 'Ajouter',
        child: const Icon(Icons.add),
      ),
    );
  }
}