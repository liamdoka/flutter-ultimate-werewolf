import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_client/domain/client/client_provider.dart';

/// Shows the last message the server rejected as a snack bar.
///
/// Sits above the router so it works on every screen. The message is cleared as
/// soon as it is shown, so a rebuild does not show it twice.
class ErrorListener extends ConsumerWidget {
  const ErrorListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(clientProvider.select((client) => client.error), (_, error) {
      if (error == null) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));

      ref.read(clientProvider.notifier).clearError();
    });

    return child;
  }
}
