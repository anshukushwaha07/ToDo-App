// // lib/features/project_list/project_list_screen.dart
//
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:uuid/uuid.dart';
// import 'dart:convert';
//
// import '../../data/models/project_model.dart';
// import '../../data/models/task_model.dart';
// import '../todo_list/todo_list_screen.dart';
//
// class ProjectListScreen extends StatefulWidget {
//   const ProjectListScreen({super.key});
//
//   @override
//   State<ProjectListScreen> createState() => _ProjectListScreenState();
// }
//
// class _ProjectListScreenState extends State<ProjectListScreen> {
//   List<Project> _projects = [];
//   List<Task> _tasks = [];
//
//   final _projectController = TextEditingController();
//   final Uuid _uuid = const Uuid();
//
//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }
//
//   // --- Data Persistence logic remains the same ---
//   Future<void> _loadData() async {
//     final prefs = await SharedPreferences.getInstance();
//     final String? projectsString = prefs.getString('projects');
//     if (projectsString != null) {
//       _projects = (jsonDecode(projectsString) as List)
//           .map((json) => Project.fromJson(json))
//           .toList();
//     }
//     final String? tasksString = prefs.getString('tasks');
//     if (tasksString != null) {
//       _tasks = (jsonDecode(tasksString) as List)
//           .map((json) => Task.fromJson(json))
//           .toList();
//     }
//     setState(() {});
//   }
//
//   Future<void> _saveProjects() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('projects', jsonEncode(_projects.map((p) => p.toJson()).toList()));
//   }
//
//   Future<void> _saveTasks() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('tasks', jsonEncode(_tasks.map((t) => t.toJson()).toList()));
//   }
//
//   // --- UPDATED: Core Logic for adding a project now includes color ---
//   void _addProject() {
//     if (_projectController.text.isNotEmpty) {
//       // Pick a random color from Flutter's primary color palette
//       final randomColor = Colors.primaries[Random().nextInt(Colors.primaries.length)];
//
//       final newProject = Project(
//         id: _uuid.v4(),
//         name: _projectController.text,
//         colorValue: randomColor.value, // Pass the integer value of the color
//       );
//
//       setState(() {
//         _projects.add(newProject);
//       });
//       _projectController.clear();
//       _saveProjects();
//       Navigator.of(context).pop();
//     }
//   }
//
//   // The dialog method remains the same
//   void _showAddProjectDialog() {
//     _projectController.clear();
//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: const Text('New Project List'),
//           content: TextField(
//             controller: _projectController,
//             autofocus: true,
//             decoration: const InputDecoration(labelText: 'Project Name'),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: _addProject,
//               child: const Text('Create'),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   // Navigation and data refresh logic remains the same
//   void _navigateToProject(Project project) async {
//     await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => TodoListScreen(
//           project: project,
//           allTasks: _tasks,
//           onTasksUpdated: (updatedTasks) {
//             setState(() {
//               _tasks = updatedTasks;
//             });
//             _saveTasks();
//           },
//         ),
//       ),
//     );
//     setState(() {});
//   }
//
//   // --- Main Build Method ---
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Your Projects'),
//       ),
//       body: _projects.isEmpty
//           ? Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(Icons.list_alt_rounded, size: 80, color: Colors.grey),
//               const SizedBox(height: 16),
//               const Text(
//                 "No projects yet.",
//                 style: TextStyle(fontSize: 22),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 "Tap the '+' button to create your first project list.",
//                 style: TextStyle(fontSize: 16, color: Colors.grey[600]),
//               ),
//             ],
//           ))
//           : ListView.builder(
//         padding: const EdgeInsets.all(16.0),
//         itemCount: _projects.length,
//         itemBuilder: (context, index) {
//           final project = _projects[index];
//           final projectTasks = _tasks.where((task) => task.projectId == project.id).toList();
//           final completedCount = projectTasks.where((task) => task.isDone).length;
//           final totalCount = projectTasks.length;
//
//           // --- NEW: Gradient Card UI ---
//           // First, convert the stored integer back into a Color object
//           final projectColor = Color(project.colorValue);
//
//           return Card(
//             elevation: 6.0,
//             margin: const EdgeInsets.symmetric(vertical: 10.0),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16.0),
//             ),
//             // ClipRRect ensures the gradient respects the rounded corners
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(16.0),
//               child: Container(
//                 // The decoration is where the magic happens
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       projectColor.withOpacity(0.8),
//                       Color.lerp(projectColor, Colors.black, 0.4)!
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                 ),
//                 child: InkWell(
//                   onTap: () => _navigateToProject(project),
//                   child: Padding(
//                     padding: const EdgeInsets.all(24.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           project.name,
//                           style: const TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white, // White text for contrast
//                             shadows: [Shadow(blurRadius: 2.0, color: Colors.black26)],
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         if (totalCount > 0)
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: LinearProgressIndicator(
//                                   value: completedCount / totalCount,
//                                   minHeight: 8,
//                                   borderRadius: BorderRadius.circular(5),
//                                   backgroundColor: Colors.white.withOpacity(0.3),
//                                   valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Text(
//                                 '$completedCount/$totalCount',
//                                 style: const TextStyle(
//                                     fontWeight: FontWeight.bold, color: Colors.white),
//                               ),
//                             ],
//                           )
//                         else
//                           const Text(
//                             'No tasks in this project yet.',
//                             style: TextStyle(color: Colors.white70),
//                           ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _showAddProjectDialog,
//         tooltip: 'Add Project',
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }


// lib/features/project_list/project_list_screen.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';

import '../../data/models/project_model.dart';
import '../../data/models/task_model.dart';
import '../todo_list/todo_list_screen.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  List<Project> _projects = [];
  List<Task> _tasks = [];

  final _projectController = TextEditingController();
  final Uuid _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _projectController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? projectsString = prefs.getString('projects');
    if (projectsString != null) {
      _projects = (jsonDecode(projectsString) as List)
          .map((json) => Project.fromJson(json))
          .toList();
    }
    final String? tasksString = prefs.getString('tasks');
    if (tasksString != null) {
      _tasks = (jsonDecode(tasksString) as List)
          .map((json) => Task.fromJson(json))
          .toList();
    }
    setState(() {});
  }

  Future<void> _saveProjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('projects', jsonEncode(_projects.map((p) => p.toJson()).toList()));
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', jsonEncode(_tasks.map((t) => t.toJson()).toList()));
  }

  void _addProject() {
    if (_projectController.text.isNotEmpty) {
      final randomColor = Colors.primaries[Random().nextInt(Colors.primaries.length)];
      final newProject = Project(
        id: _uuid.v4(),
        name: _projectController.text,
        colorValue: randomColor.value,
      );
      setState(() {
        _projects.add(newProject);
      });
      _projectController.clear();
      _saveProjects();
      Navigator.of(context).pop();
    }
  }

  void _showAddProjectDialog() {
    _projectController.clear();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New Project List'),
          content: TextField(
            controller: _projectController,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Project Name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _addProject,
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _navigateToProject(Project project) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TodoListScreen(
          project: project,
          allTasks: _tasks,
          allProjects: _projects,
          onTasksUpdated: (updatedTasks) {
            setState(() {
              _tasks = updatedTasks;
            });
            _saveTasks();
          },
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Projects'),
      ),
      body: _projects.isEmpty
          ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.list_alt_rounded, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                "No projects yet.",
                style: TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                "Tap the '+' button to create your first project list.",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ))
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _projects.length,
        itemBuilder: (context, index) {
          final project = _projects[index];
          final projectTasks = _tasks.where((task) => task.projectId == project.id).toList();
          final completedCount = projectTasks.where((task) => task.isDone).length;
          final totalCount = projectTasks.length;
          final projectColor = Color(project.colorValue);

          return Card(
            elevation: 6.0,
            margin: const EdgeInsets.symmetric(vertical: 10.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [projectColor.withOpacity(0.8), Color.lerp(projectColor, Colors.black, 0.4)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: InkWell(
                  onTap: () => _navigateToProject(project),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [Shadow(blurRadius: 2.0, color: Colors.black26)],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (totalCount > 0)
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: completedCount / totalCount,
                                  minHeight: 8,
                                  borderRadius: BorderRadius.circular(5),
                                  backgroundColor: Colors.white.withOpacity(0.3),
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '$completedCount/$totalCount',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          )
                        else
                          const Text('No tasks in this project yet.', style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProjectDialog,
        tooltip: 'Add Project',
        child: const Icon(Icons.add),
      ),
    );
  }
}