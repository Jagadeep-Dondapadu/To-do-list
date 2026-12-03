import 'package:flutter/foundation.dart';
import '../models/todo_item.dart';

class TodoController extends ChangeNotifier {
  final List<TodoItem> _todos = [];
  TodoFilter _filter = TodoFilter.all;
  int _nextId = 0;

  TodoFilter get filter => _filter;
  int get activeCount => _todos.where((item) => !item.isCompleted).length;
  int get completedCount => _todos.length - activeCount;

  List<TodoItem> get filteredTodos => switch (_filter) {
    TodoFilter.all => List.unmodifiable(_todos),
    TodoFilter.active =>
      _todos.where((item) => !item.isCompleted).toList(),
    TodoFilter.completed =>
      _todos.where((item) => item.isCompleted).toList(),
  };

  bool add(String rawTitle) {
    final title = rawTitle.trim();
    if (title.isEmpty) return false;
    _todos.insert(0, TodoItem(id: 'todo_${_nextId++}', title: title));
    notifyListeners();
    return true;
  }

  void toggle(String id) {
    final index = _todos.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _todos[index] = _todos[index].copyWith(
      isCompleted: !_todos[index].isCompleted,
    );
    notifyListeners();
  }

  void setFilter(TodoFilter filter) {
    _filter = filter;
    notifyListeners();
  }
}