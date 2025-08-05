import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(ToDoApp());

class Task {
  String title;
  bool isDone;

  Task(this.title, this.isDone);

  Map<String, dynamic> toJson() => {'title': title, 'isDone': isDone};
  static Task fromJson(Map<String, dynamic> json) =>
      Task(json['title'], json['isDone']);
}

class ToDoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motivational To-Do',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Color(0xFF121212),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF1F1F1F),
        ),
        textTheme: TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      home: ToDoHome(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ToDoHome extends StatefulWidget {
  @override
  _ToDoHomeState createState() => _ToDoHomeState();
}

class _ToDoHomeState extends State<ToDoHome> {
  List<Task> tasks = [];
  final controller = TextEditingController();
  final random = Random();

  List<String> quotes = [
    "Push yourself, because no one else is going to do it for you.",
    "Don’t stop until you’re proud.",
    "You are stronger than you think.",
    "Success is what comes after you stop making excuses.",
    "Great things never come from comfort zones.",
  ];

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  void loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final taskList = prefs.getStringList('tasks');
    if (taskList != null) {
      setState(() {
        tasks = taskList.map((e) => Task.fromJson(jsonDecode(e))).toList();
      });
    }
  }

  void saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final taskList = tasks.map((e) => jsonEncode(e.toJson())).toList();
    prefs.setStringList('tasks', taskList);
  }

  void addTask(String title) {
    if (title.trim().isEmpty) return;
    setState(() {
      tasks.add(Task(title, false));
      saveTasks();
    });
    controller.clear();
  }

  void toggleTask(int index) {
    setState(() {
      tasks[index].isDone = !tasks[index].isDone;
      saveTasks();
    });
    if (tasks[index].isDone) {
      final remaining = tasks.where((t) => !t.isDone).length;
      final quote = quotes[random.nextInt(quotes.length)];
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.teal,
        content: Text(
          '🎉 Task completed! $remaining left.\n💬 "$quote"',
          style: TextStyle(fontSize: 15),
        ),
        duration: Duration(seconds: 4),
      ));
    }
  }

  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
      saveTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final remaining = tasks.where((t) => !t.isDone).length;
    return Scaffold(
      appBar: AppBar(
        title: Text('🗒️ My To-Do List'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12.0),
            child: TextField(
              controller: controller,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Add Task',
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.teal)),
                focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.tealAccent)),
                suffixIcon: IconButton(
                  icon: Icon(Icons.add, color: Colors.teal),
                  onPressed: () => addTask(controller.text),
                ),
              ),
              onSubmitted: (val) => addTask(val),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 4.0, bottom: 4.0),
            child: Text(
              "🧮 You have $remaining task(s) left.",
              style: TextStyle(color: Colors.tealAccent, fontSize: 16),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Text(
                      '✨ Add your first task!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Card(
                        color: Colors.grey[900],
                        margin:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.isDone,
                            onChanged: (_) => toggleTask(index),
                            activeColor: Colors.teal,
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: Colors.white,
                            ),
                          ),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () => deleteTask(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
