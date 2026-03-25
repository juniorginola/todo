// main.dart
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mes Tâches',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TodoScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Task {
  final int? id;
  final String title;
  final String? description;

  Task({this.id, required this.title, this.description});

  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'description': description};
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
    );
  }
}

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  List<Task> _tasks = [];
  late Database _database;

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  // Initialisation de la base de données SQLite
  Future<void> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'todo_simple.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT
          )
        ''');
      },
    );
    _loadTasks();
  }

  // Charger toutes les tâches
  Future<void> _loadTasks() async {
    final List<Map<String, dynamic>> maps = await _database.query('tasks');
    setState(() {
      _tasks = maps.map((map) => Task.fromMap(map)).toList();
    });
  }

  // Ajouter une nouvelle tâche
  Future<void> _addTask() async {
    String title = _titleController.text.trim();
    String desc = _descController.text.trim();

    if (title.isEmpty) return;

    await _database.insert('tasks', {
      'title': title,
      'description': desc.isEmpty ? null : desc,
    });

    _titleController.clear();
    _descController.clear();

    _loadTasks(); // Rafraîchir la liste
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mes Tâches A venir',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 35),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Formulaire d'ajout
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Titre de la tâche',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Description (optionnel)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter la tâche'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 3, 38, 99),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Liste des tâches
          Expanded(
            child: _tasks.isEmpty
                ? const Center(
                    child: Text(
                      'Aucune tâche pour le moment\nAjoutez-en une !',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: ListTile(
                          title: Text(
                            task.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle:
                              task.description != null &&
                                  task.description!.isNotEmpty
                              ? Text(task.description!)
                              : null,
                          trailing: Text(
                            'ID: ${task.id}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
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

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _database.close();
    super.dispose();
  }
}
