import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/dose_log.dart';
import '../models/medication.dart';

/// Local offline SQLite database for medications and dose adherence logs.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _dbName = 'dawaa_reminder.db';
  static const _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE medications (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            dose TEXT NOT NULL,
            notes TEXT,
            image_path TEXT,
            recurrence_type TEXT NOT NULL,
            start_date_time TEXT NOT NULL,
            interval_hours INTEGER,
            weekdays TEXT NOT NULL DEFAULT '',
            duration_days INTEGER,
            is_active INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE dose_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            medication_id INTEGER NOT NULL,
            medication_name TEXT NOT NULL,
            dose TEXT NOT NULL,
            scheduled_time TEXT NOT NULL,
            status TEXT NOT NULL,
            action_time TEXT,
            UNIQUE(medication_id, scheduled_time)
          )
        ''');

        await db.execute('''
          CREATE INDEX idx_dose_logs_scheduled
          ON dose_logs(scheduled_time DESC)
        ''');
      },
    );
  }

  // -------------------- Medications CRUD --------------------

  Future<int> insertMedication(Medication med) async {
    final db = await database;
    return db.insert('medications', med.toMap());
  }

  Future<int> updateMedication(Medication med) async {
    final db = await database;
    return db.update(
      'medications',
      med.toMap(),
      where: 'id = ?',
      whereArgs: [med.id],
    );
  }

  Future<int> deleteMedication(int id) async {
    final db = await database;
    return db.delete(
      'medications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Medication>> getAllMedications() async {
    final db = await database;
    final rows = await db.query('medications', orderBy: 'created_at DESC');
    return rows.map(Medication.fromMap).toList();
  }

  Future<Medication?> getMedicationById(int id) async {
    final db = await database;
    final rows = await db.query(
      'medications',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Medication.fromMap(rows.first);
  }

  // -------------------- Dose Logs CRUD --------------------

  Future<void> upsertDoseLog(DoseLog log) async {
    final db = await database;
    await db.insert(
      'dose_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DoseLog>> getLogsForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day).toIso8601String();
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59, 999)
        .toIso8601String();

    final rows = await db.query(
      'dose_logs',
      where: 'scheduled_time >= ? AND scheduled_time <= ?',
      whereArgs: [start, end],
      orderBy: 'scheduled_time ASC',
    );
    return rows.map(DoseLog.fromMap).toList();
  }

  Future<List<DoseLog>> getAllLogs({int limit = 200}) async {
    final db = await database;
    final rows = await db.query(
      'dose_logs',
      orderBy: 'scheduled_time DESC',
      limit: limit,
    );
    return rows.map(DoseLog.fromMap).toList();
  }

  Future<DoseLog?> getLogForMedicationAt(
    int medicationId,
    DateTime scheduledTime,
  ) async {
    final db = await database;
    final rows = await db.query(
      'dose_logs',
      where: 'medication_id = ? AND scheduled_time = ?',
      whereArgs: [medicationId, scheduledTime.toIso8601String()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DoseLog.fromMap(rows.first);
  }
}
