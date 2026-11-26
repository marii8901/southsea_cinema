import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  String _confirmationMessage = '';
  List<Booking> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final rows = await CinemaDatabase.instance.getAllBookings();
    if (!mounted) return;
    setState(() => _bookings = rows);
  }

  Future<void> _checkout(BasketRepository cart, List items) async {
    final number = await CinemaDatabase.instance.getNextBookingNumber();
    final summary = items.map((m) => '1 x ${m.title}').join(', ');
    final now = DateTime.now();
    final date = '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';

    await CinemaDatabase.instance.insertBooking(
      Booking(
        bookingNumber: number,
        summary: summary,
        total: cart.getTotalDue(),
        date: date,
      ),
    );
    cart.clear();
    await _loadBookings();

    if (!mounted) return;
    setState(() => _confirmationMessage = 'Booking $number saved');
  }

  @override
  Widget build(BuildContext context) {
    final cart = BasketRepository.instance;
    final items = cart.getItems();

    return Scaffold(
      appBar: AppBar(title: const Text(appTitle, style: cinemaHeaderStyle)),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (items.isEmpty) ...[
              const Text('Your basket is empty.',
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              if (_confirmationMessage.isNotEmpty)
                Text(_confirmationMessage,
                    style: const TextStyle(color: cinemaBrand, fontSize: 16)),
            ] else ...[
              const Text('MY ORDER',
                  style: TextStyle(color: Colors.white, fontSize: 18)),
              ...items.asMap().entries.map((e) => ListTile(
                    title: Text('1 x ${e.value.title}',
                        style: const TextStyle(color: Colors.white)),
                    subtitle: Text(e.value.screeningTime,
                        style: const TextStyle(color: Colors.white70)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: cinemaBrand),
                      onPressed: () =>
                          setState(() => cart.removeItem(e.key)),
                    ),
                  )),
              Text('Total Due: £${cart.getTotalDue().toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: cinemaBrand),
                onPressed: () => _checkout(cart, items),
                child: const Text('BUY TICKETS',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
            if (_confirmationMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _confirmationMessage,
                  style: const TextStyle(color: cinemaBrand, fontSize: 16),
                ),
              ),
            const Divider(color: Colors.white24),
            const Divider(color: Colors.white24),
            const Text('PAST BOOKINGS',
                style: TextStyle(color: Colors.white, fontSize: 18)),
            if (_bookings.isEmpty)
              const Text('No past bookings yet.',
                  style: TextStyle(color: Colors.white70))
            else
              ..._bookings.map((b) => Text(
                    '#${b.bookingNumber} - ${b.summary} (£${b.total.toStringAsFixed(2)})',
                    style: const TextStyle(color: Colors.white),
                  )),
          ],
        ),
      ),
    );
  }
}