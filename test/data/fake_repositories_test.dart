import '../helpers/fake_repositories.dart';
import 'repository_contract.dart';

void main() {
  runRepositoryContract(
    () async => RepoSet(
      items: FakeItemRepository(),
      expenses: FakeExpenseRepository(),
      schedule: FakeScheduleRepository(),
      rules: FakeRulesRepository(),
      settings: FakeSettingsRepository(),
      feedback: FakeSuggestionFeedbackRepository(),
    ),
  );
}
