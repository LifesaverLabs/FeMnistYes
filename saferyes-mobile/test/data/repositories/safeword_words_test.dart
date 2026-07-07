// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/repositories/settings_store.dart';

void main() {
  late AppDatabase db;
  late SafewordWordsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SafewordWordsStore(SettingsStore(db));
  });

  tearDown(() => db.close());

  group('SafewordWordsStore', () {
    test('loads the prototype defaults before any confirmation', () async {
      final words = await store.load();
      expect(words.yellow, kDefaultYellowSafeword);
      expect(words.red, kDefaultRedSafeword);
    });

    test('round-trips confirmed words (trimmed)', () async {
      await store.save(yellow: '  Pineapple ', red: 'Mayday  ');
      final words = await store.load();
      expect(words.yellow, 'Pineapple');
      expect(words.red, 'Mayday');
    });

    test('an empty stored value falls back to the default', () async {
      await store.save(yellow: '', red: 'Mayday');
      final words = await store.load();
      expect(words.yellow, kDefaultYellowSafeword);
      expect(words.red, 'Mayday');
    });

    test('re-saving replaces the previous words', () async {
      await store.save(yellow: 'Pineapple', red: 'Mayday');
      await store.save(yellow: 'Amber', red: 'Full stop');
      final words = await store.load();
      expect(words.yellow, 'Amber');
      expect(words.red, 'Full stop');
    });
  });
}
