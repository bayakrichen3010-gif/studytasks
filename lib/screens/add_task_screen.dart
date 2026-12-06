import 'package:flutter/material.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  Priority _priority = Priority.moyenne;
  bool _done = false;
  String? _error;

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
      appBar: AppBar(title: const Text('Nouvelle tâche')),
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
            ...Priority.values.map(
              (p) => RadioListTile<Priority>(
                title: Text(p.name),
                value: p,
                groupValue: _priority,
                onChanged: (v) => setState(() => _priority = v!),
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
