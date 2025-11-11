import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// IMPORT TAB PAGE
import 'prefs/prefs_page.dart';
import 'file_storage/file_page.dart';
import 'sqflite_db/task_sqflite_page.dart';
import 'floor_db/task_floor_page.dart';
import 'api/api_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Ambil dark mode terakhir
  final bool darkMode = prefs.getBool('darkMode') ?? false;

  runApp(DataPlaygroundApp(initialDarkMode: darkMode));
}

class DataPlaygroundApp extends StatefulWidget {
  final bool initialDarkMode;
  const DataPlaygroundApp({super.key, required this.initialDarkMode});

  @override
  State<DataPlaygroundApp> createState() => _DataPlaygroundAppState();
}

class _DataPlaygroundAppState extends State<DataPlaygroundApp> {
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.initialDarkMode;
  }

  void _setTheme(bool value) {
    setState(() => _darkMode = value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Data Playground',

      // Tema terang
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
      ),

      // Tema gelap
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
      ),

      // Switch tema berdasarkan toggle
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,

      home: HomeTabs(onThemeChange: _setTheme),
    );
  }
}

class HomeTabs extends StatefulWidget {
  final Function(bool) onThemeChange;
  const HomeTabs({super.key, required this.onThemeChange});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> with TickerProviderStateMixin {
  late final TabController _tab = TabController(length: 5, vsync: this);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Playground'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Prefs'),
            Tab(text: 'File'),
            Tab(text: 'sqflite'),
            Tab(text: 'Floor'),
            Tab(text: 'API'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          // ← PENTING: Berikan callback
          PrefsPage(onThemeChange: widget.onThemeChange),
          const FilePage(),
          const TaskSqflitePage(),
          const TaskFloorPage(),
          const ApiPage(),
        ],
      ),
    );
  }
}
