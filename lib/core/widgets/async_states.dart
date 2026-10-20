import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'sela_mascot.dart';

/// Centered spinner while a screen's data loads.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// A friendly "couldn't load" message with an optional retry button.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SelaSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SelaMascot(mood: SelaMood.night, size: SelaMascotSize.card),
            const SizedBox(height: SelaSpacing.lg),
            Text(
              l10n.loadError,
              key: const ValueKey('loadError'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: t.inkMuted),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: SelaSpacing.lg),
              FilledButton.tonal(
                onPressed: onRetry,
                child: Text(l10n.actionRetry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows [data] once [value] has a value; a spinner while loading and an
/// [ErrorState] (with [onRetry]) when it failed with nothing to show.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T value) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final v = value;
    if (v.hasValue) return data(v.requireValue);
    if (v.hasError) return ErrorState(onRetry: onRetry);
    return const LoadingState();
  }
}
