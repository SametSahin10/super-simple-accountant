import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:super_simple_accountant/data_sources/entry_local_data_source.dart';
import 'package:super_simple_accountant/data_sources/local_database.dart';
import 'package:super_simple_accountant/data_sources/shared_preferences_entry_migrator.dart';
import 'package:super_simple_accountant/models/category.dart';
import 'package:super_simple_accountant/models/entry.dart';

void main() {
  sqfliteFfiInit();

  late LocalDatabase localDatabase;
  late EntryLocalDataSource dataSource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    localDatabase = LocalDatabase(
      databaseFactory: databaseFactoryFfi,
      overridePath: inMemoryDatabasePath,
    );
    dataSource = EntryLocalDataSource.forTesting(localDatabase: localDatabase);
  });

  tearDown(() async {
    await localDatabase.close();
  });

  test('saveEntry upserts and getEntries orders by createdAt DESC', () async {
    final older = Entry(
      id: 'entry-1',
      amount: -12.50,
      createdAt: DateTime(2026, 1, 1, 10),
      description: 'Lunch',
      category: Category(id: 1, name: 'Food & Drinks'),
      source: const EntrySource.basic(),
      isSynced: false,
    );

    final newer = Entry(
      id: 'entry-2',
      amount: 1500.00,
      createdAt: DateTime(2026, 1, 2, 9),
      description: 'Freelance',
      source: const EntrySource.basic(),
      isSynced: false,
    );

    await dataSource.saveEntry(older);
    await dataSource.saveEntry(newer);
    await dataSource.saveEntry(older.copyWith(amount: -14.25));

    final entries = await dataSource.getEntries();

    expect(entries.length, 2);
    expect(entries[0].id, 'entry-2');
    expect(entries[1].id, 'entry-1');
    expect(entries[1].amount, -14.25);
    expect(entries[1].category?.name, 'Food & Drinks');
  });

  test('markEntrySynced updates row in place without duplicating', () async {
    final entry = Entry(
      id: 'sync-1',
      amount: -25.0,
      createdAt: DateTime(2026, 2, 1),
      description: 'Groceries',
      isSynced: false,
    );

    await dataSource.saveEntry(entry);
    await dataSource.markEntrySynced(entry);

    final entries = await dataSource.getEntries();

    expect(entries.length, 1);
    expect(entries.first.id, 'sync-1');
    expect(entries.first.isSynced, isTrue);
  });

  test(
    'mergeRemoteEntries preserves unsynced local entries and updates synced ones',
    () async {
      final staleSynced = Entry(
        id: 'remote-deleted',
        amount: -10.0,
        createdAt: DateTime(2026, 2, 1),
        description: 'Old synced',
        isSynced: true,
      );

      final localUnsynced = Entry(
        id: 'offline-unsynced',
        amount: -8.75,
        createdAt: DateTime(2026, 2, 3),
        description: 'Offline coffee',
        isSynced: false,
      );

      final remoteUpdated = Entry(
        id: 'remote-kept',
        amount: -45.0,
        createdAt: DateTime(2026, 2, 2),
        description: 'Updated on another device',
        userId: 'user-1',
        isSynced: true,
      );

      await dataSource.saveEntry(staleSynced);
      await dataSource.saveEntry(localUnsynced);

      await dataSource.mergeRemoteEntries([remoteUpdated]);

      final entries = await dataSource.getEntries();
      final ids = entries.map((e) => e.id).toList();

      expect(ids, ['offline-unsynced', 'remote-kept']);
      expect(
        entries.firstWhere((e) => e.id == 'offline-unsynced').isSynced,
        isFalse,
      );
      expect(
        entries.firstWhere((e) => e.id == 'remote-kept').isSynced,
        isTrue,
      );
    },
  );

  test(
    'migrates legacy SharedPreferences entries once and skips corrupt items',
    () async {
      final legacyWithId = Entry(
        id: 'legacy-1',
        amount: -19.99,
        createdAt: DateTime(2025, 12, 20),
        description: 'Legacy item',
        isSynced: false,
      );

      final legacyWithoutId = Entry(
        id: null,
        amount: 250.0,
        createdAt: DateTime(2025, 12, 21),
        description: 'No ID item',
        isSynced: false,
      );

      SharedPreferences.setMockInitialValues({
        SharedPreferencesEntryMigrator.legacyEntriesKey: [
          jsonEncode(legacyWithId.toJson()),
          'not-valid-json{{{',
          jsonEncode(legacyWithoutId.toJson()),
        ],
      });

      final entriesFirstRead = await dataSource.getEntries();

      expect(entriesFirstRead.length, 2);
      expect(entriesFirstRead[0].description, 'No ID item');
      expect(entriesFirstRead[0].id, isNotEmpty);
      expect(entriesFirstRead[1].id, 'legacy-1');

      final prefs = await SharedPreferences.getInstance();

      expect(
        prefs.getBool(SharedPreferencesEntryMigrator.migrationDoneKey),
        isTrue,
      );
      expect(
        prefs.getStringList(SharedPreferencesEntryMigrator.legacyEntriesKey),
        isNull,
      );

      // Re-instantiating with migration flag set should be idempotent.
      final secondDataSource =
          EntryLocalDataSource.forTesting(localDatabase: localDatabase);
      final entriesSecondRead = await secondDataSource.getEntries();

      expect(entriesSecondRead.length, 2);
    },
  );
}
