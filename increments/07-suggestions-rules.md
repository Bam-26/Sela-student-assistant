# Increment 07 — My Rules + Sela suggests

## Do
1. `rule_extractor.dart` (pure Dart): markdown → `ExtractedRules` { minBlocks: [(keyword/tag, minutes)],
   noMealSuggestionUnderMinutes?, quietAfter?, quietBefore?, unrecognized: [lines] } with EN + ID
   phrasings, e.g.:
   - "Paper/report writing needs at least 2 hours" / "kalo buat paper minimal 2 jam" → minBlock(paper|report, 120)
   - "If a gap is only 1 hour, don't suggest eating" / "kalo ada jeda satu jam jangan kasih suggest makan"
     → noMealSuggestionUnder(61+) (interpret "only 1 hour" as: gaps ≤ 60 → no meal; store 75 default if vague)
   - "No study suggestions after 22:00" / "jangan suggest belajar setelah jam 10 malam" → quietAfter 22:00
   Number words: satu/dua/tiga/one/two/three/setengah/half.
2. My Rules screen (More → My Rules): markdown editor + preview; under each line a ✓ chip with what Sela
   understood ("Min 2h for: paper, report") or nothing. Prefill with SPEC F8 examples on first open.
3. `suggestion_engine.dart` (pure Dart) per ARCHITECTURE.md: inputs = date, now, free slots, tasks,
   someday items, rules, today's feedback → ranked `Suggestion`s {slot, item?, kind (doTask|someday|meal|rest),
   reason text key + args, needsMinutes}. Respect minBlocks (task title/tags contain keyword → needs ≥ N),
   quiet hours, meal rule, slots ≥ 15 min, skip dismissed today.
4. Floating Sela card on Today (DESIGN): mascot (focus mood), slot text, suggestion text, check mark
   "needs 2h ✓", buttons Put it here (MOVE: set task startAt/endAt = slot start + needed), Later, Dismiss,
   "›" to cycle. Card animates in; hidden when no suggestions.
5. Persist feedback in SuggestionFeedbackRepository.

## Tests
- Rule extractor: ≥ 15 phrasing cases EN/ID incl. the three examples above and unrecognized lines.
- Suggestion engine: 1h slot + paper task needing 2h → not suggested; 2h slot → suggested;
  1h slot at 12:00 → no meal suggestion; 90 min slot at 12:30 → meal allowed; quiet after 22:00
  blocks evening study; dismissed task not re-suggested today; urgency ordering; someday fallback.
- Widget: card shows on Today with fake data; "Put it here" moves task into the slot (repo updated,
  card advances); "Dismiss" hides it.

## Out of scope
Notifications.
