import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';


class TaskFormPage extends StatefulWidget {
  final Task? existing;
  final DateTime? date;

  const TaskFormPage({super.key, this.existing, this.date});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late DateTime _dateOnly;
  late TimeOfDay _timeOfDay;
  TaskPriority _priority = TaskPriority.medium;
  TaskCategory _category = TaskCategory.work;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final t = widget.existing!;
      _titleCtrl.text = t.title;
      _notesCtrl.text = t.notes ?? '';
      _dateOnly = DateTime(t.dateTime.year, t.dateTime.month, t.dateTime.day);
      _timeOfDay = TimeOfDay(hour: t.dateTime.hour, minute: t.dateTime.minute);
      _priority = t.priority;
      _category = t.category;
    } else {
      final base = widget.date ?? DateTime.now();
      _dateOnly = DateTime(base.year, base.month, base.day);
      _timeOfDay = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(minutes: 5)));
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  DateTime _combine(DateTime d, TimeOfDay t) =>
      DateTime(d.year, d.month, d.day, t.hour, t.minute);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2010),
      lastDate: DateTime(2050),
      initialDate: _dateOnly,
    );
    if (picked != null) {
      setState(() => _dateOnly = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _timeOfDay,
    );
    if (picked != null) {
      setState(() => _timeOfDay = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final box = Hive.box<Task>('tasks');
    final dt = _combine(_dateOnly, _timeOfDay);

    if (widget.existing == null) {
      final t = Task(
        title: _titleCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        dateTime: dt,
        priority: _priority,
        category: _category,
      );
      await box.add(t);
    } else {
      final t = widget.existing!;
      t
        ..title = _titleCtrl.text.trim()
        ..notes = _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim()
        ..dateTime = dt
        ..priority = _priority
        ..category = _category;
      await t.save();
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await widget.existing?.delete();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEE, MMM d, yyyy').format(_dateOnly);
    final timeLabel = _timeOfDay.format(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New Task' : 'Edit Task'),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
              tooltip: 'Delete',
            ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton.icon(
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Task'),
            onPressed: _save,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(dateLabel),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(timeLabel),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<TaskPriority>(
                      initialValue: _priority,
                      items: TaskPriority.values
                          .map((p) => DropdownMenuItem(value: p, child: Text(_priorityLabel(p))))
                          .toList(),
                      onChanged: (v) => setState(() => _priority = v ?? TaskPriority.medium),
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<TaskCategory>(
                      initialValue: _category,
                      items: TaskCategory.values
                          .map((c) => DropdownMenuItem(value: c, child: Text(_categoryLabel(c))))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v ?? TaskCategory.work),
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  String _categoryLabel(TaskCategory c) {
    switch (c) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.study:
        return 'Study';
    }
  }
}
