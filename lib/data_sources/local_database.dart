import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  static const String databaseName = 'super_simple_accountant.db';
  static const int databaseVersion = 1;
  static const String entriesTable = 'entries';

  final DatabaseFactory? _databaseFactory;
  final String? _overridePath;

  Database? _database;
  Future<Database>? _openingDatabase;

  LocalDatabase({
    DatabaseFactory? databaseFactory,
    String? overridePath,
  })  : _databaseFactory = databaseFactory,
        _overridePath = overridePath;

  Future<Database> get database {
    if (_database != null && _database!.isOpen) {
      return Future.value(_database);
    }

    _openingDatabase ??= _openDatabase();

    return _openingDatabase!;
  }

  Future<Database> _openDatabase() async {
    final factory = _databaseFactory ?? databaseFactory;

    final dbPath =
        _overridePath ?? path.join(await getDatabasesPath(), databaseName);

    final db = await factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onCreate: _onCreate,
      ),
    );

    _database = db;

    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $entriesTable (
        id TEXT PRIMARY KEY,
        amount REAL NOT NULL,
        created_at TEXT NOT NULL,
        description TEXT,
        category_json TEXT,
        source_json TEXT,
        user_id TEXT,
        is_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_entries_created_at
      ON $entriesTable (created_at DESC)
    ''');
  }

  Future<void> close() async {
    final db = _database;

    if (db != null && db.isOpen) {
      await db.close();
    }

    _database = null;
    _openingDatabase = null;
  }
}
