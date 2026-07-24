import 'dart:convert';
import 'dart:io';

import 'storage.dart';
import '../models/task.dart';

class JsonTaskStorage implements Storage<Task> {
  final String path;

  JsonTaskStorage({this.path = 'source/task.json'});

  @override
  Future<List<Task>> load() async {
    final file = File(path);
    if (!await file.exists()) return [];

    final content = await file.readAsString();
    if (content.trim().isEmpty) return [];

    final decoded = jsonDecode(content) as List<dynamic>;
    return decoded
        .map((item) => Task.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<Task> items) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final data = items.map((task) => task.toJson()).toList();
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(data));
  }
}
