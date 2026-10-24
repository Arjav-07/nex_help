import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Column(
        children: [
          const SizedBox(height: 32),
          ListTile(
            leading: const Icon(
                Icons.logout, color: AppColors.error),
            title: Text('Sign Out',
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.error)),
            onTap: () =>
                Supabase.instance.client.auth.signOut(),
          ),
        ],
      ),
    );
  }
}
