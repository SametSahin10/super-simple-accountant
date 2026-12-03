import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart';
import 'package:super_simple_accountant/data_sources/local_database.dart';
import 'package:super_simple_accountant/data_sources/shared_preferences_entry_migrator.dart';
import 'package:super_simple_accountant/models/category.dart' as model;
import 'package:super_simple_accountant/models/entry.dart';
import 'package:uuid/uuid.dart';

@lazySingleton
class EntryLocalDataSource {
  final LocalDatabase _localDatabase;
  final SharedPreferencesEntryMigrator _migrator;
  final Uuid _uuid;

  Future<Database>? _readyDatabaseFuture;

  EntryLocalDataSource()
      : _localDatabase = LocalDatabase(),
        _migrator = SharedPreferencesEntryMigrator(),
        _uuid = const Uuid();

  @visibleForTesting
  EntryLocalDataSource.forTesting({
    required LocalDatabase localDatabase,
    SharedPreferencesEntryMigrator? migrator,
    Uuid? uuid,
  })  : _localDatabase = localDatabase,
        _migrator = migrator ?? SharedPreferencesEntryMigrator(),
        _uuid = uuid ?? const Uuid();

  Future<Database> _getReadyDatabase() {
    _readyDatabaseFuture ??= _initAndMigrate();
    return _readyDatabaseFuture!;
  }

  Future<Database> _initAndMigrate() async {
    final db = await _localDatabase.database;
    await _migrator.migrateIfNeeded(db, _entryToRow);
    return db;
  }

  Future<void> saveEntry(Entry entry) async {
    final db = await _getReadyDatabase();
    final normalizedEntry = _withNormalizedId(entry);

    await db.insert(
      LocalDatabase.entriesTable,
      _entryToRow(normalizedEntry),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteEntry(Entry entry) async {
    final entryId = entry.id;

    if (entryId == null || entryId.isEmpty) return;

    final db = await _getReadyDatabase();

    await db.delete(
      LocalDatabase.entriesTable,
      where: 'id = ?',
      whereArgs: [entryId],
    );
  }

  Future<List<Entry>> getEntries() async {
    final db = await _getReadyDatabase();

    final rows = await db.query(
      LocalDatabase.entriesTable,
      orderBy: 'created_at DESC',
    );

    final entries = <Entry>[];

    for (final row in rows) {
      try {
        entries.add(_rowToEntry(row));
      } catch (error, stackTrace) {
        _recordRowError(error, stackTrace, row);
      }
    }

    return entries;
  }

  Future<void> markEntrySynced(Entry entry) async {
    final db = await _getReadyDatabase();
    final entryId = entry.id;

    if (entryId == null || entryId.isEmpty) {
      await saveEntry(entry.copyWith(isSynced: true));
      return;
    }

    final updatedCount = await db.update(
      LocalDatabase.entriesTable,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [entryId],
    );

    if (updatedCount == 0) {
      await saveEntry(entry.copyWith(isSynced: true));
    }
  }

  Future<void> mergeRemoteEntries(List<Entry> remoteEntries) async {
    final db = await _getReadyDatabase();

    final remoteIds = remoteEntries
        .map((entry) => entry.id)
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet();

    await db.transaction((txn) async {
      final syncedRows = await txn.query(
        LocalDatabase.entriesTable,
        columns: ['id'],
        where: 'is_synced = ?',
        whereArgs: [1],
      );

      for (final row in syncedRows) {
        final localId = row['id'] as String?;

        if (localId != null && !remoteIds.contains(localId)) {
          await txn.delete(
            LocalDatabase.entriesTable,
            where: 'id = ?',
            whereArgs: [localId],
          );
        }
      }

      for (final remoteEntry in remoteEntries) {
        final normalizedEntry = _withNormalizedId(
          remoteEntry.copyWith(isSynced: true),
        );

        await txn.insert(
          LocalDatabase.entriesTable,
          _entryToRow(normalizedEntry),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> clearEntries() async {
    final db = await _getReadyDatabase();
    await db.delete(LocalDatabase.entriesTable);
  }

  Entry _withNormalizedId(Entry entry) {
    final existingId = entry.id;

    if (existingId != null && existingId.isNotEmpty) {
      return entry;
    }

    return entry.copyWith(id: _uuid.v4());
  }

  Map<String, Object?> _entryToRow(Entry entry) {
    final categoryJson =
        entry.category != null ? jsonEncode(entry.category!.toJson()) : null;

    final sourceJson =
        entry.source != null ? jsonEncode(entry.source!.toJson()) : null;

    return {
      'id': entry.id,
      'amount': entry.amount,
      'created_at': entry.createdAt.toIso8601String(),
      'description': entry.description,
      'category_json': categoryJson,
      'source_json': sourceJson,
      'user_id': entry.userId,
      'is_synced': entry.isSynced ? 1 : 0,
    };
  }

  Entry _rowToEntry(Map<String, Object?> row) {
    final categoryJsonString = row['category_json'] as String?;
    final sourceJsonString = row['source_json'] as String?;

    final category = categoryJsonString != null
        ? model.Category.fromJson(
            jsonDecode(categoryJsonString) as Map<String, dynamic>,
          )
        : null;

    final source = sourceJsonString != null
        ? EntrySource.fromJson(
            jsonDecode(sourceJsonString) as Map<String, dynamic>,
          )
        : null;

    return Entry(
      id: row['id'] as String?,
      amount: (row['amount'] as num).toDouble(),
      createdAt: DateTime.parse(row['created_at'] as String),
      description: row['description'] as String?,
      category: category,
      source: source,
      userId: row['user_id'] as String?,
      isSynced: (row['is_synced'] as int? ?? 0) == 1,
    );
  }

  void _recordRowError(
    Object error,
    StackTrace stackTrace,
    Map<String, Object?> row,
  ) {
    debugPrint('Failed to parse SQLite row: $error');

    if (Firebase.apps.isNotEmpty) {
      FirebaseCrashlytics.instance.recordError(
        'Failed to parse SQLite row: $error. Row: $row',
        stackTrace,
      );
    }
  }
}
