import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite/sqflite.dart';

class CinemaDatabase {
  CinemaDatabase._internal();

  static final CinemaDatabase instance = CinemaDatabase._internal();

  static Database? _database;

  void setDatabase(Database? db) {
    _database = db;
  }

  Future<Database> get database async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      return cachedDatabase;
    }
    final Database db = await _initDB('cinema_data.db');
    _database = db;
    return db;
  }

  Future<Database> _initDB(String fileName) async {
    final String folder = await getDatabasesPath();
    final String filePath = join(folder, fileName);
    return openDatabase(
      filePath,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_number INTEGER NOT NULL,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createDB(Database db, int version) async {
    await createTables(db, version);
    await db.insert('bookings', <String, Object?>{
      'booking_number': 1003,
      'summary': '2 x Howls Moving Castle',
      'total': 15.00,
      'date': '18/04/2026 12:45',
    });
    await db.insert('bookings', <String, Object?>{
      'booking_number': 1002,
      'summary': '1 x Spirited Away',
      'total': 7.50,
      'date': '02/03/2026 18:10',
    });
    await db.insert('bookings', <String, Object?>{
      'booking_number': 1001,
      'summary': '3 x Howls Moving Castle',
      'total': 22.50,
      'date': '11/01/2026 13:02',
    });
  }

  Future<int> insertBooking(Booking booking) async {
    final Database db = await database;
    return db.insert('bookings', booking.toMap());
  }

  Future<List<Booking>> getAllBookings() async {
    final Database db = await database;
    final records = await db.query(
      'bookings',
      orderBy: 'booking_number DESC',
    );
    return [
      for (final Map<String, Object?> row in records) Booking.fromMap(row),
    ];
  }

  Future<int> getNextBookingNumber() async {
    final Database db = await database;
    final records = await db.rawQuery(
      'SELECT MAX(booking_number) as max_num FROM bookings',
    );
    if (records.isEmpty || records[0]['max_num'] == null) {
      return 1001;
    }
    return (records[0]['max_num'] as int) + 1;
  }

  Future<void> close() async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      await cachedDatabase.close();
      _database = null;
    }
  }
}
