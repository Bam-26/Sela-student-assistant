import '../entities/rules_doc.dart';

/// The single "My Rules" document. Null until the user (or the rules
/// screen's prefill) saves it.
abstract interface class RulesRepository {
  Stream<RulesDoc?> watch();

  Future<RulesDoc?> load();

  Future<void> save(RulesDoc doc);

  /// Removes the document (backup import without rules).
  Future<void> clear();
}
