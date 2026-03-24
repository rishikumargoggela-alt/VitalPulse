import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:vitalpulse/models/monitoring_session.dart';
import 'package:vitalpulse/models/patient.dart';
import 'package:vitalpulse/models/vital_reading.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, 'vitalpulse.db');
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE patients(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            patient_code TEXT NOT NULL,
            name TEXT NOT NULL,
            age INTEGER NOT NULL,
            gender TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE sessions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            patient_id INTEGER NOT NULL,
            started_at TEXT NOT NULL,
            ended_at TEXT NOT NULL,
            report_summary TEXT NOT NULL,
            condition TEXT NOT NULL,
            avg_heart_rate REAL NOT NULL,
            avg_temperature REAL NOT NULL,
            min_heart_rate INTEGER NOT NULL,
            max_heart_rate INTEGER NOT NULL,
            min_temperature REAL NOT NULL,
            max_temperature REAL NOT NULL,
            FOREIGN KEY(patient_id) REFERENCES patients(id)
          )
        ''');
        await db.execute('''
          CREATE TABLE readings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            session_id INTEGER NOT NULL,
            heart_rate INTEGER NOT NULL,
            temperature REAL NOT NULL,
            timestamp TEXT NOT NULL,
            is_simulated INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY(session_id) REFERENCES sessions(id)
          )
        ''');
      },
    );
    return _database!;
  }

  Future<List<Patient>> getPatients() async {
    final db = await database;
    final rows = await db.query('patients', orderBy: 'created_at DESC');
    return rows.map(Patient.fromMap).toList();
  }

  Future<int> insertPatient(Patient patient) async {
    final db = await database;
    return db.insert('patients', patient.toMap());
  }

  Future<List<MonitoringSession>> getSessions({int? patientId}) async {
    final db = await database;
    final sessionRows = await db.query(
      'sessions',
      where: patientId == null ? null : 'patient_id = ?',
      whereArgs: patientId == null ? null : [patientId],
      orderBy: 'started_at DESC',
    );

    final sessions = <MonitoringSession>[];
    for (final row in sessionRows) {
      final sessionId = row['id'] as int;
      final readingRows = await db.query(
        'readings',
        where: 'session_id = ?',
        whereArgs: [sessionId],
        orderBy: 'timestamp ASC',
      );
      sessions.add(
        MonitoringSession.fromMap(
          row,
          readings: readingRows.map(VitalReading.fromMap).toList(),
        ),
      );
    }
    return sessions;
  }

  Future<int> insertSession(MonitoringSession session) async {
    final db = await database;
    return db.transaction((txn) async {
      final sessionId = await txn.insert('sessions', session.toMap());
      for (final reading in session.readings) {
        await txn.insert(
          'readings',
          VitalReading(
            sessionId: sessionId,
            heartRate: reading.heartRate,
            temperature: reading.temperature,
            timestamp: reading.timestamp,
            isSimulated: reading.isSimulated,
          ).toMap(),
        );
      }
      return sessionId;
    });
  }
}
