import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/task.dart';

class FocusScreen extends StatefulWidget {
  final Task task;
  const FocusScreen({super.key, required this.task});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const _choices = [25, 15, 5];
  int _minutes = 25;
  int _remaining = 25 * 60;
  Timer? _timer;

  bool get _running => _timer?.isActive ?? false;
  int get _total => _minutes * 60;

  String get _label {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _start() {
    if (_remaining == 0) _remaining = _total;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 1) {
        _finish();
      } else {
        setState(() => _remaining--);
      }
    });
    setState(() {});
  }

  void _pause() {
    _timer?.cancel();
    setState(() {});
  }

  void _reset() {
    _timer?.cancel();
    setState(() => _remaining = _total);
  }

  void _setMinutes(int minutes) {
    _timer?.cancel();
    setState(() {
      _minutes = minutes;
      _remaining = minutes * 60;
    });
  }

  void _finish() {
    _timer?.cancel();
    setState(() => _remaining = 0);
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Session terminée 🎉'),
        content: Text(
            'Bravo ! Tu as travaillé $_minutes minutes sur « ${widget.task.title} ». '
            'Prends une petite pause.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final started = _remaining < _total && _remaining > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Mode Focus')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                widget.task.title,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Concentre-toi sur cette tâche, sans distraction.',
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 32),
              // Anneau de progression + compte à rebours
              Center(
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: _remaining / _total,
                        strokeWidth: 14,
                        strokeCap: StrokeCap.round,
                        backgroundColor: colors.surfaceContainerHighest,
                      ),
                      Center(
                        child: Text(
                          _label,
                          style: text.displayMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Choix de la durée
              Center(
                child: SegmentedButton<int>(
                  segments: _choices
                      .map((m) => ButtonSegment(value: m, label: Text('$m min')))
                      .toList(),
                  selected: {_minutes},
                  onSelectionChanged:
                      _running ? null : (s) => _setMinutes(s.first),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _running ? _pause : _start,
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(_running
                        ? 'Pause'
                        : (started ? 'Reprendre' : 'Démarrer')),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.replay),
                    label: const Text('Recommencer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
