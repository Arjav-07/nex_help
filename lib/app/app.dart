import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexhelp_ui/nexhelp_ui.dart';
import 'router/app_router.dart';

class ConsumerApp extends ConsumerWidget {
  const ConsumerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'NexHelp',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: const Locale('en', 'US'),
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('en', 'IN'),
      ],
    );
  }
}
