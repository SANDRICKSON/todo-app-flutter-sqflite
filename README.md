# ToDo App with SQLite - Task Manager

A powerful, offline-first task management application built with Flutter and SQLite. Create, track, and manage your daily tasks with persistent local storage.

## 📱 App Preview

| Task List | Add Task Dialog | Task Management |
|-----------|----------------|-----------------|
| View all tasks | Add new tasks | Check/Delete tasks |

## ✨ Features

- **Create Tasks**: Add new tasks with a simple dialog interface
- **Task Completion**: Mark tasks as complete/incomplete with checkboxes
- **Delete Tasks**: Long-press to remove unwanted tasks
- **Persistent Storage**: All tasks saved locally using SQLite database
- **Real-time Updates**: UI updates instantly when tasks are modified
- **Offline Support**: Works completely offline - no internet connection needed

## 🏗️ Project Structure

```
lib/
├── main.dart                      # Application entry point
├── pages/
│   └── home_page.dart            # Main UI and task management
├── models/
│   └── task.dart                 # Task data model
└── services/
    └── database_service.dart     # SQLite database operations
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.0.0)
- Dart SDK (^3.0.0)
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/SANDRICKSON/todo-app-flutter-sqflite.git.git
   cd todo-sqflite
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0          # SQLite database for Flutter
  path: ^1.8.3             # Path manipulation for database location
  cupertino_icons: ^1.0.2  # iOS style icons
```

## 🗄️ Database Schema

### Tasks Table Structure

| Column   | Type    | Description                    |
|----------|---------|--------------------------------|
| id       | INTEGER | Primary key, auto-increment    |
| content  | TEXT    | Task description (NOT NULL)    |
| status   | INTEGER | 0 = incomplete, 1 = complete   |

### SQL Creation Statement
```sql
CREATE TABLE tasks(
  id INTEGER PRIMARY KEY,
  content TEXT NOT NULL,
  status INTEGER NOT NULL
)
```

## 🔧 Technical Implementation

### DatabaseService (Singleton Pattern)

The app uses a **singleton pattern** for database management:

```dart
class DatabaseService {
  static Database? _db;
  
  // Private constructor
  DatabaseService._constructor();
  
  // Single instance
  static final DatabaseService instance = DatabaseService._constructor();
  
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await getDatabase();
    return _db!;
  }
}
```

### CRUD Operations

#### Create (Add Task)
```dart
Future<void> addTask(String content) async {
  final db = await database;
  await db.insert('tasks', {
    'content': content,
    'status': 0
  });
}
```

#### Read (Get Tasks)
```dart
Future<List<Task>> getTasks() async {
  final db = await database;
  final data = await db.query('tasks');
  return data.map((e) => Task(
    id: e["id"] as int,
    content: e["content"] as String,
    status: e["status"] as int,
  )).toList();
}
```

#### Update (Task Status)
```dart
void updateTaskStatus(int id, int status) async {
  final db = await database;
  await db.update('tasks', 
    {'status': status},
    where: 'id = ?',
    whereArgs: [id]
  );
}
```

#### Delete (Remove Task)
```dart
void deleteTask(int id) async {
  final db = await database;
  await db.delete('tasks', 
    where: 'id = ?',
    whereArgs: [id]
  );
}
```

## 🎨 UI Components

### Task List Display
```dart
Widget _tasksList() {
  return FutureBuilder(
    future: _databaseService.getTasks(),
    builder: (context, snapshot) {
      return ListView.builder(
        itemCount: snapshot.data?.length ?? 0,
        itemBuilder: (context, index) {
          Task task = snapshot.data![index];
          return ListTile(
            onLongPress: () => _databaseService.deleteTask(task.id),
            title: Text(task.content),
            trailing: Checkbox(
              value: task.status == 1,
              onChanged: (value) => _databaseService.updateTaskStatus(
                task.id, value == true ? 1 : 0
              ),
            ),
          );
        },
      );
    },
  );
}
```

### Add Task Dialog
```dart
showDialog(
  context: context,
  builder: (_) {
    String? newTask;
    return AlertDialog(
      title: Text('Add Task'),
      content: TextField(
        onChanged: (value) => newTask = value,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          hintText: 'Task content',
        ),
      ),
      actions: [
        MaterialButton(
          onPressed: () async {
            if (newTask != null && newTask!.isNotEmpty) {
              await _databaseService.addTask(newTask!);
              setState(() {});
              Navigator.pop(context);
            }
          },
          child: Text('Save'),
        ),
      ],
    );
  },
);
```

## 📱 User Guide

### Adding a Task
1. Tap the **Floating Action Button** (+)
2. Enter task description in the dialog
3. Click **Save** to add the task

### Completing a Task
- Tap the **checkbox** next to any task to mark as complete/incomplete
- Completed tasks show a checked checkbox

### Deleting a Task
- **Long-press** on any task to delete it permanently
- No confirmation dialog (consider adding one for better UX)

## 🐛 Known Issues & Improvements

### Current Issues

1. **Loading State Missing**: The `FutureBuilder` doesn't show a loading indicator
   ```dart
   // Add this to FutureBuilder
   if (snapshot.connectionState == ConnectionState.waiting) {
     return Center(child: CircularProgressIndicator());
   }
   ```

2. **Error Handling**: No error state displayed
   ```dart
   if (snapshot.hasError) {
     return Center(child: Text('Error: ${snapshot.error}'));
   }
   ```

3. **Dialog Layout**: The save button is inside `Column` instead of `actions`
    - Move save button to `actions` parameter for better Material Design

4. **Delete Confirmation**: No confirmation before deleting tasks
   ```dart
   onLongPress: () {
     showDialog(
       context: context,
       builder: (_) => AlertDialog(
         title: Text('Delete Task'),
         content: Text('Are you sure?'),
         actions: [
           TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
           TextButton(onPressed: () {
             _databaseService.deleteTask(task.id);
             setState(() {});
             Navigator.pop(context);
           }, child: Text('Delete')),
         ],
       ),
     );
   }
   ```

## 🎯 Future Enhancements

- [ ] Add task categories/tags
- [ ] Implement due dates and reminders
- [ ] Add priority levels (High, Medium, Low)
- [ ] Search and filter functionality
- [ ] Task sorting options
- [ ] Dark mode support
- [ ] Export/import tasks
- [ ] Cloud backup and sync
- [ ] Task statistics and productivity insights
- [ ] Widget support for home screen
- [ ] Push notifications for due tasks

## 📊 Database Location

On Android devices, the database is stored at:
```
/data/data/com.example.todo_sqflite/databases/master_db.db
```

## 🛠️ Development Tips

### Debugging Database
```dart
// Print database path
final databasePath = await getDatabasesPath();
print('Database path: $databasePath');

// View all tasks
final tasks = await _databaseService.getTasks();
print('Tasks count: ${tasks.length}');
```

### Testing Database Operations
```dart
// Add test data
await _databaseService.addTask('Buy groceries');
await _databaseService.addTask('Complete Flutter project');
await _databaseService.addTask('Call mom');

// Update status
await _databaseService.updateTaskStatus(1, 1); // Complete task with id 1

// Delete task
await _databaseService.deleteTask(2);
```

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web (with proper configuration)
- ✅ Desktop (Windows, macOS, Linux)

## 🤝 Contributing

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- [sqflite](https://pub.dev/packages/sqflite) package for SQLite integration
- Flutter team for the amazing framework
- All contributors and users

## 📞 Contact


Project Link: [https://github.com/SANDRICKSON/todo-app-flutter-sqflite.git](https://github.com/SANDRICKSON/todo-app-flutter-sqflite.git)

---

⭐️ If you found this project helpful, please give it a star on GitHub!

## 🔄 State Management Flow

```
User Action → Database Operation → setState() → UI Rebuild
     ↓              ↓                 ↓            ↓
  Tap Add      addTask()         setState      FutureBuilder
  Checkbox     updateTaskStatus   triggers      refreshes list
  Long Press    deleteTask        rebuild
```

**Note**: The app currently uses `setState()` to trigger UI updates after database operations. For larger applications, consider implementing a proper state management solution like Provider, Riverpod, or BLoC.