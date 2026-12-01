import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/app_router.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';

class IronApp extends ConsumerWidget {
  const IronApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionSyncCoordinatorProvider);
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'IRON',
      debugShowCheckedModeBanner: false,
      theme: IronTheme.light,
      routerConfig: router,
    );
  }
}
