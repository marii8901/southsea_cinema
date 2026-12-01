import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';

void main() {
  test('cinema constants contain the app title and cinema brand', () {
    expect(appTitle, 'Southsea Cinema');
    expect(cinemaBrand.value, 0xFF55BEDE);
  });

  test('Movie JSON round trip preserves ticket fields', () {
    const Movie movie = Movie(
      id: 'movie_1',
      title: 'Howls Moving Castle',
      synopsis: 'A magical tale',
      ageRating: 'PG',
      screeningTime: '15:00',
      price: 7.5,
      imagePath: 'assets/images/howl.jpg',
    );

    final Movie restored = Movie.fromJson(movie.toJson());

    expect(restored.title, 'Howls Moving Castle');
    expect(restored.screeningTime, '15:00');
    expect(restored.formattedPrice, '£7.50');
  });

  test('Booking map round trip preserves booking details', () {
    const Booking booking = Booking(
      id: 12,
      bookingNumber: 1003,
      summary: '2 x Spirited Away',
      total: 14.0,
      date: '01/12/2026 18:30',
    );

    final Booking restored = Booking.fromMap(booking.toMap());

    expect(restored.id, 12);
    expect(restored.bookingNumber, 1003);
    expect(restored.summary, '2 x Spirited Away');
    expect(restored.total, 14.0);
  });
}
