// lib/main.dart

import 'package:flutter/material.dart';

// UPDATED: Import the new home screen
import 'features/project_list/project_list_screen.dart';
import 'services/notification_service.dart';

// This setup for notifications should remain the same.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      // UPDATED: Change the home property to our new screen
      home: const ProjectListScreen(),
    );
  }
}