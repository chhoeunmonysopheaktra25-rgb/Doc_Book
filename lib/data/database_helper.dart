import 'package:doc_book/models/appointment.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('docbook.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        doctorId TEXT NOT NULL,
        doctorName TEXT NOT NULL,
        doctorAvatarUrl TEXT,
        date TEXT NOT NULL,
        timeSlot TEXT NOT NULL,
        status TEXT NOT NULL
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // រៀបចំ Upgrade path ដោយមិនលុប Data របស់ User ចោល
    if (oldVersion < 2) {
      // ប្រសិនបើមានការថែម Column ថ្មីនៅពេលក្រោយ ត្រូវប្រើ ALTER TABLE នៅទីនេះ
    }
  }

  // 1. Insert Appointment
  Future<int> insertAppointment(AppointmentModel appointment) async {
    final db = await instance.database;
    return await db.insert(
      'appointments',
      appointment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // 2. Fetch All Appointments
  Future<List<AppointmentModel>> getAllAppointments() async {
    final db = await instance.database;
    final result = await db.query('appointments', orderBy: 'date ASC');

    return result.map((json) => AppointmentModel.fromMap(json)).toList();
  }

  // 3. Update Appointment Status (ឧទាហរណ៍៖ Cancel appointment)
  Future<int> updateAppointmentStatus(int id, String status) async {
    final db = await instance.database;
    return await db.update(
      'appointments',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 4. Delete Appointment
  Future<int> deleteAppointment(int id) async {
    final db = await instance.database;
    return await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 5. Clear All Data (សំរាប់ប្រើប្រាស់ពេល Logout)
  Future<int> clearAllAppointments() async {
    final db = await instance.database;
    return await db.delete('appointments');
  }
}