import 'package:flutter_test/flutter_test.dart';
import 'package:demo1/controllers/todo_controller.dart';
import 'package:demo1/models/todo_item.dart';

void main() {
  late TodoController controller;

  setUp(() {
    controller = TodoController();
  });

  test('ignores blank titles and trims valid titles', () {
    expect(controller.add('   '), isFalse);
    expect(controller.filteredTodos, isEmpty);

    expect(controller.add('  Write unit tests  '), isTrue);
    expect(controller.filteredTodos.single.title, 'Write unit tests');
  });

  test('toggles completion and filters active vs completed tasks', () {
    controller.add('Task A');
    controller.add('Task B');

    final taskBId = controller.filteredTodos.first.id;
    controller.toggle(taskBId);

    expect(controller.activeCount, 1);
    expect(controller.completedCount, 1);

    controller.setFilter(TodoFilter.completed);
    expect(controller.filteredTodos.map((t) => t.title), ['Task B']);

    controller.setFilter(TodoFilter.active);
    expect(controller.filteredTodos.map((t) => t.title), ['Task A']);
  });
}