// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/db/app_database.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/flic/flic_sync_handler.dart';

void main() {
  late AppDatabase db;
  late SettingsStore store;
  late FlicConfigRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SettingsStore(db);
    repo = FlicConfigRepository(store);
  });

  tearDown(() async {
    await repo.dispose();
    await db.close();
  });

  test(
    'persists my + partner buttons; allButtons is the union by uuid',
    () async {
      await repo.addMyButton(const FlicButtonRef(uuid: 'A', label: 'Our bed'));
      await repo.addMyButton(const FlicButtonRef(uuid: 'A')); // dup ignored
      await repo.setPartnerButtons(<FlicButtonRef>[
        const FlicButtonRef(uuid: 'B', label: 'Cabin'),
      ]);

      expect((await repo.myButtons()).map((final b) => b.uuid), <String>['A']);
      expect((await repo.partnerButtons()).map((final b) => b.uuid), <String>[
        'B',
      ]);
      expect(
        (await repo.allButtons()).map((final b) => b.uuid).toSet(),
        <String>{'A', 'B'},
      );
    },
  );

  test('survives a fresh repository instance (persisted)', () async {
    await repo.addMyButton(const FlicButtonRef(uuid: 'A', label: 'Our bed'));
    final FlicConfigRepository reopened = FlicConfigRepository(store);
    expect((await reopened.myButtons()).single.label, 'Our bed');
    await reopened.dispose();
  });

  test("sync handler applies a partner's inbound buttons", () async {
    final FlicSyncHandler handler = FlicSyncHandler(repo);
    handler.applyRemote(<String, Object?>{
      'buttons': <Object?>[
        <String, Object?>{'uuid': 'B', 'label': 'Cabin'},
        <String, Object?>{'uuid': 'C'},
      ],
    });
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(
      (await repo.partnerButtons()).map((final b) => b.uuid).toSet(),
      <String>{'B', 'C'},
    );
    await handler.dispose();
  });

  test('a malformed inbound payload is ignored', () async {
    final FlicSyncHandler handler = FlicSyncHandler(repo);
    handler.applyRemote(<String, Object?>{'buttons': 'not a list'});
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(await repo.partnerButtons(), isEmpty);
    await handler.dispose();
  });
}
