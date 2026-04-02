import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:todo_sqflite/models/task.dart';
import 'package:todo_sqflite/services/database_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseService _databaseService = DatabaseService.instance;
  String? task;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ToDo App')),
      body: _tasksList(),
      floatingActionButton: _addTaskButton(context),
    );
  }

  Widget _addTaskButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (_) {
            String? newTask; // ადგილზე ვარიაბლი
            return AlertDialog(
              title: Text('Add Task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    onChanged: (value) {
                      newTask = value;
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Task content',
                    ),
                  ),
                  SizedBox(height: 10),
                  MaterialButton(
                    color: Theme.of(context).colorScheme.primary,
                    textColor: Colors.white,
                    onPressed: () async {
                      if (newTask != null && newTask!.isNotEmpty) {
                        await _databaseService.addTask(newTask!);
                        setState(() {});
                        Navigator.of(context).pop(); // დახურე დიალოგი
                      }
                    },
                    child: Text('Save'),
                  ),
                ],
              ),
            );
          },
        );
      },
      child: Icon(Icons.add),
    );
  }

  Widget _tasksList() {
    return FutureBuilder(
      future: _databaseService.getTasks(),
      builder: (context, snapshot) {
        return ListView.builder(
          itemCount: snapshot.data?.length ?? 0,
          itemBuilder: (context, index) {
            Task task = snapshot.data![index];
            return ListTile(
              onLongPress: () {
                _databaseService.deleteTask(task.id);
                setState(() {});
              },
              title: Text(task.content),
              trailing: Checkbox(
                value: task.status == 1,
                onChanged: (value) {
                  _databaseService.updateTaskStatus(
                    task.id,
                    value == true ? 1 : 0,
                  );
                  setState(() {});
                },
              ),
            );
          },
        );
      },
    );
  }
}
