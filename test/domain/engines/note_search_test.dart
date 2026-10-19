import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/note_search.dart';
import 'package:sela/domain/entities/item.dart';

Item note(
  String id,
  String title, {
  String body = '',
  List<String> tags = const [],
  int day = 1,
}) => Item(
  id: id,
  type: ItemType.note,
  title: title,
  body: body,
  tags: tags,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, day),
);

void main() {
  final notes = [
    note(
      'a',
      'Docker tips',
      body: 'Use multi-stage builds',
      tags: ['dev'],
      day: 2,
    ),
    note('b', 'Groceries', body: 'milk, eggs', tags: ['home'], day: 5),
    note(
      'c',
      'Lecture recap',
      body: 'Docker compose demo',
      tags: ['swe403', 'dev'],
      day: 3,
    ),
  ];

  List<String> ids(String q) => [for (final n in searchNotes(notes, q)) n.id];

  test('empty query returns all, most recently updated first', () {
    expect(ids(''), ['b', 'c', 'a']);
    expect(ids('   '), ['b', 'c', 'a']);
  });

  test('matches title and body, case-insensitive', () {
    expect(ids('docker'), ['c', 'a']);
    expect(ids('MILK'), ['b']);
  });

  test('#tag matches tags exactly', () {
    expect(ids('#dev'), ['c', 'a']);
    expect(ids('#de'), isEmpty);
    expect(ids('#SWE403'), ['c']);
  });

  test('plain words also match tags; all words must match', () {
    expect(ids('home'), ['b']);
    expect(ids('docker #swe403'), ['c']);
    expect(ids('docker milk'), isEmpty);
  });

  test('parseTags splits, strips # and drops duplicates', () {
    expect(parseTags(' #fyp, reading  Fyp,,  #'), ['fyp', 'reading']);
    expect(parseTags(''), isEmpty);
  });
}
