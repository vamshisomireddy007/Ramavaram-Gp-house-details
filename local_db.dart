import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalDb {
  LocalDb._();
  static final instance = LocalDb._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'ramavaram_gp_survey.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE households (
          id TEXT PRIMARY KEY, ward_no TEXT NOT NULL, house_no TEXT NOT NULL,
          street TEXT, head_name TEXT NOT NULL, mobile TEXT, total_members INTEGER,
          house_type TEXT, ownership TEXT, water_source TEXT, toilet TEXT,
          electricity TEXT, occupation TEXT, remarks TEXT,
          created_by TEXT, verification_status TEXT DEFAULT 'pending',
          sync_status TEXT DEFAULT 'pending', updated_at TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE family_members (
          id TEXT PRIMARY KEY, household_id TEXT NOT NULL, name TEXT NOT NULL,
          relationship TEXT, age INTEGER, gender TEXT, education TEXT,
          occupation TEXT, marital_status TEXT, created_by TEXT,
          sync_status TEXT DEFAULT 'pending', updated_at TEXT NOT NULL,
          FOREIGN KEY(household_id) REFERENCES households(id)
        )
      ''');
      await db.execute('''
        CREATE TABLE sync_queue (
          id INTEGER PRIMARY KEY AUTOINCREMENT, table_name TEXT NOT NULL,
          record_id TEXT NOT NULL, operation TEXT NOT NULL,
          payload TEXT NOT NULL, attempts INTEGER DEFAULT 0,
          last_error TEXT, created_at TEXT NOT NULL
        )
      ''');
    });
    return _db!;
  }
}
