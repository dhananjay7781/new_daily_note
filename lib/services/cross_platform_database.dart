import 'dart:convert';
import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category.dart';
import '../models/note.dart';
import '../models/goal.dart';
import '../models/mood_entry.dart';
import '../models/streak_data.dart';
import '../models/focus_session.dart';
import '../models/daily_summary.dart';
import 'goal_database.dart';

class CrossPlatformDatabaseHelper with GoalDatabaseMethods {
  static final CrossPlatformDatabaseHelper instance = CrossPlatformDatabaseHelper._init();
  
  CrossPlatformDatabaseHelper._init();

  // SQLite database for mobile platforms
  static Database? _database;
  
  // In-memory storage for web fallback only
  List<Category> _categories = [];
  List<Note> _notes = [];
  List<Goal> _goals = [];
  int _categoryIdCounter = 1;
  int _noteIdCounter = 1;

  // Implementation of GoalDatabaseMethods
  List<Goal> get goals => _goals;

  set goals(List<Goal> value) {
    _goals = value;
  }

  Future<void> saveToWebStorage() => _saveToWebStorage();

  Future<Database> get database async {
    if (kIsWeb) {
      throw Exception('SQLite not available on web');
    }
    if (_database != null) return _database!;
    _database = await _initDB('dailynote.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path, 
      version: 4, 
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    // Create categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Create notes table
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        date TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        status INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    // Create goals table
    await db.execute('''
      CREATE TABLE goals (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        duration INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        comments TEXT,
        progress_percentage REAL DEFAULT 0
      )
    ''');

    // Create goal steps table
    await db.execute('''
      CREATE TABLE goal_steps (
        id INTEGER PRIMARY KEY,
        goal_id INTEGER NOT NULL,
        description TEXT NOT NULL,
        is_completed INTEGER DEFAULT 0,
        completed_date TEXT,
        FOREIGN KEY (goal_id) REFERENCES goals (id) ON DELETE CASCADE
      )
    ''');

    // Create mood entries table
    await db.execute('''
      CREATE TABLE mood_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mood INTEGER NOT NULL,
        note TEXT,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Create streak data table
    await db.execute('''
      CREATE TABLE streak_data (
        id INTEGER PRIMARY KEY,
        current_streak INTEGER DEFAULT 0,
        longest_streak INTEGER DEFAULT 0,
        last_active_date TEXT NOT NULL,
        total_days_active INTEGER DEFAULT 0,
        streak_start_date TEXT NOT NULL
      )
    ''');

    // Create focus sessions table
    await db.execute('''
      CREATE TABLE focus_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type INTEGER NOT NULL,
        duration_minutes INTEGER NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT,
        status INTEGER NOT NULL,
        task_description TEXT,
        notes TEXT,
        pause_count INTEGER DEFAULT 0,
        total_pause_time_seconds INTEGER DEFAULT 0
      )
    ''');

    // Create daily summaries table
    await db.execute('''
      CREATE TABLE daily_summaries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        total_tasks INTEGER DEFAULT 0,
        completed_tasks INTEGER DEFAULT 0,
        new_tasks INTEGER DEFAULT 0,
        in_progress_tasks INTEGER DEFAULT 0,
        on_hold_tasks INTEGER DEFAULT 0,
        total_goals INTEGER DEFAULT 0,
        goals_with_progress INTEGER DEFAULT 0,
        average_goal_progress REAL DEFAULT 0,
        focus_sessions_completed INTEGER DEFAULT 0,
        total_focus_minutes INTEGER DEFAULT 0,
        motivational_message TEXT
      )
    ''');

    // Insert default category
    await db.insert('categories', {
      'name': 'General',
      'color': Colors.blue.value,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Initialize streak data
    await db.insert('streak_data', {
      'id': 1,
      'current_streak': 0,
      'longest_streak': 0,
      'last_active_date': DateTime.now().toIso8601String(),
      'total_days_active': 0,
      'streak_start_date': DateTime.now().toIso8601String(),
    });
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add color column if upgrading from version 1
      await db.execute('ALTER TABLE categories ADD COLUMN color INTEGER DEFAULT ${Colors.blue.value}');
    }
    if (oldVersion < 3) {
      // Create goals table (for upgrades from versions < 3)
      await db.execute('''
        CREATE TABLE goals (
          id INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          duration INTEGER NOT NULL,
          start_date TEXT NOT NULL,
          end_date TEXT NOT NULL,
          comments TEXT,
          progress_percentage REAL DEFAULT 0
        )
      ''');

      // Create goal steps table
      await db.execute('''
        CREATE TABLE goal_steps (
          id INTEGER PRIMARY KEY,
          goal_id INTEGER NOT NULL,
          description TEXT NOT NULL,
          is_completed INTEGER DEFAULT 0,
          completed_date TEXT,
          FOREIGN KEY (goal_id) REFERENCES goals (id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 4) {
      // Add new tables for advanced features
      await db.execute('''
        CREATE TABLE mood_entries (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          mood INTEGER NOT NULL,
          note TEXT,
          date TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE streak_data (
          id INTEGER PRIMARY KEY,
          current_streak INTEGER DEFAULT 0,
          longest_streak INTEGER DEFAULT 0,
          last_active_date TEXT NOT NULL,
          total_days_active INTEGER DEFAULT 0,
          streak_start_date TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE focus_sessions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type INTEGER NOT NULL,
          duration_minutes INTEGER NOT NULL,
          start_time TEXT NOT NULL,
          end_time TEXT,
          status INTEGER NOT NULL,
          task_description TEXT,
          notes TEXT,
          pause_count INTEGER DEFAULT 0,
          total_pause_time_seconds INTEGER DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE daily_summaries (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT NOT NULL UNIQUE,
          total_tasks INTEGER DEFAULT 0,
          completed_tasks INTEGER DEFAULT 0,
          new_tasks INTEGER DEFAULT 0,
          in_progress_tasks INTEGER DEFAULT 0,
          on_hold_tasks INTEGER DEFAULT 0,
          total_goals INTEGER DEFAULT 0,
          goals_with_progress INTEGER DEFAULT 0,
          average_goal_progress REAL DEFAULT 0,
          focus_sessions_completed INTEGER DEFAULT 0,
          total_focus_minutes INTEGER DEFAULT 0,
          motivational_message TEXT
        )
      ''');

      // Initialize streak data
      await db.insert('streak_data', {
        'id': 1,
        'current_streak': 0,
        'longest_streak': 0,
        'last_active_date': DateTime.now().toIso8601String(),
        'total_days_active': 0,
        'streak_start_date': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<List<Note>> getNotesByStatus(NoteStatus status) async {
    if (kIsWeb) {
      return _notes.where((note) => note.status == status).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT n.*, c.* FROM notes n
      INNER JOIN categories c ON n.category_id = c.id
      WHERE n.status = ?
      ORDER BY n.date DESC
    ''', [status.index]);
    
    return Future.wait(maps.map((map) async {
      final category = Category(
        id: map['category_id'],
        name: map['name'],
        color: Color(map['color']),
        createdAt: DateTime.parse(map['created_at']),
      );
      return Note.fromMap(map, category);
    }));
  }

  Future<void> initializeDatabase() async {
    if (kIsWeb) {
      await _loadFromWebStorage();
      if (_categories.isEmpty) {
        await _createDefaultCategoryWeb();
      }
    } else {
      // For mobile platforms, ensure SQLite database is initialized
      await database; // This will create the database if it doesn't exist
      
      // Check if we have any categories, if not create default
      final categories = await getAllCategories();
      if (categories.isEmpty) {
        await createCategory(Category(
          name: 'General',
          color: Colors.blue,
          createdAt: DateTime.now(),
        ));
      }
    }
  }

  Future<void> _createDefaultCategoryWeb() async {
    final defaultCategory = Category(
      id: _categoryIdCounter++,
      name: 'General',
      color: Colors.blue,
      createdAt: DateTime.now(),
    );
    _categories.add(defaultCategory);
    await _saveToWebStorage();
  }

  Future<void> _loadFromWebStorage() async {
    if (!kIsWeb) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load categories
      final categoriesJson = prefs.getString('categories');
      if (categoriesJson != null) {
        final List<dynamic> categoriesList = jsonDecode(categoriesJson);
        _categories = categoriesList.map((json) => Category.fromMap(json)).toList();
        _categoryIdCounter = _categories.isNotEmpty ? _categories.map((c) => c.id!).reduce((a, b) => a > b ? a : b) + 1 : 1;
      }
      
      // Load notes
      final notesJson = prefs.getString('notes');
      if (notesJson != null) {
        final List<dynamic> notesList = jsonDecode(notesJson);
        _notes = notesList.map((json) {
          final categoryId = json['category_id'];
          final category = _categories.firstWhere((c) => c.id == categoryId, 
              orElse: () => _categories.first);
          return Note.fromMap(json, category);
        }).toList();
        _noteIdCounter = _notes.isNotEmpty ? _notes.map((n) => n.id!).reduce((a, b) => a > b ? a : b) + 1 : 1;
      }

      // Load goals
      final goalsJson = prefs.getString('goals');
      if (goalsJson != null) {
        final List<dynamic> goalsList = jsonDecode(goalsJson);
        _goals = goalsList.map((json) => Goal.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading from web storage: $e');
    }
  }

  Future<void> _saveToWebStorage() async {
    if (!kIsWeb) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save categories
      final categoriesJson = jsonEncode(_categories.map((c) => c.toMap()).toList());
      await prefs.setString('categories', categoriesJson);
      
      // Save notes
      final notesJson = jsonEncode(_notes.map((n) => n.toMap()).toList());
      await prefs.setString('notes', notesJson);

      // Save goals
      final goalsJson = jsonEncode(_goals.map((g) => g.toMap()).toList());
      await prefs.setString('goals', goalsJson);
    } catch (e) {
      print('Error saving to web storage: $e');
    }
  }

  // Category operations
  Future<int> createCategory(Category category) async {
    if (kIsWeb) {
      final newCategory = Category(
        id: _categoryIdCounter++,
        name: category.name,
        color: category.color,
        createdAt: DateTime.now(),
      );
      _categories.add(newCategory);
      await _saveToWebStorage();
      return newCategory.id!;
    } else {
      final db = await database;
      return await db.insert('categories', {
        'name': category.name,
        'color': category.color.value,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<List<Category>> getCategories() async {
    if (kIsWeb) {
      return List.from(_categories);
    } else {
      final db = await database;
      final maps = await db.query('categories', orderBy: 'created_at ASC');
      return maps.map((map) => Category(
        id: map['id'] as int,
        name: map['name'] as String,
        color: Color(map['color'] as int),
        createdAt: DateTime.parse(map['created_at'] as String),
      )).toList();
    }
  }

  Future<List<Category>> getAllCategories() async {
    return await getCategories();
  }

  Future<void> updateCategory(Category category) async {
    if (kIsWeb) {
      final categoryIndex = _categories.indexWhere((cat) => cat.id == category.id);
      if (categoryIndex != -1) {
        _categories[categoryIndex] = category;
        await _saveToWebStorage();
      }
    } else {
      final db = await database;
      await db.update(
        'categories',
        {
          'name': category.name,
          'color': category.color.value,
        },
        where: 'id = ?',
        whereArgs: [category.id],
      );
    }
  }

  Future<void> deleteCategory(int id) async {
    if (kIsWeb) {
      _categories.removeWhere((category) => category.id == id);
      _notes.removeWhere((note) => note.category.id == id);
      await _saveToWebStorage();
    } else {
      final db = await database;
      await db.delete('categories', where: 'id = ?', whereArgs: [id]);
      await db.delete('notes', where: 'category_id = ?', whereArgs: [id]);
    }
  }

  // Note operations
  Future<int> createNote(Note note) async {
    if (kIsWeb) {
      final newNote = Note(
        id: _noteIdCounter++,
        content: note.content,
        date: note.date,
        category: note.category,
        status: note.status,
        createdAt: note.createdAt,
      );
      _notes.add(newNote);
      await _saveToWebStorage();
      return newNote.id!;
    } else {
      final db = await database;
      return await db.insert('notes', {
        'content': note.content,
        'date': note.date.toIso8601String(),
        'category_id': note.category.id,
        'status': note.status.index,
        'created_at': note.createdAt.toIso8601String(),
      });
    }
  }

  Future<List<Note>> getNotesByDate(DateTime date) async {
    if (kIsWeb) {
      return _notes.where((note) {
        return note.date.year == date.year &&
               note.date.month == date.month &&
               note.date.day == date.day;
      }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      final db = await database;
      final dateStr = DateTime(date.year, date.month, date.day).toIso8601String();
      final maps = await db.rawQuery('''
        SELECT n.*, c.name as category_name, c.color as category_color, c.created_at as category_created_at
        FROM notes n
        JOIN categories c ON n.category_id = c.id
        WHERE DATE(n.date) = DATE(?)
        ORDER BY n.created_at DESC
      ''', [dateStr]);
      
      return maps.map((map) => Note(
        id: map['id'] as int,
        content: map['content'] as String,
        date: DateTime.parse(map['date'] as String),
        category: Category(
          id: map['category_id'] as int,
          name: map['category_name'] as String,
          color: Color(map['category_color'] as int),
          createdAt: DateTime.parse(map['category_created_at'] as String),
        ),
        status: NoteStatus.values[map['status'] as int],
        createdAt: DateTime.parse(map['created_at'] as String),
      )).toList();
    }
  }

  Future<List<Note>> getAllNotes() async {
    if (kIsWeb) {
      return List.from(_notes)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      final db = await database;
      final maps = await db.rawQuery('''
        SELECT n.*, c.name as category_name, c.color as category_color, c.created_at as category_created_at
        FROM notes n
        JOIN categories c ON n.category_id = c.id
        ORDER BY n.created_at DESC
      ''');
      
      return maps.map((map) => Note(
        id: map['id'] as int,
        content: map['content'] as String,
        date: DateTime.parse(map['date'] as String),
        category: Category(
          id: map['category_id'] as int,
          name: map['category_name'] as String,
          color: Color(map['category_color'] as int),
          createdAt: DateTime.parse(map['category_created_at'] as String),
        ),
        status: NoteStatus.values[map['status'] as int],
        createdAt: DateTime.parse(map['created_at'] as String),
      )).toList();
    }
  }

  Future<void> updateNoteStatus(int id, NoteStatus newStatus) async {
    if (kIsWeb) {
      final noteIndex = _notes.indexWhere((note) => note.id == id);
      if (noteIndex != -1) {
        _notes[noteIndex].status = newStatus;
        await _saveToWebStorage();
      }
    } else {
      final db = await database;
      await db.update(
        'notes',
        {'status': newStatus.index},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  Future<void> deleteNote(int id) async {
    if (kIsWeb) {
      _notes.removeWhere((note) => note.id == id);
      await _saveToWebStorage();
    } else {
      final db = await database;
      await db.delete('notes', where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<void> deleteAllData() async {
    if (kIsWeb) {
      _notes.clear();
      _categories.clear();
      _noteIdCounter = 1;
      _categoryIdCounter = 1;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('notes');
      await prefs.remove('categories');
      
      await _createDefaultCategoryWeb();
    } else {
      final db = await database;
      await db.delete('notes');
      await db.delete('categories');
      
      // Recreate default category
      await db.insert('categories', {
        'name': 'General',
        'color': Colors.blue.value,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<Map<NoteStatus, int>> getNoteStatusCounts() async {
    if (kIsWeb) {
      final counts = <NoteStatus, int>{
        NoteStatus.newNote: 0,
        NoteStatus.inProgress: 0,
        NoteStatus.completed: 0,
        NoteStatus.hold: 0,
      };

      for (final note in _notes) {
        counts[note.status] = (counts[note.status] ?? 0) + 1;
      }

      return counts;
    } else {
      final db = await database;
      final counts = <NoteStatus, int>{
        NoteStatus.newNote: 0,
        NoteStatus.inProgress: 0,
        NoteStatus.completed: 0,
        NoteStatus.hold: 0,
      };

      for (final status in NoteStatus.values) {
        final result = await db.rawQuery(
          'SELECT COUNT(*) as count FROM notes WHERE status = ?',
          [status.index],
        );
        counts[status] = result.first['count'] as int;
      }

      return counts;
    }
  }

  // Goal operations
  Future<void> ensureGoalTablesExist() async {
    if (kIsWeb) return; // Web uses in-memory / shared prefs logic
    final db = await database;
    // Check for goals table
    final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name IN ('goals','goal_steps')");
    final existing = tables.map((r) => r['name'] as String).toSet();
    if (!existing.contains('goals')) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS goals (
          id INTEGER PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          duration INTEGER NOT NULL,
          start_date TEXT NOT NULL,
          end_date TEXT NOT NULL,
          comments TEXT,
          progress_percentage REAL DEFAULT 0
        )
      ''');
    }
    if (!existing.contains('goal_steps')) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS goal_steps (
          id INTEGER PRIMARY KEY,
          goal_id INTEGER NOT NULL,
          description TEXT NOT NULL,
            is_completed INTEGER DEFAULT 0,
            completed_date TEXT,
            FOREIGN KEY (goal_id) REFERENCES goals (id) ON DELETE CASCADE
        )
      ''');
    }
  }

  Future<List<Goal>> getAllGoals() async {
    await ensureGoalTablesExist();
    if (kIsWeb) {
      return _goals;
    }
    final db = await database;
    final List<Map<String, dynamic>> goalMaps = await db.query('goals');

    return Future.wait(goalMaps.map((goalMap) async {
      List<Map<String, dynamic>> stepMaps = [];
      try {
        stepMaps = await db.query(
          'goal_steps',
          where: 'goal_id = ?',
          whereArgs: [goalMap['id']],
        );
      } catch (e) {
        debugPrint('Error querying goal_steps: $e');
      }

      final steps = <GoalStep>[];
      for (final sm in stepMaps) {
        try {
          steps.add(GoalStep.fromMap(sm));
        } catch (e) {
          debugPrint('Skipping malformed step row for goal ${goalMap['id']}: $e');
        }
      }

      Goal goal;
      try {
        goal = Goal.fromMap(goalMap);
      } catch (e) {
        debugPrint('Error parsing goal row ${goalMap['id']}: $e');
        // Skip malformed goal entirely
        return Goal(
          id: goalMap['id'] ?? -1,
          title: goalMap['title']?.toString() ?? 'Invalid Goal',
          description: goalMap['description']?.toString() ?? '',
          duration: GoalDuration.weekly,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
        );
      }

      goal.steps.addAll(steps);
      goal.updateProgress();
      return goal;
    }).toList());
  }

  Future<void> insertGoal(Goal goal) async {
    await ensureGoalTablesExist();
    if (kIsWeb) {
      _goals.add(goal);
      await _saveToWebStorage();
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('goals', {
        'id': goal.id,
        'title': goal.title,
        'description': goal.description,
        'duration': goal.duration.index,
        'start_date': goal.startDate.toIso8601String(),
        'end_date': goal.endDate.toIso8601String(),
        'comments': goal.comments,
        'progress_percentage': goal.progressPercentage,
      });
      for (final step in goal.steps) {
        await txn.insert('goal_steps', {
          'id': step.id,
          'goal_id': goal.id,
          'description': step.description,
          'is_completed': step.isCompleted ? 1 : 0,
          'completed_date': step.completedDate?.toIso8601String(),
        });
      }
    });
  }

  Future<void> updateGoal(Goal goal) async {
    await ensureGoalTablesExist();
    if (kIsWeb) {
      final index = _goals.indexWhere((g) => g.id == goal.id);
      if (index != -1) {
        _goals[index] = goal;
      }
      await _saveToWebStorage();
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'goals',
        {
          'title': goal.title,
          'description': goal.description,
          'duration': goal.duration.index,
          'start_date': goal.startDate.toIso8601String(),
          'end_date': goal.endDate.toIso8601String(),
          'comments': goal.comments,
          'progress_percentage': goal.progressPercentage,
        },
        where: 'id = ?',
        whereArgs: [goal.id],
      );
      
      // Delete all existing steps
      await txn.delete(
        'goal_steps',
        where: 'goal_id = ?',
        whereArgs: [goal.id],
      );
      
      // Insert updated steps
      for (final step in goal.steps) {
        await txn.insert('goal_steps', {
          'id': step.id,
          'goal_id': goal.id,
          'description': step.description,
          'is_completed': step.isCompleted ? 1 : 0,
          'completed_date': step.completedDate?.toIso8601String(),
        });
      }
    });
  }

  Future<void> deleteGoal(int id) async {
    await ensureGoalTablesExist();
    if (kIsWeb) {
      _goals.removeWhere((goal) => goal.id == id);
      await _saveToWebStorage();
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'goal_steps',
        where: 'goal_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'goals',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<Note>> searchNotes(String query) async {
    if (kIsWeb) {
      final lowercaseQuery = query.toLowerCase();
      return _notes.where((note) {
        return note.content.toLowerCase().contains(lowercaseQuery) ||
               note.category.name.toLowerCase().contains(lowercaseQuery);
      }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      final db = await database;
      final lowercaseQuery = query.toLowerCase();
      final maps = await db.rawQuery('''
        SELECT n.*, c.name as category_name, c.color as category_color, c.created_at as category_created_at
        FROM notes n
        JOIN categories c ON n.category_id = c.id
        WHERE LOWER(n.content) LIKE ? OR LOWER(c.name) LIKE ?
        ORDER BY n.created_at DESC
      ''', ['%$lowercaseQuery%', '%$lowercaseQuery%']);
      
      return maps.map((map) => Note(
        id: map['id'] as int,
        content: map['content'] as String,
        date: DateTime.parse(map['date'] as String),
        category: Category(
          id: map['category_id'] as int,
          name: map['category_name'] as String,
          color: Color(map['category_color'] as int),
          createdAt: DateTime.parse(map['category_created_at'] as String),
        ),
        status: NoteStatus.values[map['status'] as int],
        createdAt: DateTime.parse(map['created_at'] as String),
      )).toList();
    }
  }
}
