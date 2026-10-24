import 'package:flutter/material.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Text('Home — coming soon',
            style: AppTextStyles.bodyLarge),
      ),
    );
  }
}
