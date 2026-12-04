import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:super_simple_accountant/data_sources/entry_local_data_source.dart';
import 'package:super_simple_accountant/data_sources/entry_remote_data_source.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/services/connectivity_service.dart';

@lazySingleton
class EntryRepository {
  final EntryRemoteDataSource entryRemoteDataSource;
  final EntryLocalDataSource entryLocalDataSource;
  final ConnectivityService connectivityService;

  EntryRepository({
    required this.entryRemoteDataSource,
    required this.entryLocalDataSource,
    required this.connectivityService,
  });

  Future<void> syncLocalEntriesToRemote(String userId) async {
    try {
      debugPrint('Syncing local entries to remote...');

      if (!await connectivityService.hasInternetConnection()) return;

      final localEntries = await entryLocalDataSource.getEntries();

      for (final entry in localEntries) {
        if (entry.isSynced) continue;

        final entryWithUser = _ensureUserId(entry, userId);

        try {
          await entryRemoteDataSource.createEntry(entryWithUser);

          if (entry.userId != entryWithUser.userId) {
            await entryLocalDataSource.saveEntry(
              entryWithUser.copyWith(isSynced: true),
            );
          } else {
            await entryLocalDataSource.markEntrySynced(entryWithUser);
          }
        } catch (e) {
          continue;
        }
      }
    } catch (e, stack) {
      debugPrint('Error syncing local entries to remote: $e');
      _recordError(e, stack);
    }
  }

  Future<void> saveEntry({
    required Entry entry,
    required bool isPlusUser,
  }) async {
    await entryLocalDataSource.saveEntry(entry.copyWith(isSynced: false));

    if (await connectivityService.hasInternetConnection() && isPlusUser) {
      try {
        await entryRemoteDataSource.createEntry(entry);
        await entryLocalDataSource.markEntrySynced(entry);
      } catch (e) {
        // Local save succeeded; entry stays marked unsynced for later retry.
      }
    }
  }

  Future<void> updateEntry({
    required Entry entry,
    required bool isPlusUser,
  }) async {
    await saveEntry(entry: entry, isPlusUser: isPlusUser);
  }

  Future<void> deleteEntry({
    required Entry entry,
    required bool isPlusUser,
  }) async {
    await entryLocalDataSource.deleteEntry(entry);

    if (await connectivityService.hasInternetConnection() && isPlusUser) {
      try {
        await entryRemoteDataSource.deleteEntry(entry);
      } catch (e) {
        // Local delete succeeded.
      }
    }
  }

  Future<List<Entry>> getEntries({
    String? userId,
    required bool isPlusUser,
  }) async {
    try {
      final hasInternetConnection =
          await connectivityService.hasInternetConnection();

      final shouldFetchRemote =
          hasInternetConnection && userId != null && isPlusUser;

      if (shouldFetchRemote) {
        try {
          final remoteEntries =
              await entryRemoteDataSource.getAllEntries(userId: userId);

          await entryLocalDataSource.mergeRemoteEntries(remoteEntries);

          return await entryLocalDataSource.getEntries();
        } catch (e) {
          return await entryLocalDataSource.getEntries();
        }
      }

      return await entryLocalDataSource.getEntries();
    } catch (err, stack) {
      _recordError('Error getting entries: $err', stack);
      rethrow;
    }
  }

  Entry _ensureUserId(Entry entry, String userId) {
    final existingUserId = entry.userId;

    if (existingUserId != null && existingUserId.isNotEmpty) {
      return entry;
    }

    return entry.copyWith(userId: userId);
  }

  void _recordError(Object error, StackTrace stack) {
    if (Firebase.apps.isNotEmpty) {
      FirebaseCrashlytics.instance.recordError(error, stack);
    }
  }
}
