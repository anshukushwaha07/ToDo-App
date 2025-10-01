// lib/features/task_list/add_task_screen.dart

import 'package:flutter/material.dart';
import 'package:to_do/data/models/project_model.dart';
import 'package:to_do/data/models/task_model.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class AddTaskScreen extends StatefulWidget {
  final List<Project> allProjects;
  final String initialProjectId;

  const AddTaskScreen({
    super.key,
    required this.allProjects,
    required this.initialProjectId,
  });

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final Uuid _uuid = const Uuid();

  // State for the form
  late String _selectedProjectId;
  DateTime? _selectedDueDate;
  bool _isReminderEnabled = false;

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialProjectId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _createTask() {
    if (_titleController.text.isEmpty) {
      // Maybe show a snackbar error
      return;
    }

    // Package up all the data into a new Task object
    final newTask = Task(
      id: _uuid.v4(),
      projectId: _selectedProjectId,
      title: _titleController.text,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      dueDate: _selectedDueDate,
      isDone: false,
    );

    // Use Navigator.pop to send the new task object back to the previous screen
    Navigator.pop(context, newTask);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('New Task', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Date Shortcuts ---
            Row(
              children: [
                FilterChip(
                  label: const Text('Today'),
                  selected: _isToday(),
                  onSelected: (selected) {
                    setState(() {
                      _selectedDueDate = DateTime.now();
                    });
                  },
                ),
                const SizedBox(width: 12),
                FilterChip(
                  label: const Text('Tomorrow'),
                  selected: _isTomorrow(),
                  onSelected: (selected) {
                    setState(() {
                      _selectedDueDate = DateTime.now().add(const Duration(days: 1));
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            // --- Time and Reminder Icons ---
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.access_time_outlined),
                  onPressed: _pickTime,
                ),
                IconButton(
                  icon: Icon(
                    _isReminderEnabled ? Icons.notifications_active : Icons.notifications_off_outlined,
                    color: _isReminderEnabled ? Theme.of(context).primaryColor : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _isReminderEnabled = !_isReminderEnabled;
                    });
                  },
                ),
                if (_selectedDueDate != null)
                  Text(DateFormat.yMMMd().add_jm().format(_selectedDueDate!))
              ],
            ),

            const SizedBox(height: 24),

            // --- Project Selector ---
            Text('PROJECTS', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey)),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: widget.allProjects.map((project) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(project.name),
                      selected: _selectedProjectId == project.id,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedProjectId = project.id;
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // --- Title and Description ---
            Text('TITLE', style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey)),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: "Purchase travel insurance",
                border: UnderlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: "Description (optional)",
                border: UnderlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      // --- Create Button ---
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          onPressed: _createTask,
          child: const Text('Create', style: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }

  // --- Helper Methods for UI ---
  bool _isToday() {
    if (_selectedDueDate == null) return false;
    final now = DateTime.now();
    return _selectedDueDate!.year == now.year &&
        _selectedDueDate!.month == now.month &&
        _selectedDueDate!.day == now.day;
  }

  bool _isTomorrow() {
    if (_selectedDueDate == null) return false;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return _selectedDueDate!.year == tomorrow.year &&
        _selectedDueDate!.month == tomorrow.month &&
        _selectedDueDate!.day == tomorrow.day;
  }

  Future<void> _pickTime() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDueDate ?? DateTime.now()),
    );
    if (pickedTime != null) {
      setState(() {
        final date = _selectedDueDate ?? DateTime.now();
        _selectedDueDate = DateTime(date.year, date.month, date.day, pickedTime.hour, pickedTime.minute);
      });
    }
  }
}