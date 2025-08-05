import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Theme and background color control
  bool _isDarkMode = true;
  Color _backgroundColor = Colors.grey[900]!;

  final Map<String, Color> _colorOptions = {
    'Dark Green': const Color(0xFF013220),
    'Dark Blue': const Color(0xFF003366),
    'Navy Blue': const Color(0xFF000080),
    'Charcoal': const Color(0xFF36454F),
    'Slate Gray': const Color(0xFF708090),
  };

  String _selectedColorName = 'Charcoal';

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      // Adjust background color brightness accordingly
      if (_isDarkMode) {
        _backgroundColor = _colorOptions[_selectedColorName] ?? Colors.grey[900]!;
      } else {
        _backgroundColor = Colors.white;
      }
    });
  }

  void _changeColor(String? newColor) {
    if (newColor == null) return;
    setState(() {
      _selectedColorName = newColor;
      if (_isDarkMode) {
        _backgroundColor = _colorOptions[newColor]!;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode
          ? ThemeData.dark().copyWith(
              scaffoldBackgroundColor: _backgroundColor,
              primaryColor: _backgroundColor,
            )
          : ThemeData.light().copyWith(
              scaffoldBackgroundColor: _backgroundColor,
              primaryColor: Colors.blue,
            ),
      home: ToDoHomePage(
        isDarkMode: _isDarkMode,
        toggleTheme: _toggleTheme,
        colorOptions: _colorOptions,
        selectedColor: _selectedColorName,
        changeColor: _changeColor,
      ),
    );
  }
}

class ToDoHomePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback toggleTheme;
  final Map<String, Color> colorOptions;
  final String selectedColor;
  final ValueChanged<String?> changeColor;

  const ToDoHomePage({
    super.key,
    required this.isDarkMode,
    required this.toggleTheme,
    required this.colorOptions,
    required this.selectedColor,
    required this.changeColor,
  });

  @override
  State<ToDoHomePage> createState() => _ToDoHomePageState();
}

class Task {
  String title;
  bool completed;
  String category;

  Task({required this.title, this.completed = false, required this.category});

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'completed': completed,
      'category': category,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      title: map['title'],
      completed: map['completed'],
      category: map['category'],
    );
  }
}

class _ToDoHomePageState extends State<ToDoHomePage> {
  final TextEditingController _taskController = TextEditingController();
  String _selectedCategory = 'Work';
  String _filterCategory = 'All';

  List<Task> _tasks = [];
  List<Task> get _filteredTasks {
    if (_filterCategory == 'All') return _tasks;
    return _tasks.where((t) => t.category == _filterCategory).toList();
  }

  Map<String, List<String>> motivationalQuotes = {
    'Work': [
      "Success is not final; failure is not fatal.",
      "Don’t watch the clock; do what it does. Keep going.",
      "The only way to do great work is to love what you do.",
    ],
    'Home': [
      "Home is where love resides.",
      "Happiness is homemade.",
      "The best journey takes you home.",
    ],
    'University': [
      "Education is the passport to the future.",
      "Study hard, dream big.",
      "Learning never exhausts the mind.",
    ],
    'Personal': [
      "Believe you can and you're halfway there.",
      "Your only limit is your mind.",
      "Progress, not perfection.",
    ],
    'Family': [
      "Family is everything.",
      "Together is our favorite place to be.",
      "Family: where life begins and love never ends.",
    ],
    'All': [
      "Keep pushing forward!",
      "You are capable of amazing things!",
      "Don't stop until you're proud.",
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load tasks from shared preferences (optional - you can remove or expand this)
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksData = prefs.getStringList('tasks') ?? [];
    setState(() {
      _tasks = tasksData
          .map((taskStr) => Task.fromMap(Map<String, dynamic>.from(
              (taskStr.isNotEmpty) ? Map.castFrom(jsonDecode(taskStr)) : {})))
          .toList();
    });
  }

  // Save tasks
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> taskStrings =
        _tasks.map((t) => jsonEncode(t.toMap())).toList();
    await prefs.setStringList('tasks', taskStrings);
  }

  void _addTask() {
    String taskText = _taskController.text.trim();
    if (taskText.isEmpty) return;
    setState(() {
      _tasks.add(Task(title: taskText, category: _selectedCategory));
      _taskController.clear();
      _saveTasks();
    });
  }

  void _toggleTaskCompletion(int index) {
    setState(() {
      _tasks[index].completed = !_tasks[index].completed;
      _saveTasks();
    });

    int remaining = _tasks.where((t) => !t.completed).length;

    // Pick a motivational quote from the task's category or 'All' if none
    String category = _tasks[index].category;
    List<String> quotes = motivationalQuotes[category] ?? motivationalQuotes['All']!;
    final random = Random();
    String quote = quotes[random.nextInt(quotes.length)];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tasks left: $remaining. Motivational Quote: "$quote"',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.teal,
      ),
    );
  }

  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
      _saveTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = widget.isDarkMode;
    Color bgColor = isDark ? Colors.grey[850]! : Colors.white;

    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do List'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
            tooltip: 'Toggle Dark/Light Mode',
          ),
          DropdownButton<String>(
            value: widget.selectedColor,
            dropdownColor: bgColor,
            onChanged: widget.changeColor,
            items: widget.colorOptions.keys
                .map(
                  (colorName) => DropdownMenuItem(
                    value: colorName,
                    child: Text(colorName),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        color: widget.isDarkMode ? widget.colorOptions[widget.selectedColor] ?? Colors.grey[900]! : Colors.white,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _taskController,
                    style: TextStyle(
                        color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      labelText: 'Add a new task',
                      labelStyle: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: isDark ? Colors.white70 : Colors.black54),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: isDark ? Colors.tealAccent : Colors.blue),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    dropdownColor: bgColor,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      labelStyle:
                          TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: isDark ? Colors.white70 : Colors.black54),
                      ),
                    ),
                    items: <String>[
                      'Work',
                      'Home',
                      'University',
                      'Personal',
                      'Family',
                    ].map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTask,
                  child: const Text('Add'),
                )
              ],
            ),
            const SizedBox(height: 16),
            // Filter dropdown
            Row(
              children: [
                const Text(
                  'Filter by category:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _filterCategory,
                  dropdownColor: bgColor,
                  items: ['All', 'Work', 'Home', 'University', 'Personal', 'Family']
                      .map((cat) => DropdownMenuItem<String>(
                            value: cat,
                            child: Text(cat),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _filterCategory = value;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _filteredTasks.isEmpty
                  ? Center(
                      child: Text(
                        'No tasks here!',
                        style: TextStyle(
                          fontSize: 20,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = _filteredTasks[index];
                        final originalIndex = _tasks.indexOf(task);

                        return Card(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          child: ListTile(
                            title: Text(
                              task.title,
                              style: TextStyle(
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.completed
                                    ? Colors.grey
                                    : (isDark ? Colors.white : Colors.black),
                              ),
                            ),
                            subtitle: Text('Category: ${task.category}'),
                            leading: Checkbox(
                              value: task.completed,
                              onChanged: (val) {
                                _toggleTaskCompletion(originalIndex);
                              },
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteTask(originalIndex),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
