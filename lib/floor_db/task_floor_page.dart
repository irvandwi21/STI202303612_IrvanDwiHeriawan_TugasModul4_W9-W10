import 'package:flutter/material.dart';
import 'app_database.dart';
import 'task_entity.dart';

class TaskFloorPage extends StatefulWidget {
  const TaskFloorPage({super.key});
  @override
  State<TaskFloorPage> createState() => _TaskFloorPageState();
}

class _TaskFloorPageState extends State<TaskFloorPage> {
  late final Future<AppDatabase> _db;
  List<Task> _tasks = [];

  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _db = $FloorAppDatabase.databaseBuilder('app_floor.db').build();
    _load();
  }

  Future<void> _load() async {
    final db = await _db;
    _tasks = await db.taskDao.findAll();
    setState(() {});
  }

  Future<void> _add() async {
    final db = await _db;
    await db.taskDao.insertTask(Task(title: titleCtrl.text, description: descCtrl.text));
    titleCtrl.clear();
    descCtrl.clear();
    _load();
  }

  Future<void> _toggle(Task t) async {
    final db = await _db;
    await db.taskDao.updateTask(Task(
        id: t.id, title: t.title, description: t.description, isCompleted: !t.isCompleted));
    _load();
  }

  Future<void> _delete(Task t) async {
    final db = await _db;
    await db.taskDao.deleteTask(t);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Judul")),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Deskripsi")),
            ElevatedButton(onPressed: _add, child: const Text("Tambah"))
          ]),
        ),
        Expanded(
          child: ListView(
            children: _tasks.map((t) => ListTile(
              title: Text(t.title),
              subtitle: Text(t.description ?? ''),
              leading: IconButton(
                icon: Icon(t.isCompleted ? Icons.check_box : Icons.check_box_outline_blank),
                onPressed: () => _toggle(t),
              ),
              trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(t)),
            )).toList(),
          ),
        )
      ]),
    );
  }
}
