//
// import 'package:flutter/material.dart';
// import 'package:uuid/uuid.dart';
// import 'package:intl/intl.dart';
//
// import '../../data/models/project_model.dart';
// import '../../data/models/task_model.dart';
// import '../../services/notification_service.dart'; // NEW: Import the notification service
//
// typedef TasksUpdatedCallback = void Function(List<Task> updatedTasks);
//
// class TodoListScreen extends StatefulWidget {
//   final Project project;
//   final List<Task> allTasks;
//   final TasksUpdatedCallback onTasksUpdated;
//
//   const TodoListScreen({
//     super.key,
//     required this.project,
//     required this.allTasks,
//     required this.onTasksUpdated,
//   });
//
//   @override
//   State<TodoListScreen> createState() => _TodoListScreenState();
// }
//
// class _TodoListScreenState extends State<TodoListScreen> {
//   late List<Task> _tasks;
//   late List<Task> _filteredTasks;
//
//   // NEW: Add controllers and notification service instance
//   final _taskController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final _notificationService = NotificationService();
//   final Uuid _uuid = const Uuid();
//
//   @override
//   void initState() {
//     super.initState();
//     _tasks = widget.allTasks;
//     _filterTasks();
//   }
//
//   // Clean up controllers when the widget is removed
//   @override
//   void dispose() {
//     _taskController.dispose();
//     _descriptionController.dispose();
//     super.dispose();
//   }
//
//   void _filterTasks() {
//     setState(() {
//       _filteredTasks = _tasks.where((task) => task.projectId == widget.project.id).toList();
//     });
//   }
//
//   // UPDATED: _addTask now accepts description and handles notifications
//   void _addTask(String title, String? description, DateTime? dueDate, bool isReminderEnabled) {
//     if (title.isNotEmpty) {
//       final newTask = Task(
//         id: _uuid.v4(),
//         title: title,
//         description: description,
//         dueDate: dueDate,
//         projectId: widget.project.id,
//       );
//       setState(() {
//         _tasks.add(newTask);
//         _filterTasks();
//       });
//
//       if (isReminderEnabled) {
//         _notificationService.scheduleNotification(newTask);
//       }
//
//       widget.onTasksUpdated(_tasks);
//     }
//   }
//
//   // UPDATED: _editTask now accepts description and handles notifications
//   void _editTask(Task task, String newTitle, String? newDescription, DateTime? newDueDate, bool isReminderEnabled) {
//     setState(() {
//       task.title = newTitle;
//       task.description = newDescription;
//       task.dueDate = newDueDate;
//     });
//
//     // Always cancel the old one and schedule a new one if needed
//     _notificationService.cancelNotification(task.id);
//     if (isReminderEnabled) {
//       _notificationService.scheduleNotification(task);
//     }
//
//     widget.onTasksUpdated(_tasks);
//   }
//
//   void _toggleTaskStatus(Task task) {
//     setState(() {
//       task.isDone = !task.isDone;
//       task.completionDate = task.isDone ? DateTime.now() : null;
//     });
//
//     if (task.isDone) {
//       _notificationService.cancelNotification(task.id);
//     } else {
//       _notificationService.scheduleNotification(task);
//     }
//
//     widget.onTasksUpdated(_tasks);
//   }
//
//   void _deleteTask(String id) {
//     setState(() {
//       _tasks.removeWhere((task) => task.id == id);
//       _filterTasks();
//     });
//     _notificationService.cancelNotification(id);
//     widget.onTasksUpdated(_tasks);
//   }
//
//   // FULLY REPLACED: This is the new, enhanced dialog method
//   void _showTaskDialog({Task? task}) {
//     _taskController.text = task?.title ?? '';
//     _descriptionController.text = task?.description ?? '';
//     DateTime? selectedDueDate = task?.dueDate;
//     bool isReminderEnabled = task?.dueDate != null;
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text(task == null ? 'New Task' : 'Edit Task'),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text("SET A DAY", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: OutlinedButton(
//                             child: const Text("Today"),
//                             onPressed: () => setDialogState(() => selectedDueDate = DateTime.now()),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: OutlinedButton(
//                             child: const Text("Tomorrow"),
//                             onPressed: () => setDialogState(() => selectedDueDate = DateTime.now().add(const Duration(days: 1))),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.access_time),
//                           tooltip: 'Set Time',
//                           onPressed: () async {
//                             final TimeOfDay? pickedTime = await showTimePicker(
//                               context: context,
//                               initialTime: TimeOfDay.fromDateTime(selectedDueDate ?? DateTime.now()),
//                             );
//                             if (pickedTime != null) {
//                               setDialogState(() {
//                                 final date = selectedDueDate ?? DateTime.now();
//                                 selectedDueDate = DateTime(date.year, date.month, date.day, pickedTime.hour, pickedTime.minute);
//                               });
//                             }
//                           },
//                         ),
//                         IconButton(
//                           icon: Icon(
//                             isReminderEnabled ? Icons.notifications_active : Icons.notifications_off,
//                             color: isReminderEnabled ? Theme.of(context).primaryColor : Colors.grey,
//                           ),
//                           tooltip: 'Toggle Reminder',
//                           onPressed: () => setDialogState(() => isReminderEnabled = !isReminderEnabled),
//                         ),
//                         const Spacer(),
//                         if (selectedDueDate != null)
//                           TextButton(
//                             child: Text(DateFormat.yMd().format(selectedDueDate!)),
//                             onPressed: () async {
//                               final DateTime? pickedDate = await showDatePicker(
//                                 context: context,
//                                 initialDate: selectedDueDate ?? DateTime.now(),
//                                 firstDate: DateTime.now(),
//                                 lastDate: DateTime(2101),
//                               );
//                               if (pickedDate != null) {
//                                 setDialogState(() {
//                                   selectedDueDate = DateTime(
//                                     pickedDate.year, pickedDate.month, pickedDate.day,
//                                     selectedDueDate?.hour ?? 0,
//                                     selectedDueDate?.minute ?? 0,
//                                   );
//                                 });
//                               }
//                             },
//                           )
//                       ],
//                     ),
//                     const Divider(),
//                     TextField(
//                       controller: _taskController,
//                       autofocus: true,
//                       decoration: const InputDecoration(labelText: 'Title', border: InputBorder.none, hintText: "e.g., Buy groceries"),
//                     ),
//                     TextField(
//                       controller: _descriptionController,
//                       decoration: const InputDecoration(labelText: 'Description', border: InputBorder.none, hintText: "e.g., Milk, bread, eggs"),
//                       maxLines: 3,
//                       minLines: 1,
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.of(context).pop(),
//                   child: const Text('Cancel'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     final title = _taskController.text;
//                     final description = _descriptionController.text;
//
//                     if (title.isNotEmpty) {
//                       if (task == null) {
//                         _addTask(title, description, selectedDueDate, isReminderEnabled);
//                       } else {
//                         _editTask(task, title, description, selectedDueDate, isReminderEnabled);
//                       }
//                       Navigator.of(context).pop();
//                     }
//                   },
//                   child: const Text('Save Task'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   // The main build method remains the same
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.project.name),
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//       ),
//       body: _filteredTasks.isEmpty
//           ? const Center(
//           child: Text("No tasks yet. Add one!", style: TextStyle(fontSize: 18, color: Colors.grey))
//       )
//           : ListView.builder(
//         itemCount: _filteredTasks.length,
//         itemBuilder: (context, index) {
//           final task = _filteredTasks[index];
//           return Card(
//             margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//             child: ListTile(
//               leading: Checkbox(
//                 value: task.isDone,
//                 onChanged: (bool? value) => _toggleTaskStatus(task),
//               ),
//               title: Text(task.title),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (task.description != null && task.description!.isNotEmpty)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
//                       child: Text(task.description!),
//                     ),
//                   if (task.dueDate != null)
//                     Text(
//                       DateFormat.yMd().add_jm().format(task.dueDate!),
//                       style: TextStyle(
//                         color: !task.isDone &&
//                             task.dueDate!.isBefore(DateTime.now())
//                             ? Colors.red
//                             : Colors.grey[600],
//                       ),
//                     ),
//                 ],
//               ),
//               trailing: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: Colors.blue),
//                     onPressed: () => _showTaskDialog(task: task),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.delete, color: Colors.red),
//                     onPressed: () => _deleteTask(task.id),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () => _showTaskDialog(),
//         tooltip: 'Add Task',
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }



// lib/features/todo_list/todo_list_screen.dart

import 'package:flutter/material.dart';
import 'package:to_do/data/models/project_model.dart';
import 'package:to_do/data/models/task_model.dart';
import 'package:to_do/services/notification_service.dart';
import 'package:intl/intl.dart';

import '../task_list/add_task_screen.dart'; // Import the new full screen

// This is a callback function that allows this screen to send the
// updated task list back to the home screen.
typedef TasksUpdatedCallback = void Function(List<Task> updatedTasks);

class TodoListScreen extends StatefulWidget {
  final Project project;
  final List<Task> allTasks;
  final List<Project> allProjects;

  final TasksUpdatedCallback onTasksUpdated;

  const TodoListScreen({
    super.key,
    required this.project,
    required this.allTasks,
    required this.allProjects,
    required this.onTasksUpdated,
  });

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  late List<Task> _tasks;
  late List<Task> _filteredTasks;
  final _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    // When the screen loads, copy the master task list from the widget
    // into our local state variable.
    _tasks = widget.allTasks;
    _filterTasks();
  }

  // Filters the master list to show only tasks for the current project
  void _filterTasks() {
    setState(() {
      _filteredTasks = _tasks.where((task) => task.projectId == widget.project.id).toList();
    });
  }

  // --- Core Logic Methods ---

  // This method now takes a complete Task object from the AddTaskScreen
  void _addTask(Task newTask) {
    setState(() {
      _tasks.add(newTask);
      _filterTasks();
    });
    // We schedule the notification here after the task is created
    _notificationService.scheduleNotification(newTask);
    // Use the callback to send the updated master list back to the home screen
    widget.onTasksUpdated(_tasks);
  }

  void _toggleTaskStatus(Task task) {
    setState(() {
      task.isDone = !task.isDone;
      task.completionDate = task.isDone ? DateTime.now() : null;
    });

    // Cancel notification if done, or re-schedule if undone
    if (task.isDone) {
      _notificationService.cancelNotification(task.id);
    } else {
      _notificationService.scheduleNotification(task);
    }

    widget.onTasksUpdated(_tasks);
  }

  void _deleteTask(String id) {
    // We must cancel the notification before removing the task
    _notificationService.cancelNotification(id);
    setState(() {
      _tasks.removeWhere((task) => task.id == id);
      _filterTasks();
    });
    widget.onTasksUpdated(_tasks);
  }

  // --- Navigation to the AddTaskScreen ---

  // This method replaces the old _showTaskDialog
  void _navigateAndAddTask() async {
    // Navigate to the new screen and wait for a result.
    // The result will be the new Task object, or null if the user cancels.
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true, // Makes the screen slide up
        builder: (context) => AddTaskScreen(
          allProjects: widget.allProjects,
          initialProjectId: widget.project.id,
        ),
      ),
    );

    // If the user created a task and we got a result back, add it to the list.
    if (result != null) {
      _addTask(result);
    }
  }

  // --- Main Build Method ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _filteredTasks.isEmpty
          ? const Center(child: Text("No tasks yet. Add one!", style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
        padding: const EdgeInsets.only(bottom: 80.0),
        itemCount: _filteredTasks.length,
        itemBuilder: (context, index) {
          final task = _filteredTasks[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: Checkbox(
                value: task.isDone,
                onChanged: (bool? value) => _toggleTaskStatus(task),
              ),
              title: Text(task.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.description != null && task.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
                      child: Text(task.description!),
                    ),
                  if (task.dueDate != null)
                    Text(
                      DateFormat.yMd().add_jm().format(task.dueDate!),
                      style: TextStyle(color: !task.isDone && task.dueDate!.isBefore(DateTime.now()) ? Colors.red : Colors.grey[600]),
                    ),
                ],
              ),
              // We can add an edit button back later
              // trailing: IconButton(
              //   icon: const Icon(Icons.edit, color: Colors.blue),
              //   onPressed: () { /* Navigate to an Edit Screen */ },
              // ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateAndAddTask, // Calls the new navigation method
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
    );
  }
}