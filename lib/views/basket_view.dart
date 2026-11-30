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
    final date =
        '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute}';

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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text(appTitle)),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (items.isEmpty) ...[
              Text('Your basket is empty.', style: textTheme.titleMedium),
              if (_confirmationMessage.isNotEmpty)
                Text(
                  _confirmationMessage,
                  style: textTheme.bodyLarge?.copyWith(color: cinemaBrand),
                ),
            ] else ...[
              Text('MY ORDER', style: textTheme.titleMedium),
              ...items.asMap().entries.map((e) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('1 x ${e.value.title}', style: textTheme.bodyLarge),
                    subtitle: Text(
                      e.value.screeningTime,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: cinemaBrand),
                      onPressed: () => setState(() => cart.removeItem(e.key)),
                    ),
                  )),
              Text(
                'Total Due: £${cart.getTotalDue().toStringAsFixed(2)}',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: cinemaBrand,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _checkout(cart, items),
                child: const Text('BUY TICKETS'),
              ),
            ],
            if (_confirmationMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _confirmationMessage,
                  style: textTheme.bodyLarge?.copyWith(color: cinemaBrand),
                ),
              ),
            const Divider(),
            const Divider(),
            Text('PAST BOOKINGS', style: textTheme.titleMedium),
            if (_bookings.isEmpty)
              Text(
                'No past bookings yet.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            else
              ..._bookings.map((b) => Text(
                    '#${b.bookingNumber} - ${b.summary} (£${b.total.toStringAsFixed(2)})',
                    style: textTheme.bodyMedium,
                  )),
          ],
        ),
      ),
    );
  }
}
