import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimate_client/components/app_scaffold.dart';
import 'package:ultimate_client/components/error_listener.dart';
import 'package:ultimate_client/domain/client/client_provider.dart';
import 'package:ultimate_client/router/router.dart';
import 'package:ultimate_client/utils/theme_extensions.dart';
import 'package:uuid/uuid.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      // The player id is loaded before the first frame so the client can
      // identify itself on its very first message, and survives app restarts
      // so a reload resumes the same seat.
      overrides: [playerIdentityProvider.overrideWithValue(await _playerId())],
      child: const MainApp(),
    ),
  );
}

Future<String> _playerId() async {
  final preferences = await SharedPreferences.getInstance();
  final existing = preferences.getString(Client.playerIdKey);
  if (existing != null && existing.isNotEmpty) return existing;

  final created = const Uuid().v4();
  await preferences.setString(Client.playerIdKey, created);
  return created;
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  static const brightness = Brightness.dark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      routerConfig: router.config(),
      theme: buildTheme(brightness),
      builder: (context, child) => AppScaffold(
        child: ErrorListener(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
