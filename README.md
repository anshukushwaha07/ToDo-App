# To-Do App - A Modern Task Manager in Flutter  

This is a comprehensive to-do list application built with **Flutter**. It's designed to help users organize their tasks not just in a single list, but within categorized projects, providing a clean, modern, and efficient user experience. The project serves as a practical example of building a full-featured mobile app, covering **data persistence**, **state management**, **local notifications**, and a **polished user interface**.

---

## ✨ Features  

- **Project-Based Organization**: Create separate project lists (e.g., "Work," "Shopping," "Holiday Prep") to keep your tasks neatly organized.  
- **Task Management**: Full CRUD (Create, Read, Update, Delete) functionality for tasks within each project.  
- **Due Dates & Times**: Assign specific deadlines to your tasks with an intuitive date and time picker.  
- **Smart Date Shortcuts**: Quickly set a task's due date to "Today" or "Tomorrow" with a single tap.  
- **Task Reminders**: Schedule local notifications to get reminders for your important tasks right when they are due.  
- **Progress Tracking**: The project screen visually displays your progress with a progress bar and a count of completed tasks.  
- **Polished UI**: A modern, colorful, and intuitive user interface inspired by professional design concepts, featuring gradient project cards and a dedicated "New Task" screen.  
- **Local Persistence**: Your projects and tasks are saved locally on your device, so your data is safe even when you close the app.  

---

## 🛠️ Technologies & Packages Used  

- **Framework**: Flutter  
- **Language**: Dart  
- **Local Storage**: `shared_preferences` – For saving projects and tasks as key-value pairs.  
- **Notifications**: `flutter_local_notifications` – For scheduling and displaying local reminders.  
- **Unique IDs**: `uuid` – For generating unique identifiers for every project and task.  
- **Date Formatting**: `intl` – For displaying due dates in a clean, human-readable format.  

---

## 🚀 Getting Started  

To get a local copy up and running, follow these simple steps.

### Prerequisites  
You must have the **Flutter SDK** installed on your machine. For help, see the [official Flutter documentation](https://docs.flutter.dev).  

### Installation  

Clone the repository:  
```bash
git clone https://your-repository-url.git
```

### Navigate to the project directory:

```bash
cd to_do
```
### Install the required packages:

```bash
flutter pub get
```

### Run the app:

```bash
flutter run
```

### 📂 File Structure

- The project follows a clean, feature-first directory structure to keep the code organized and scalable:

```bash

lib/
├── data/
│   └── models/         # Contains the data models (Project, Task)
├── features/
│   ├── project_list/   # UI and logic for the main project list screen
│   └── todo_list/      # UI and logic for the task detail and add task screens
├── services/
│   └── notification_service.dart  # Handles all notification logic
└── main.dart           # The main entry point of the application

```

### 🔮Future Enhancements

- **Dashboard**: Implement the planned dashboard screen to provide users with performance metrics and task completion statistics.

- **Task Editing**: Create a dedicated screen for editing tasks, similar to the "New Task" screen.

- **Project Deletion**: Add functionality to delete entire project lists.