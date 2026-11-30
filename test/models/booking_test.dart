import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  group('Booking', () {
    test('stores constructor fields properly', () {
      const Booking booking = Booking(
        id: 1,
        bookingNumber: 1001,
        summary: '2 x Howls Moving Castle',
        total: 15.0,
        date: '18/04/2026 12:45',
      );

      expect(booking.id, 1);
      expect(booking.bookingNumber, 1001);
      expect(booking.summary, '2 x Howls Moving Castle');
      expect(booking.total, 15.0);
      expect(booking.date, '18/04/2026 12:45');
    });

    test('toMap omits id when null', () {
      const Booking booking = Booking(
        bookingNumber: 1001,
        summary: '1 x Spirited Away',
        total: 7.50,
        date: '02/03/2026 18:10',
      );

      final Map<String, Object?> map = booking.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map['booking_number'], 1001);
      expect(map['summary'], '1 x Spirited Away');
      expect(map['total'], 7.50);
      expect(map['date'], '02/03/2026 18:10');
    });

    test('toMap includes id when non-null', () {
      const Booking booking = Booking(
        id: 5,
        bookingNumber: 1002,
        summary: '3 x Howls Moving Castle',
        total: 22.50,
        date: '11/01/2026 13:02',
      );

      final Map<String, Object?> map = booking.toMap();

      expect(map['id'], 5);
      expect(map['booking_number'], 1002);
      expect(map['summary'], '3 x Howls Moving Castle');
      expect(map['total'], 22.50);
      expect(map['date'], '11/01/2026 13:02');
    });

    test('fromMap converts row map into Booking (including int total)', () {
      final Map<String, Object?> row = <String, Object?>{
        'id': 10,
        'booking_number': 1004,
        'summary': '2 x Spirited Away',
        'total': 15,
        'date': '20/04/2026 19:00',
      };

      final Booking booking = Booking.fromMap(row);

      expect(booking.id, 10);
      expect(booking.bookingNumber, 1004);
      expect(booking.summary, '2 x Spirited Away');
      expect(booking.total, 15.0);
      expect(booking.date, '20/04/2026 19:00');
    });

    test('fromMap handles null id', () {
      final Map<String, Object?> row = <String, Object?>{
        'id': null,
        'booking_number': 1005,
        'summary': '1 x Howls Moving Castle',
        'total': 7.5,
        'date': '21/04/2026 14:15',
      };

      final Booking booking = Booking.fromMap(row);

      expect(booking.id, isNull);
      expect(booking.bookingNumber, 1005);
    });
  });
}
