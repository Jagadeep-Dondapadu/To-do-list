import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';

/// Main screen for managing a list of To-Do tasks.
class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  final TextEditingController _taskController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final List<TodoItem> _todos = [];

  TodoFilter _filter = TodoFilter.all;
  int _nextId = 0;

  @override
  void dispose() {
    _taskController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  List<TodoItem> get _filteredTodos {
    return switch (_filter) {
      TodoFilter.all => _todos,
      TodoFilter.active => _todos.where((item) => !item.isCompleted).toList(),
      TodoFilter.completed =>
        _todos.where((item) => item.isCompleted).toList(),
    };
  }

  int get _activeCount => _todos.where((item) => !item.isCompleted).length;

  int get _completedCount => _todos.length - _activeCount;

  void _addTodo() {
    final title = _taskController.text.trim();
    if (title.isEmpty) {
      return;
    }

    setState(() {
      _todos.insert(
        0,
        TodoItem(
          id: 'todo_${_nextId++}',
          title: title,
        ),
      );
      _taskController.clear();
    });
    _inputFocusNode.requestFocus();
  }

  void _toggleTodo(String id) {
    final index = _todos.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }

    setState(() {
      final current = _todos[index];
      _todos[index] = current.copyWith(isCompleted: !current.isCompleted);
    });
  }

  void _deleteTodo(String id) {
    final index = _todos.indexWhere((item) => item.id == id);
    if (index == -1) {
      return;
    }

    late final TodoItem removed;
    setState(() {
      removed = _todos.removeAt(index);
    });

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${removed.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              final insertIndex = index.clamp(0, _todos.length);
              _todos.insert(insertIndex, removed);
            });
          },
        ),
      ),
    );
  }

  void _clearCompleted() {
    final removedCount = _completedCount;
    if (removedCount == 0) {
      return;
    }

    setState(() {
      _todos.removeWhere((item) => item.isCompleted);
    });

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Cleared $removedCount completed ${removedCount == 1 ? 'task' : 'tasks'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleTodos = _filteredTodos;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          if (_completedCount > 0)
            TextButton(
              onPressed: _clearCompleted,
              child: const Text('Clear done'),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TaskInputBar(
                  controller: _taskController,
                  focusNode: _inputFocusNode,
                  onAdd: _addTodo,
                ),
                const SizedBox(height: 16),
                _FilterHeader(
                  activeCount: _activeCount,
                  completedCount: _completedCount,
                  selectedFilter: _filter,
                  onFilterChanged: (filter) {
                    setState(() {
                      _filter = filter;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: visibleTodos.isEmpty
                      ? _EmptyState(
                          hasAnyTodos: _todos.isNotEmpty,
                          filter: _filter,
                          colorScheme: colorScheme,
                        )
                      : ListView.separated(
                          itemCount: visibleTodos.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final todo = visibleTodos[index];
                            return _TodoTile(
                              todo: todo,
                              onToggle: () => _toggleTodo(todo.id),
                              onDelete: () => _deleteTodo(todo.id),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskInputBar extends StatelessWidget {
  const _TaskInputBar({
    required this.controller,
    required this.focusNode,
    required this.onAdd,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onAdd(),
            decoration: InputDecoration(
              hintText: 'Add a new task...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final canAdd = value.text.trim().isNotEmpty;
            return FilledButton.icon(
              onPressed: canAdd ? onAdd : null,
              icon: const Icon(Icons.add),
              label: const Text('Add'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _FilterHeader extends StatelessWidget {
  const _FilterHeader({
    required this.activeCount,
    required this.completedCount,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final int activeCount;
  final int completedCount;
  final TodoFilter selectedFilter;
  final ValueChanged<TodoFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Text(
          '$activeCount active • $completedCount completed',
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        SegmentedButton<TodoFilter>(
          showSelectedIcon: false,
          segments: TodoFilter.values
              .map(
                (filter) => ButtonSegment<TodoFilter>(
                  value: filter,
                  label: Text(filter.label),
                ),
              )
              .toList(),
          selected: {selectedFilter},
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) {
              onFilterChanged(selection.first);
            }
          },
        ),
      ],
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  final TodoItem todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.delete_outline,
          color: colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onTap: onToggle,
          leading: Checkbox(
            value: todo.isCompleted,
            onChanged: (_) => onToggle(),
          ),
          title: Text(
            todo.title,
            style: textTheme.bodyLarge?.copyWith(
              decoration:
                  todo.isCompleted ? TextDecoration.lineThrough : null,
              color: todo.isCompleted
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.onSurface,
            ),
          ),
          trailing: IconButton(
            onPressed: onDelete,
            tooltip: 'Delete task',
            icon: Icon(
              Icons.delete_outline,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasAnyTodos,
    required this.filter,
    required this.colorScheme,
  });

  final bool hasAnyTodos;
  final TodoFilter filter;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (title, subtitle) = !hasAnyTodos
        ? ('No tasks yet', 'Add a task above to get started.')
        : switch (filter) {
            TodoFilter.all => ('No tasks yet', 'Add a task above to get started.'),
            TodoFilter.active => (
              'No active tasks',
              'Everything is completed!',
            ),
            TodoFilter.completed => (
              'No completed tasks',
              'Mark a task as done to see it here.',
            ),
          };

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasAnyTodos ? Icons.filter_list_off : Icons.checklist_rounded,
              size: 56,
              color: colorScheme.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
