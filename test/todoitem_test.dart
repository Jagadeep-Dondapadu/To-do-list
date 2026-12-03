import 'package:flutter_test/flutter_test.dart';
import 'package:demo1/models/todo_item.dart';

void main() {
  group('TodoItem', () {
    test('defaults isCompleted to false', () {
      const item = TodoItem(id: 'todo_0', title: 'Buy milk');

      expect(item.id, 'todo_0');
      expect(item.title, 'Buy milk');
      expect(item.isCompleted, isFalse);
    });

    test('copyWith updates only provided fields', () {
      const original = TodoItem(id: 'todo_0', title: 'Buy milk');

      final completed = original.copyWith(isCompleted: true);
      expect(completed.id, 'todo_0');
      expect(completed.title, 'Buy milk');
      expect(completed.isCompleted, isTrue);

      final renamed = completed.copyWith(title: 'Buy oat milk');
      expect(renamed.id, 'todo_0');
      expect(renamed.title, 'Buy oat milk');
      expect(renamed.isCompleted, isTrue);
    });
  });

  group('TodoFilter', () {
    test('exposes expected labels', () {
      expect(TodoFilter.all.label, 'All');
      expect(TodoFilter.active.label, 'Active');
      expect(TodoFilter.completed.label, 'Completed');
    });
  });
}