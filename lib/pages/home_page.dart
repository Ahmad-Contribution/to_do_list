import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/task.dart';
import 'task_form_page.dart';
import '../utils/app_theme.dart';

class HomePage extends StatefulWidget {
  final void Function(bool isDark) onThemeChanged;
  const HomePage({super.key, required this.onThemeChanged});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Box<Task> _box = Hive.box<Task>('tasks');
  CalendarFormat _format = CalendarFormat.week; // default now = week
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.utc(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To_Do_List'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              final isDark =
                  Theme.of(context).brightness != Brightness.dark;
              widget.onThemeChanged(isDark);
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => TaskFormPage(date: _selectedDay),
          ));
          setState(() {});
        },
        label: const Text('Add Task'),
        icon: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: Card(
              margin: const EdgeInsets.all(12),
              child: TableCalendar<Task>(
                firstDay: DateTime.utc(2010, 1, 1),
                lastDay: DateTime.utc(2050, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _format,

                // ✅ Removed "Month" option (only Week and 2 weeks remain)
                availableCalendarFormats: const {
                  CalendarFormat.week: 'Week',
                  CalendarFormat.twoWeeks: '2 weeks',
                },

                selectedDayPredicate: (day) =>
                    isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = DateTime.utc(
                        selectedDay.year,
                        selectedDay.month,
                        selectedDay.day);
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (f) =>
                    setState(() => _format = f),
                onPageChanged: (fd) => _focusedDay = fd,
                eventLoader: (day) {
                  final d = DateTime.utc(day.year, day.month, day.day);
                  return _box.values.where((t) {
                    final td = DateTime.utc(
                        t.dateTime.year, t.dateTime.month, t.dateTime.day);
                    return td == d;
                  }).toList();
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: ValueListenableBuilder(
              valueListenable: _box.listenable(),
              builder: (context, Box<Task> box, _) {
                final tasks = box.values.where((t) {
                  final td = DateTime.utc(
                      t.dateTime.year, t.dateTime.month, t.dateTime.day);
                  return td == _selectedDay;
                }).toList()
                  ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

                if (tasks.isEmpty) {
                  return const Center(
                      child: Text('No tasks for this date.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, i) {
                    final t = tasks[i];
                    return Dismissible(
                      key: ValueKey(t.key),
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 16),
                        color: Colors.red.withOpacity(0.2),
                        child: const Icon(Icons.delete),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        color: Colors.red.withOpacity(0.2),
                        child: const Icon(Icons.delete),
                      ),
                      confirmDismiss: (_) async {
                        return await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Delete task?'),
                                content: Text(
                                    'Are you sure you want to delete "${t.title}"?'),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Cancel')),
                                  FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Delete')),
                                ],
                              ),
                            ) ??
                            false;
                      },
                      onDismissed: (_) {
                        t.delete();
                      },
                      child: ListTile(
                        leading: Checkbox(
                          value: t.completed,
                          onChanged: (v) {
                            t.completed = v ?? false;
                            t.save();
                          },
                        ),
                        title: Text(
                          t.title,
                          style: t.completed
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough)
                              : null,
                        ),
                        // ✅ Priority text now colored
                        subtitle: Row(
                          children: [
                            Text(DateFormat('hh:mm a')
                                .format(t.dateTime)),
                            const SizedBox(width: 8),
                            Text(_categoryLabel(t.category)),
                            const SizedBox(width: 8),
                            Text(
                              _priorityLabel(t.priority),
                              style: TextStyle(
                                color: _priorityColor(t.priority),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () async {
                            await Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) =>
                                        TaskFormPage(existing: t)));
                            setState(() {});
                          },
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemCount: tasks.length,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Priority label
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

  // ✅ Priority colors applied
  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return AppTheme.low;
      case TaskPriority.medium:
        return AppTheme.medium;
      case TaskPriority.high:
        return AppTheme.high;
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
