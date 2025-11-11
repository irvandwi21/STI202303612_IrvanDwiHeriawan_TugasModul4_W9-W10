import 'package:flutter/material.dart';
import 'db_helper.dart';

class TaskSqflitePage extends StatefulWidget {
  const TaskSqflitePage({super.key});
  @override
  State<TaskSqflitePage> createState() => _TaskSqflitePageState();
}

class _TaskSqflitePageState extends State<TaskSqflitePage> {
  List<Map<String, dynamic>> _tasks = [];
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  Future<void> _load() async {
    final data = await DbHelper.getAll();
    setState(() => _tasks = data);
  }

  Future<void> _addTask() async {
    if (_titleCtrl.text.isEmpty) return;

    await DbHelper.insert({
      'title': _titleCtrl.text,
      'description': _descCtrl.text,
      'isCompleted': 0
    });

    _titleCtrl.clear();
    _descCtrl.clear();
    _load();
  }

  Future<void> _toggleDone(Map<String, dynamic> t) async {
    final id = t['id'];
    final newVal = t['isCompleted'] == 1 ? 0 : 1;
    await DbHelper.update(id, {'isCompleted': newVal});
    _load();
  }

  Future<void> _deleteTask(int id) async {
    await DbHelper.delete(id);
    _load();
  }

  void _showEditDialog(Map<String, dynamic> task) {
    final titleCtrl = TextEditingController(text: task['title']);
    final descCtrl = TextEditingController(text: task['description'] ?? "");

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Judul'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Batal"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Simpan"),
              onPressed: () async {
                await DbHelper.update(task['id'], {
                  'title': titleCtrl.text,
                  'description': descCtrl.text,
                });
                Navigator.pop(context);
                _load();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            ElevatedButton(onPressed: _addTask, child: const Text('Tambah'))
          ]),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _tasks.length,
            itemBuilder: (_, i) {
              final t = _tasks[i];
              return ListTile(
                title: Text(t['title']),
                subtitle: Text(t['description'] ?? ''),
                leading: IconButton(
                  icon: Icon(
                    t['isCompleted'] == 1
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                  ),
                  onPressed: () => _toggleDone(t),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showEditDialog(t),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteTask(t['id']),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
