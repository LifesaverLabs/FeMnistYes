// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';

void main() {
  late AppDatabase db;
  late SettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
  });

  tearDown(() => db.close());

  test('bool round-trips with a fallback for unset keys', () async {
    expect(await store.getBool('practice'), isFalse);
    expect(await store.getBool('practice', fallback: true), isTrue);

    await store.setBool('practice', value: true);
    expect(await store.getBool('practice'), isTrue);

    await store.setBool('practice', value: false);
    expect(await store.getBool('practice'), isFalse);
  });

  test('string and int round-trip and overwrite', () async {
    expect(await store.getString('plan'), isNull);
    await store.setString('plan', 'primary');
    expect(await store.getString('plan'), 'primary');
    await store.setString('plan', 'secondary');
    expect(await store.getString('plan'), 'secondary');

    expect(await store.getInt('pulseInterval', fallback: 5), 5);
    await store.setInt('pulseInterval', 10);
    expect(await store.getInt('pulseInterval'), 10);
  });

  test('remove clears a key back to the fallback', () async {
    await store.setBool('practice', value: true);
    await store.remove('practice');
    expect(await store.getBool('practice'), isFalse);
  });
}
