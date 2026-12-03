import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/async_states.dart';
import '../../../domain/engines/global_search.dart';
import '../../../domain/engines/inbox_queries.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../items/providers.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../schedule/providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();
  SearchScope _scope = SearchScope.all;
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final data = ref.watch(itemsProvider);
    final courses = ref.watch(coursesProvider).value ?? const [];
    final results = searchItems(
      data.value ?? const [],
      _query.text,
      scope: _scope,
      courses: courses,
    );
    String scopeName(SearchScope scope) => switch (scope) {
      SearchScope.all => l10n.searchAll,
      SearchScope.task => l10n.searchTasks,
      SearchScope.event => l10n.searchEvents,
      SearchScope.note => l10n.searchNotes,
    };
    Widget title(Item item) {
      final text = item.title;
      final query = _query.text.trim();
      final index = text.toLowerCase().indexOf(query.toLowerCase());
      if (index < 0 ||
          query.isEmpty ||
          text.toLowerCase().length != text.length ||
          query.toLowerCase().length != query.length) {
        return Text(text);
      }
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(text: text.substring(0, index)),
            TextSpan(
              text: text.substring(index, index + query.length),
              style: TextStyle(backgroundColor: t.brandSoft),
            ),
            TextSpan(text: text.substring(index + query.length)),
          ],
        ),
      );
    }

    String details(Item item) {
      final date = item.type == ItemType.note ? item.updatedAt : taskDate(item);
      final meta = <String>[
        if (item.done) l10n.inboxCompleted,
        if (date != null) Fmt.date(context, LocalDate.fromDateTime(date)),
        if (item.type == ItemType.event && item.startAt != null)
          MinutesOfDay.format(MinutesOfDay.fromDateTime(item.startAt!)),
        if (item.location != null) item.location!,
        ...item.tags.map((t) => '#$t'),
        for (final course in courses.where((c) => c.id == item.courseId))
          course.code,
      ];
      final body = item.body.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (item.type == ItemType.note && body.isNotEmpty) {
        meta.add(body.length > 140 ? '${body.substring(0, 140)}…' : body);
      }
      return meta.join(' · ');
    }

    final entries = <Object>[
      l10n.searchResults(results.length),
      for (final type in [ItemType.task, ItemType.event, ItemType.note])
        if (results.any((i) => i.type == type)) ...[
          type,
          ...results.where((i) => i.type == type),
        ],
    ];
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => context.go(
            GoRouterState.of(context).uri.queryParameters['from'] == 'tasks'
                ? AppRoutes.tasks
                : AppRoutes.today,
          ),
        ),
        title: Text(l10n.searchTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(SelaSpacing.lg),
            child: Column(
              children: [
                TextField(
                  key: const ValueKey('globalSearchField'),
                  controller: _query,
                  maxLength: 200,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.actionCancel,
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(_query.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: SelaSpacing.md),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: SelaSpacing.sm,
                    runSpacing: SelaSpacing.sm,
                    children: [
                      for (final scope in SearchScope.values)
                        ChoiceChip(
                          key: ValueKey('searchScope-${scope.name}'),
                          showCheckmark: false,
                          label: Text(scopeName(scope)),
                          selected: _scope == scope,
                          onSelected: (_) => setState(() => _scope = scope),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: !data.hasValue
                ? (data.hasError
                      ? ErrorState(onRetry: () => ref.invalidate(itemsProvider))
                      : const LoadingState())
                : _query.text.trim().isEmpty || results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(SelaSpacing.lg),
                      child: Text(
                        _query.text.trim().isEmpty
                            ? l10n.searchIntro
                            : l10n.searchNoResults,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      SelaSpacing.lg,
                      0,
                      SelaSpacing.lg,
                      SelaSpacing.lg,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      if (entry is String) {
                        return Text(entry, style: TextStyle(color: t.inkMuted));
                      }
                      if (entry is ItemType) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: SelaSpacing.md,
                          ),
                          child: Text(
                            scopeName(SearchScope.values.byName(entry.name)),
                            style: SelaType.display(17, color: t.inkMuted),
                          ),
                        );
                      }
                      final item = entry as Item;
                      final type = item.type;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
                        child: Card(
                          child: ListTile(
                            key: ValueKey('searchResult-${item.id}'),
                            leading: Icon(switch (type) {
                              ItemType.task => Icons.check_circle_outline,
                              ItemType.event => Icons.event_outlined,
                              _ => Icons.sticky_note_2_outlined,
                            }),
                            title: title(item),
                            subtitle: Text(details(item)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              if (type == ItemType.note) {
                                context.push(AppRoutes.note(item.id));
                              } else {
                                showItemEditor(context, item: item);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
