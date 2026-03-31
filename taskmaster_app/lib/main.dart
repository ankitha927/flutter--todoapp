import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(TaskMasterApp());
}

class TaskMasterApp extends StatefulWidget {
  @override
  _TaskMasterAppState createState() => _TaskMasterAppState();
}

class _TaskMasterAppState extends State<TaskMasterApp> {
  bool isDark = false;

  void toggleTheme() {
    setState(() {
      isDark = !isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskMaster',
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        fontFamily: 'Roboto',
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Roboto',
      ),

      home: TaskHomePage(toggleTheme: toggleTheme, isDark: isDark),
    );
  }
}

class TaskHomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDark;

  TaskHomePage({required this.toggleTheme, required this.isDark});

  @override
  _TaskHomePageState createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  List<Map<String, dynamic>> tasks = [];
  TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // LOAD
  void loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("tasks");

    if (data != null) {
      setState(() {
        tasks = List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  // SAVE
  void saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("tasks", jsonEncode(tasks));
  }

  // ADD
  void addTask(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      tasks.add({"title": text, "isDone": false});
    });

    controller.clear();
    saveTasks();
  }

  // DELETE
  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
    saveTasks();
  }

  // TOGGLE
  void toggleTask(int index) {
    setState(() {
      tasks[index]["isDone"] = !tasks[index]["isDone"];
    });
    saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    bool dark = widget.isDark;

    return Scaffold(
      appBar: AppBar(
        title: Text("TaskMaster"),
        actions: [
          IconButton(
            icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.toggleTheme,
          )
        ],
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: dark
                ? [Colors.black, Colors.grey.shade900]
                : [const Color.fromARGB(255, 225, 225, 186), const Color.fromARGB(255, 224, 221, 184)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [

              // ✍️ INPUT
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: dark ? Colors.grey[800] : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: TextField(
                          controller: controller,
                          style: TextStyle(color: dark ? Colors.white : Colors.black),
                          decoration: InputDecoration(
                            hintText: "Add a task...",
                            hintStyle: TextStyle(
                                color: dark ? Colors.white70 : Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(15),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),

                    Container(
                      decoration: BoxDecoration(
                        color: dark ? Colors.purple : Colors.black,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.add, color: Colors.white),
                        onPressed: () => addTask(controller.text),
                      ),
                    )
                  ],
                ),
              ),

              // 📊 TASK COUNT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      "Your Tasks",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Chip(
                      label: Text("${tasks.length}"),
                      backgroundColor:
                          dark ? Colors.grey[800] : Colors.white,
                    )
                  ],
                ),
              ),

              SizedBox(height: 10),

              // 📋 LIST
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Text(
                          "No tasks yet 😴",
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      )
                    : ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          return Dismissible(
                            key: Key(tasks[index]["title"] +
                                index.toString()),
                            onDismissed: (_) => deleteTask(index),

                            background: Container(
                              margin: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              alignment: Alignment.centerRight,
                              padding: EdgeInsets.only(right: 20),
                              child: Icon(Icons.delete,
                                  color: Colors.white),
                            ),

                            child: Container(
                              margin: EdgeInsets.all(10),
                              padding: EdgeInsets.all(10),

                              decoration: BoxDecoration(
                                color: dark
                                    ? Colors.white.withOpacity(0.1)
                                    : Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    offset: Offset(2, 4),
                                  )
                                ],
                              ),

                              child: ListTile(
                                leading: Checkbox(
                                  value: tasks[index]["isDone"],
                                  onChanged: (_) => toggleTask(index),
                                ),

                                title: Text(
                                  tasks[index]["title"],
                                  style: TextStyle(
                                    color: dark
                                        ? Colors.white
                                        : Colors.black,
                                    decoration: tasks[index]["isDone"]
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),

                                trailing: Icon(
                                  tasks[index]["isDone"]
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  color: tasks[index]["isDone"]
                                      ? Colors.green
                                      : Colors.grey,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}