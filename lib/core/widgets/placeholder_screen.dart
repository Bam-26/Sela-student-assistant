import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'empty_state.dart';
import 'sela_mascot.dart';

/// A titled screen showing only an [EmptyState]. Replaced by real screens
/// in later increments.
class PlaceholderScreen extends ConsumerWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mood = SelaMood.forTime(ref.watch(clockProvider).now());
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(message: message, mood: mood),
    );
  }
}
