import 'package:flutter/material.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      body: Center(
          child: Text('Bookings — coming soon',
              style: AppTextStyles.bodyLarge)),
    );
  }
}
