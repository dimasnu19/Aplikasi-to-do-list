// ignore_for_file: prefer_final_fields, unused_field, use_super_parameters

import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../database/database_helper.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../widgets/todo_card.dart';
import 'add_todo_screen.dart';
import 'detail_todo_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({Key? key}) : super(key: key);

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<TodoModel> _allTodos = [];
  List<TodoModel> _filteredTodos = [];
  String _currentFilter = 'all';
  String _userName = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadTodos();
  }

  Future<void> _loadUserName() async {
    final name = await AuthService().getUserName();
    setState(() {
      _userName = name;
    });
  }

  Future<void> _loadTodos() async {
    setState(() {
      _isLoading = true;
    });

    final todos = await DatabaseHelper.instance.getAllTodos();

    setState(() {
      _allTodos = todos;
      _isLoading = false;
    });

    _filterTodos();
    _checkAndScheduleNotifications();
  }

  void _filterTodos() {
    setState(() {
      _filteredTodos = _allTodos;
    });
  }

  Future<void> _checkAndScheduleNotifications() async {
    for (var todo in _allTodos) {
      if (!todo.isCompleted) {
        await NotificationService.instance.scheduleNotification(todo);
      }
    }
  }

  Future<void> _toggleTodoStatus(TodoModel todo) async {
    final updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);
    await DatabaseHelper.instance.updateTodo(updatedTodo);

    if (updatedTodo.isCompleted) {
      await NotificationService.instance.cancelNotification(todo.id!);
    } else {
      await NotificationService.instance.scheduleNotification(updatedTodo);
    }

    _loadTodos();
  }

  Future<void> _deleteTodo(int id) async {
    await DatabaseHelper.instance.deleteTodo(id);
    await NotificationService.instance.cancelNotification(id);
    _loadTodos();
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PengingatMu'),
            Text(
              'Halo, $_userName!',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredTodos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.task_outlined,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada tugas',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap tombol + untuk menambah tugas',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadTodos,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _filteredTodos.length,
                itemBuilder: (context, index) {
                  final todo = _filteredTodos[index];
                  return TodoCard(
                    todo: todo,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailTodoScreen(todo: todo),
                        ),
                      );
                      _loadTodos();
                    },
                    onToggle: () => _toggleTodoStatus(todo),
                    onDelete: () => _deleteTodo(todo.id!),
                    priorityColor: _getPriorityColor(todo.priority),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTodoScreen()),
          );
          _loadTodos();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
