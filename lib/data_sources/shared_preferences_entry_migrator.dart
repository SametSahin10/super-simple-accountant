import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:super_simple_accountant/data_sources/local_database.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:uuid/uuid.dart';

class SharedPreferencesEntryMigrator {
  static const String legacyEntriesKey = 'entries';
  static const String migrationDoneKey = 'entries_migrated_to_sqlite_v1';

  final Uuid _uuid;

  SharedPreferencesEntryMigrator({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  Future<void> migrateIfNeeded(
    Database db,
    Map<String, Object?> Function(Entry entry) toRow,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyMigrated = prefs.getBool(migrationDoneKey) ?? false;

    if (alreadyMigrated) return;

    final rawEntries = prefs.getStringList(legacyEntriesKey);

    if (rawEntries != null && rawEntries.isNotEmpty) {
      final parsedEntries = _parseLegacyEntries(rawEntries);

      await db.transaction((txn) async {
        for (final entry in parsedEntries) {
          await txn.insert(
            LocalDatabase.entriesTable,
            toRow(entry),
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      });
    }

    await prefs.setBool(migrationDoneKey, true);
    await prefs.remove(legacyEntriesKey);
  }

  List<Entry> _parseLegacyEntries(List<String> rawEntries) {
    final parsedEntries = <Entry>[];

    for (final entryJsonString in rawEntries) {
      try {
        final decoded = jsonDecode(entryJsonString) as Map<String, dynamic>;
        final entry = Entry.fromJson(decoded);
        final normalizedEntry = _ensureEntryHasId(entry);

        parsedEntries.add(normalizedEntry);
      } catch (error, stackTrace) {
        _recordParseError(error, stackTrace, entryJsonString);
      }
    }

    return parsedEntries;
  }

  Entry _ensureEntryHasId(Entry entry) {
    final existingId = entry.id;

    if (existingId != null && existingId.isNotEmpty) {
      return entry;
    }

    return entry.copyWith(id: _uuid.v4());
  }

  void _recordParseError(
    Object error,
    StackTrace stackTrace,
    String rawEntry,
  ) {
    debugPrint('Failed to migrate legacy entry: $error');

    if (Firebase.apps.isNotEmpty) {
      FirebaseCrashlytics.instance.recordError(
        'Failed to migrate legacy entry: $error. Entry: $rawEntry',
        stackTrace,
      );
    }
  }
}
