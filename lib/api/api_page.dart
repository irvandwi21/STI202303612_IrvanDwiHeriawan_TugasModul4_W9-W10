import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class ApiPage extends StatefulWidget {
  const ApiPage({super.key});
  @override
  State<ApiPage> createState() => _ApiPageState();
}

class _ApiPageState extends State<ApiPage> {
  final dio = Dio();
  List data = [];
  bool loading = true;
  String? errorMessage;

  Future<void> load() async {
    try {
      setState(() {
        loading = true;
        errorMessage = null;
      });

      final res = await dio.get(
        "https://jsonplaceholder.typicode.com/todos?_limit=10",
        options: Options(receiveTimeout: Duration(seconds: 8)),
      );

      setState(() {
        data = res.data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        errorMessage = "Gagal memuat data. Periksa koneksi Internet.";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!, style: TextStyle(color: Colors.red)))
              : RefreshIndicator(
                  onRefresh: load,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 12),
                    itemCount: data.length,
                    itemBuilder: (_, i) {
                      final item = data[i];
                      return ListTile(
                        title: Text(item["title"]),
                        trailing: Icon(
                          item["completed"] ? Icons.check_circle : Icons.cancel,
                          color: item["completed"] ? Colors.green : Colors.red,
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
