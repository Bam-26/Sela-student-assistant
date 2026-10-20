import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/engines/rule_extractor.dart';
import '../../domain/entities/rule.dart';
import '../../domain/entities/rules_doc.dart';

/// The "My Rules" note (null until first saved).
final rulesDocProvider = StreamProvider<RulesDoc?>(
  (ref) => ref.watch(rulesRepositoryProvider).watch(),
);

/// The saved rules, structured. Empty while loading or when unsaved.
final extractedRulesProvider = Provider<ExtractedRules>((ref) {
  final markdown = ref.watch(rulesDocProvider).value?.markdown;
  return markdown == null ? ExtractedRules.empty : extractRules(markdown);
});
