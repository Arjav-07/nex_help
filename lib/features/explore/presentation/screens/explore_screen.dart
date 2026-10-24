import 'package:flutter/material.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Center(
          child: Text('Explore — coming soon',
              style: AppTextStyles.bodyLarge)),
    );
  }
}
