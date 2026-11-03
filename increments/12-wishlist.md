# Increment 12 — Someday becomes Wishlist (things + activities)

Read first: `CLAUDE.md`, `design-system/sela/MASTER.md`, `docs/DESIGN.md`, `docs/DECISIONS.md`
(01-data, 04-today, 06-smart-input, 07-suggestions-rules, 09-money-polish). Use the
**ui-ux-pro-max** skill for targeted searches only (`--domain ux`), keep Sela's palette.

## Rules for this run (token saving)
- Do NOT run `flutter analyze`, `flutter test`, `flutter build` or `flutter run`.
  `flutter gen-l10n` and `dart run build_runner build` (Drift codegen) are allowed.
- Read only files you need to change. No new test suites; adjust existing tests that would
  obviously break, without running them. Add small pure-Dart unit tests only for new parser
  cues and the migration mapping.
- Final report: changed files + what to check manually. One commit at the end.

## Why
The "Someday / Nanti" tab is really a wishlist. The user wants it to hold two kinds of wishes:
**things to buy** and **activities to do**, so each can connect to the right part of Sela.

## Behaviour

### Two kinds
| | Thing (Barang) | Activity (Kegiatan) |
|---|---|---|
| Example | "Mechanical keyboard", "Sepatu lari" | "Coba cafe Y", "Belajar Docker", "Nonton di bioskop" |
| Extra fields (all optional) | price (amount + currency), link (URL), note | place, duration estimate, note |
| Done action | **"Bought"** → offers to log an expense with the price (prefilled sheet, user confirms) and marks it bought | **"Plan it"** → pick date/time → becomes a task/event (existing promote flow) |
| Sela suggestions | never suggested in free slots | offered in free slots exactly like Someday today (needs = duration or 30 min) |

Existing someday items migrate to **Activity** (that is how they are used today).

### Screen (tab label EN "Wishlist", ID "Wishlist"; keep route path)
- Top: segmented control **All · Things · Activities** (default All).
- Things show price on the right (formatted with `Fmt.money`); header line under the
  segmented control: "Things total: RM 540" (settings currency only, same rule as Money).
- Activities show place and/or duration as a muted line.
- Each row: leading kind icon in a tinted circle (Things = bubblegum `shopping_bag_outlined`,
  Activities = mint `explore_outlined`), title, meta line, trailing action
  ("Bought" / "Plan it") as a 48 dp tappable text button.
- Optional priority: a star toggle (wanted most). Starred rows sort first, then newest.
- Swipe left = delete with Undo snackbar (same as Money). Tap = edit sheet.
- Bought things move to a collapsed "Bought" section at the bottom (last 30 days), not deleted.
- Empty state: mascot + "Things you want, places you want to go — park them here." +
  2 example chips that prefill the input bar.
- Add: FAB "+" opens the edit sheet with a Thing/Activity toggle at the top.

### Smart input cues (local parser, EN/ID/MS)
- Thing: `pengen beli`, `mau beli`, `wishlist`, `want to buy`, `nak beli` → Thing.
  A money amount in the same sentence = price (NOT an expense):
  "pengen beli keyboard 350rb" → Thing "keyboard", price 350000 IDR / or settings currency.
  Without a buy-wish cue, "beli keyboard 350rb" stays an expense (current behaviour).
- Activity: existing someday cues (`nanti`, `someday`, `kapan-kapan`, `suatu saat`) plus
  `pengen coba`, `mau coba`, `want to try`, `nak cuba` → Activity. `di X` / `at X` → place.
- Preview card shows "Wishlist · Thing · RM350" or "Wishlist · Activity · Cafe Y".

## Data
- Keep `items.type = someday` (no new type, so timeline/suggestion code keeps working).
- Add nullable columns to `items`: `wishKind` (thing|activity), `priceMinor` (int),
  `priceCurrency` (text), `link` (text), `starred` (bool, default false), `boughtAt` (epoch ms).
  Reuse existing `location` for place and `estimateMinutes` for duration.
- Drift: bump `schemaVersion`, add a migration (`addColumn` for each), and set
  `wishKind = 'activity'` for existing someday rows. Commit the regenerated `database.g.dart`.
- Domain `Item` gets the new fields + `copyWith` with the `unset` sentinel.
- Backup JSON: write the new fields; when importing a version-1 file without them, default to
  activity / not starred. Keep `version: 1` if old files still import, otherwise bump to 2 and
  accept both.
- Suggestion engine: only `wishKind == activity` (or null) someday items are candidates.

## Done when
- Wishlist tab with All/Things/Activities, Bought flow logs an expense after confirmation,
  Plan it promotes an activity, parser cues work, migration keeps old someday items.
- EN + ID strings in ARB; touch targets ≥ 48 dp; no emoji icons; works at 360 dp / scale 1.3.
- Decisions appended to `docs/DECISIONS.md` with tag `[12-wishlist]`.
- Commit: `feat(wishlist): things + activities wishlist replacing Someday`.
