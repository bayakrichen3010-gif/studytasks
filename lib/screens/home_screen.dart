import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'detail_screen.dart';
import 'stats_screen.dart';
import '../main.dart';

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

  String _query = '';
  Priority? _filter; // null = toutes les priorités

  List<Task> get _visibleTasks {
    return _tasks.where((t) {
      final q = _query.toLowerCase();
      final matchesQuery = t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q);
      final matchesFilter = _filter == null || t.priority == _filter;
      return matchesQuery && matchesFilter;
    }).toList();
  }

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

  Future<void> _confirmDelete(Task task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text(task.title),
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
    if (ok == true) setState(() => _tasks.remove(task));
  }

  Future<void> _editTask(Task task) async {
    final Task? updated = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)),
    );
    if (updated != null) {
      final i = _tasks.indexOf(task);
      if (i != -1) setState(() => _tasks[i] = updated);
    }
  }
  Widget _filterChip(String label, Priority? value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == value,
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _tasks.where((t) => t.done).length;
    final visible = _visibleTasks;
    return Scaffold(
    appBar: AppBar(
        title: Row(
      children: [
        Image.asset(
          'assets/images/logo.png',
          height: 35,
          width: 35,
        ),
        const SizedBox(width: 10),
        const Text('StudyTasks'),
  ],
),
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      actions: [
        IconButton(
          icon: Icon(StudyTasksApp.isDark(context)
              ? Icons.light_mode
              : Icons.dark_mode),
          tooltip: 'Changer de thème',
          onPressed: () => StudyTasksApp.toggleTheme(context),
        ),
        IconButton(
          icon: const Icon(Icons.bar_chart),
          tooltip: 'Statistiques',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StatsScreen(tasks: _tasks),
              ),
            );
          },
        ),
      ],
    ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('$doneCount / ${_tasks.length} terminées',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher une tâche...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _filterChip('Toutes', null),
                _filterChip('Haute', Priority.haute),
                _filterChip('Moyenne', Priority.moyenne),
                _filterChip('Basse', Priority.basse),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text(
                'Appui simple : détail • Double appui : terminer\n'
                'Appui long ou balayage : supprimer',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12)),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('Aucune tâche trouvée'))
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final task = visible[i];
                      return Dismissible(
                        key: ObjectKey(task),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child:
                              const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) =>
                            setState(() => _tasks.remove(task)),
                        child: TaskCard(
                          task: task,
                          onTap: () => _openDetail(task),
                          onDoubleTap: () =>
                              setState(() => task.done = !task.done),
                          onLongPress: () => _confirmDelete(task), onEdit: () => _editTask(task),
                          onChecked: (v) =>
                              setState(() => task.done = v ?? false),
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

