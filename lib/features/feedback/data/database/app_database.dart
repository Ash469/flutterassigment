import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dbFolder.path, 'feedback_app.sqlite');
    return openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE feedback_entries (
            id TEXT PRIMARY KEY,
            owner_uid TEXT NOT NULL,
            owner_name TEXT NOT NULL,
            owner_email TEXT NOT NULL,
            submitter_name TEXT NOT NULL,
            submitter_email TEXT NOT NULL,
            submitter_contact TEXT NOT NULL,
            bug_issue TEXT NOT NULL DEFAULT 'Bug/Issue',
            description TEXT NOT NULL,
            device_manufacturer TEXT,
            device_model TEXT,
            device_os TEXT,
            device_os_version TEXT,
            app_version TEXT,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE feedback_media_items (
            id TEXT PRIMARY KEY,
            feedback_id TEXT NOT NULL,
            original_name TEXT NOT NULL,
            stored_name TEXT NOT NULL,
            stored_path_or_uri TEXT NOT NULL,
            mime_type TEXT,
            media_type TEXT NOT NULL,
            file_size_bytes INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            FOREIGN KEY (feedback_id) REFERENCES feedback_entries(id) ON DELETE CASCADE
          )
        ''');

        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_feedback_entries_owner_uid ON feedback_entries(owner_uid)',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_feedback_entries_created_at ON feedback_entries(created_at)',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_feedback_media_feedback_id ON feedback_media_items(feedback_id)',
        );
      },
    );
  }
}
