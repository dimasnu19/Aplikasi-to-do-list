import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo_model.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todo_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    // Create Users Table
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        username $textType,
        password $textType,
        name $textType
      )
    ''');

    // Create Todos Table
    await db.execute('''
      CREATE TABLE todos (
        id $idType,
        title $textType,
        description $textType,
        priority $textType,
        deadline $textType,
        isCompleted $intType,
        createdAt $textType
      )
    ''');

    // Insert default user
    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'name': 'Administrator',
    });
  }

  // ========== USER CRUD ==========

  Future<UserModel?> login(String username, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return UserModel.fromMap(result.first);
    }
    return null;
  }

  Future<int> createUser(UserModel user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return UserModel.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateUser(UserModel user) async {
    final db = await instance.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> updatePassword(int userId, String newPassword) async {
    final db = await instance.database;
    return await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ========== TODO CRUD ==========

  // CREATE
  Future<int> createTodo(TodoModel todo) async {
    final db = await instance.database;
    return await db.insert('todos', todo.toMap());
  }

  // READ ALL
  Future<List<TodoModel>> getAllTodos() async {
    final db = await instance.database;
    final result = await db.query('todos', orderBy: 'deadline ASC');
    return result.map((json) => TodoModel.fromMap(json)).toList();
  }

  // READ BY ID
  Future<TodoModel?> getTodoById(int id) async {
    final db = await instance.database;
    final result = await db.query('todos', where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return TodoModel.fromMap(result.first);
    }
    return null;
  }

  // READ COMPLETED TODOS
  Future<List<TodoModel>> getCompletedTodos() async {
    final db = await instance.database;
    final result = await db.query(
      'todos',
      where: 'isCompleted = ?',
      whereArgs: [1],
      orderBy: 'deadline DESC',
    );
    return result.map((json) => TodoModel.fromMap(json)).toList();
  }

  // READ INCOMPLETE TODOS
  Future<List<TodoModel>> getIncompleteTodos() async {
    final db = await instance.database;
    final result = await db.query(
      'todos',
      where: 'isCompleted = ?',
      whereArgs: [0],
      orderBy: 'deadline ASC',
    );
    return result.map((json) => TodoModel.fromMap(json)).toList();
  }

  // READ BY PRIORITY
  Future<List<TodoModel>> getTodosByPriority(String priority) async {
    final db = await instance.database;
    final result = await db.query(
      'todos',
      where: 'priority = ? AND isCompleted = ?',
      whereArgs: [priority, 0],
      orderBy: 'deadline ASC',
    );
    return result.map((json) => TodoModel.fromMap(json)).toList();
  }

  // UPDATE
  Future<int> updateTodo(TodoModel todo) async {
    final db = await instance.database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  // DELETE
  Future<int> deleteTodo(int id) async {
    final db = await instance.database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  // Get Statistics
  Future<Map<String, int>> getStatistics() async {
    final db = await instance.database;

    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM todos',
    );
    final completedResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM todos WHERE isCompleted = 1',
    );
    final incompleteResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM todos WHERE isCompleted = 0',
    );
    final highPriorityResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM todos WHERE priority = "high" AND isCompleted = 0',
    );

    return {
      'total': totalResult.first['count'] as int,
      'completed': completedResult.first['count'] as int,
      'incomplete': incompleteResult.first['count'] as int,
      'highPriority': highPriorityResult.first['count'] as int,
    };
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
