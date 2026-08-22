import 'package:flutter/material.dart';

import '../../core/error/display_error.dart';

class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    required this.onRetry,
    this.error,
    this.message,
  }) : assert(error != null || message != null);

  final Object? error;
  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final display = error != null
        ? DisplayError.of(error!)
        : DisplayError(
            kind: ErrorKind.other,
            title: 'Terjadi kesalahan',
            message: message!,
          );
    final icon = switch (display.kind) {
      ErrorKind.offline => Icons.wifi_off_outlined,
      ErrorKind.server => Icons.cloud_off_outlined,
      ErrorKind.other => Icons.error_outline,
    };

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40),
          const SizedBox(height: 12),
          Text(
            display.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(display.message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Coba Lagi'),
            ),
          ],
        ],
      ),
    );
  }
}
