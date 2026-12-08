import 'package:flutter/material.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? task; // null = nouvelle tâche, sinon modification

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _linkCtrl;
  late Priority _priority;
  late bool _done;
  String? _error;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _linkCtrl = TextEditingController(text: t?.link ?? '');
    _priority = t?.priority ?? Priority.moyenne;
    _done = t?.done ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Le titre est obligatoire');
      return;
    }
    Navigator.pop(
      context,
      Task(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        priority: _priority,
        link: _linkCtrl.text.trim(),
        done: _done,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la tâche' : 'Nouvelle tâche'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: 'Titre',
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Description', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _linkCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                  labelText: 'Lien (optionnel)',
                  hintText: 'https://...',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            const Text('Priorité',
                style: TextStyle(fontWeight: FontWeight.bold)),
RadioGroup<Priority>(
  groupValue: _priority,
  onChanged: (Priority? value) {
    if (value != null) {
      setState(() {
        _priority = value;
      });
    }
  },
  child: Column(
    children: Priority.values.map(
      (p) => RadioListTile<Priority>(
        title: Text(p.name),
        value: p,
      ),
    ).toList(),
  ),
),
            CheckboxListTile(
              title: const Text('Déjà terminée'),
              value: _done,
              onChanged: (v) => setState(() => _done = v ?? false),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler')),
                const SizedBox(width: 8),
                ElevatedButton(
                    onPressed: _save, child: const Text('Enregistrer')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
