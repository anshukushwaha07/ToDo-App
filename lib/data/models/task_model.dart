import 'dart:convert';

class Task {
  String id;
  String projectId;
  String title;
  String? description;
  bool isDone;
  DateTime? dueDate;
  DateTime? completionDate;
  Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.description,
    this.isDone = false,
    this.dueDate,
    this.completionDate,
  });

  // A factory constructor to create a Task from a JSON map
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      projectId: json['projectId'] as String,
      title: json['title'],
      description: json['description'] as String?,
      isDone: json['isDone'],
      //  Update fromJson to handle the String and parse it back to DateTime
      // We check if the value is null before trying to parse it.
      dueDate: json['dueDate'] == null ? null : DateTime.parse(json['dueDate']),
      completionDate: json['completionDate'] == null
          ? null
          : DateTime.parse(json['completionDate']),
    );
  }

  // A method to convert a Task instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'title': title,
      'description': description,
      'isDone': isDone,
      //  Update toJson to convert the DateTime to a universal string format
      // The '?.' operator ensures this doesn't crash if dueDate is null.
      'dueDate': dueDate?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'completionDate': completionDate?.toIso8601String(),
    };
  }
}