import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class ToDoListPage extends StatefulWidget {
  const ToDoListPage({Key? key}) : super(key: key);
  static const String id = '/ToDoListPage';

  @override
  State<ToDoListPage> createState() => _ToDoListPageState();
}

class _ToDoListPageState extends State<ToDoListPage> {
  List<Map<String, dynamic>> _tasks = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // Load tasks from Firestore and local storage
  Future<void> _loadTasks() async {
    try {
      final querySnapshot = await _firestore.collection('tasks').get();
      final firestoreTasks = querySnapshot.docs
          .map((doc) => {
                "id": doc.id,
                "title": doc["title"],
                "start": doc["start"],
                "end": doc["end"],
              })
          .toList();

      setState(() {
        _tasks = firestoreTasks;
      });

      // Save locally as backup
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('tasks', json.encode(_tasks));
    } catch (e) {
      // If Firestore fails, fallback to local
      final prefs = await SharedPreferences.getInstance();
      final String? savedTasks = prefs.getString('tasks');
      if (savedTasks != null) {
        setState(() {
          _tasks = List<Map<String, dynamic>>.from(json.decode(savedTasks));
        });
      }
    }
  }

  // Save tasks locally
  Future<void> _saveTasksLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('tasks', json.encode(_tasks));
  }

  // Add task to Firestore + local
  Future<void> _addTask(String title, String start, String end) async {
    final docRef = await _firestore.collection('tasks').add({
      "title": title,
      "start": start,
      "end": end,
    });

    setState(() {
      _tasks.add({
        "id": docRef.id,
        "title": title,
        "start": start,
        "end": end,
      });
    });

    _saveTasksLocally();
  }

  // Remove task from Firestore + local
  Future<void> _deleteTask(int index) async {
    final taskId = _tasks[index]["id"];
    await _firestore.collection('tasks').doc(taskId).delete();
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasksLocally();
  }

  // Add dialog
  void _showAddDialog() {
    final titleController = TextEditingController();
    final startTimeController = TextEditingController();
    final endTimeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white.withOpacity(0.9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: "Task Name",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: startTimeController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    hintText: "Start Time",
                    border: OutlineInputBorder(),
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (picked != null) {
                      startTimeController.text = picked.format(context);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: endTimeController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    hintText: "Finish Time",
                    border: OutlineInputBorder(),
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (picked != null) {
                      endTimeController.text = picked.format(context);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty &&
                    startTimeController.text.isNotEmpty &&
                    endTimeController.text.isNotEmpty) {
                  await _addTask(
                    titleController.text,
                    startTimeController.text,
                    endTimeController.text,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  void _markTaskDone(int index) async {
    await _deleteTask(index);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task marked as done')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        color: Colors.transparent,
        elevation: 0,
        child: Container(height: 50),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2F5C4B), Color(0xFF1E3C2F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text(
                "To Do List",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _tasks.isEmpty
                    ? const Center(
                        child: Text(
                          "No tasks yet!",
                          style: TextStyle(color: Colors.white70, fontSize: 18),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return Dismissible(
                            key: Key(task["id"] ?? task["title"]),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => _markTaskDone(index),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Colors.redAccent,
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.task_alt, color: Colors.green, size: 28),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              task["title"] ?? "",
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text("Start: ${task["start"]}",
                                                style: const TextStyle(fontSize: 14)),
                                            Text("Finish: ${task["end"]}",
                                                style: const TextStyle(fontSize: 14)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _markTaskDone(index),
                                      icon: const Icon(Icons.check_circle_outline),
                                      label: const Text("Done"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green[300],
                                        foregroundColor: Colors.black,
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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
