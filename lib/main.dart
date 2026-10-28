import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const envUrl = String.fromEnvironment('NEXT_PUBLIC_SUPABASE_URL');
  const fallbackUrl = String.fromEnvironment('SUPABASE_URL');
  final supabaseUrl = envUrl.isNotEmpty
      ? envUrl
      : (fallbackUrl.isNotEmpty
          ? fallbackUrl
          : 'https://pnujfcmabqngywaaxpeq.supabase.co');

  const envKey = String.fromEnvironment('NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY');
  const fallbackKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  final supabaseAnonKey = envKey.isNotEmpty
      ? envKey
      : (fallbackKey.isNotEmpty
          ? fallbackKey
          : 'sb_publishable_iegk0Ql25jCEM5ZwCrDZWQ_ou6Bk1ZF');

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
    debug: false,
  );
  debugPrint('Supabase initialized with URL: $supabaseUrl');

  runApp(const ProviderScope(child: ConsumerApp()));
}
