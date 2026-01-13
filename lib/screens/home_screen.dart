import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../database/database_helper.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../widgets/todo_card.dart';
import 'add_todo_screen.dart';
import 'detail_todo_screen.dart';
import 'statistics_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<TodoModel> _allTodos = [];
  List<TodoModel> _filteredTodos = [];
  String _currentFilter = 'all';
  String _userName = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_handleTabChange);
    _loadUserName();
    _loadTodos();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChange() {
    setState(() {
      switch (_tabController.index) {
        case 0:
          _currentFilter = 'all';
          break;
        case 1:
          _currentFilter = 'incomplete';
          break;
        case 2:
          _currentFilter = 'completed';
          break;
        case 3:
          _currentFilter = 'priority';
          break;
      }
      _filterTodos();
    });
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
      switch (_currentFilter) {
        case 'all':
          _filteredTodos = _allTodos;
          break;
        case 'incomplete':
          _filteredTodos = _allTodos
              .where((todo) => !todo.isCompleted)
              .toList();
          break;
        case 'completed':
          _filteredTodos = _allTodos.where((todo) => todo.isCompleted).toList();
          break;
        case 'priority':
          _filteredTodos = _allTodos
              .where((todo) => !todo.isCompleted)
              .toList();
          _filteredTodos.sort((a, b) {
            const priority = {'high': 0, 'medium': 1, 'low': 2};
            return priority[a.priority]!.compareTo(priority[b.priority]!);
          });
          break;
      }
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

  Future<void> _logout() async {
    await AuthService().logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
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
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StatisticsScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Apakah Anda yakin ingin keluar?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _logout();
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Belum Selesai'),
            Tab(text: 'Selesai'),
            Tab(text: 'Prioritas'),
          ],
        ),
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
