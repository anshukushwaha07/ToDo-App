// class Project {
//   final String id;
//   final String name;
//
//   // Constructor for the Project class.
//   // Both 'id' and 'name' are required to create a project.
//   Project({
//     required this.id,
//     required this.name,
//   });
//
//   // A factory constructor to create a Project from a JSON map.
//   // This is used when loading your list of projects from SharedPreferences.
//   factory Project.fromJson(Map<String, dynamic> json) {
//     return Project(
//       id: json['id'] as String,
//       name: json['name'] as String,
//     );
//   }
//
//   // A method to convert a Project instance to a JSON map.
//   // This is used when saving your list of projects to SharedPreferences.
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//     };
//   }
// }


// lib/data/models/project_model.dart

class Project {
  final String id;
  final String name;
  final int colorValue; // NEW: Property to store the color as an integer

  Project({
    required this.id,
    required this.name,
    required this.colorValue, // NEW: Update constructor to require a color
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int, // NEW: Read the color value from JSON
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue, // NEW: Save the color value to JSON
    };
  }
}