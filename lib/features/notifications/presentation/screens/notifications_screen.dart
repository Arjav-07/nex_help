import 'package:flutter/material.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Center(
          child: Text('Notifications — coming soon',
              style: AppTextStyles.bodyLarge)),
    );
  }
}
