import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/todo_model.dart';

/// Saves / loads one user's todos in shared preferences.
/// Uses the same key and format as before (a list of JSON strings under the
/// user's email), so todos you already saved keep working.
class TodoStorage {
  TodoStorage(this.userKey);

  final String userKey;

  Future<List<Todo>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(userKey) ?? [];
    final todos = <Todo>[];
    for (final item in raw) {
      try {
        todos.add(Todo.fromMap(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Skip a corrupted entry instead of crashing the whole list.
      }
    }
    return todos;
  }

  Future<void> save(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      userKey,
      todos.map((t) => jsonEncode(t.toMap())).toList(),
    );
  }
}
