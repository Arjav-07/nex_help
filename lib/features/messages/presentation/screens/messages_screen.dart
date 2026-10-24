import 'package:flutter/material.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: Center(
          child: Text('Messages — coming soon',
              style: AppTextStyles.bodyLarge)),
    );
  }
}
