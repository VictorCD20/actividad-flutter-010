import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/create_task_screen.dart';
import 'package:smart_task_manager/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(tasksProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(tasksProvider);

    return Scaffold(
      backgroundColor: Colors.black, // Set background color to black
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.archive),
            onPressed: () {
              // TODO: Navigate to a dedicated 'Saved Tasks' screen
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CreateTaskScreen(), // Placeholder navigation
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              onChanged: (value) {
                ref.read(tasksProvider.notifier).setQuery(value);
              },
              decoration: const InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25)),
                ),
              ),
            ),
          ),
        ),
      ),
      body: ListView.builder(
        itemCount: tasksState.filtered.length,
        itemBuilder: (context, index) {
          final task = tasksState.filtered[index];
          return Dismissible(
            key: Key(task.id.toString()),
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            secondaryBackground: Container(
              color: Colors.green,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(
                Icons.check,
                color: Color.fromARGB(255, 248, 235, 178),
              ),
            ),
            onDismissed: (direction) async {
              final currentTasks = List<Task>.from(tasksState.items);
              final indexToRemove = currentTasks.indexOf(task);
              if (indexToRemove != -1) {
                currentTasks.removeAt(indexToRemove);
                ref.read(tasksProvider.notifier).state = tasksState.copyWith(items: currentTasks);
              }

              if (direction == DismissDirection.startToEnd) {
                await ref.read(tasksProvider.notifier).toggleComplete(task);
              } else {
                await ref.read(tasksProvider.notifier).remove(task);
              }
            },
            child: ListTile(
              title: Text(task.title),
              subtitle: Text(task.description),
              trailing: Checkbox(
                value: task.completed,
                onChanged: (value) async {
                  await ref.read(tasksProvider.notifier).toggleComplete(task);
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CreateTaskScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.endFloat, // Explicitly set location
    );
  }
}
