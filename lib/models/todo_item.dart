/// Filter options for displaying tasks in the To-Do list.
enum TodoFilter {
  all('All'),
  active('Active'),
  completed('Completed');

  const TodoFilter(this.label);

  /// Human-readable label shown in the filter selector.
  final String label;
}

/// Immutable representation of a single To-Do task.
class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final bool isCompleted;

  /// Returns a copy of this item with the provided fields replaced.
  TodoItem copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
