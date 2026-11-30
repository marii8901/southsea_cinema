import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late CinemaDatabase cinemaDb;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (Database database, int version) async {
        await CinemaDatabase.instance.createTables(database, version);
      },
    );
    cinemaDb = CinemaDatabase.instance;
    cinemaDb.setDatabase(db);
  });

  tearDown(() async {
    await cinemaDb.close();
  });

  Booking buildBooking(int bookingNumber, String summary, double total) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }

  test('insertBooking stores a booking and returns its id', () async {
    final int id = await cinemaDb.insertBooking(
      buildBooking(1001, '1 x Spirited Away', 7.50),
    );
    expect(id, greaterThan(0));

    final List<Booking> bookings = await cinemaDb.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(bookings[0].summary, '1 x Spirited Away');
    expect(bookings[0].total, 7.50);
  });

  test('getNextBookingNumber increments the current maximum', () async {
    expect(await cinemaDb.getNextBookingNumber(), 1001);

    await cinemaDb.insertBooking(
      buildBooking(1005, '2 x Howls Moving Castle', 15.0),
    );
    expect(await cinemaDb.getNextBookingNumber(), 1006);
  });

  test('getAllBookings returns newest booking number first', () async {
    await cinemaDb.insertBooking(buildBooking(1001, 'First', 5.0));
    await cinemaDb.insertBooking(buildBooking(1003, 'Third', 9.0));
    await cinemaDb.insertBooking(buildBooking(1002, 'Second', 7.0));

    final List<Booking> bookings = await cinemaDb.getAllBookings();
    expect(bookings[0].bookingNumber, 1003);
    expect(bookings[1].bookingNumber, 1002);
    expect(bookings[2].bookingNumber, 1001);
  });
}
