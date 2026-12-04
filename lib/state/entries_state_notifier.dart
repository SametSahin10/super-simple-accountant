import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:super_simple_accountant/di/di.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/models/entries_state_model.dart';
import 'package:super_simple_accountant/models/entry.dart';
import 'package:super_simple_accountant/models/monthly_summary.dart';
import 'package:super_simple_accountant/repositories/entry_repository.dart';
import 'package:super_simple_accountant/services/connectivity_service.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';
import 'package:super_simple_accountant/state/providers.dart';

part 'entries_state_notifier.g.dart';

@Riverpod(keepAlive: true)
class EntriesStateNotifier extends _$EntriesStateNotifier {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  EntriesStateModel build() {
    state = EntriesStateModel.initial();
    getEntries();

    _connectivitySubscription ??= syncEntriesWhenConnected();

    ref.listen(entitlementProvider, (previous, next) {
      if (previous != Entitlement.plus && next == Entitlement.plus) {
        _syncEntries();
      }
    });

    ref.onDispose(() {
      _connectivitySubscription?.cancel();
    });

    return state;
  }

  void getEntries() async {
    try {
      state = state.copyWith(widgetState: WidgetState.loading);
      final entryRepository = getIt<EntryRepository>();

      final userAsyncValue = await ref.read(userStreamProvider.future);
      if (!ref.mounted) return;
      final userId = userAsyncValue?.uid;

      if (userId == null && Firebase.apps.isNotEmpty) {
        FirebaseCrashlytics.instance.recordError(
          'getEntries has been called with a null user ID. This should not happen.',
          StackTrace.current,
        );
      }

      final entries = await entryRepository.getEntries(
        userId: userId,
        isPlusUser: isPlusUser(),
      );

      if (!ref.mounted) return;
      state = state.copyWith(entries: entries, widgetState: WidgetState.loaded);
    } catch (err) {
      debugPrint('Error getting entries: $err');
      if (!ref.mounted) return;
      state = state.copyWith(widgetState: WidgetState.error);
    }
  }

  void addEntry(Entry entry) {
    final newEntries = [entry, ...state.entries];
    state = state.copyWith(entries: newEntries);

    final entryRepository = getIt<EntryRepository>();

    entryRepository.saveEntry(
      entry: entry,
      isPlusUser: isPlusUser(),
    );
  }

  void updateEntry(Entry updatedEntry) {
    final updatedEntries = state.entries.map((existing) {
      if (existing.id == updatedEntry.id) {
        return updatedEntry;
      }

      return existing;
    }).toList();

    state = state.copyWith(entries: updatedEntries);

    final entryRepository = getIt<EntryRepository>();

    entryRepository.updateEntry(
      entry: updatedEntry,
      isPlusUser: isPlusUser(),
    );
  }

  void deleteEntry(Entry entry) {
    final newEntries = state.entries.where((e) => e.id != entry.id).toList();
    state = state.copyWith(entries: newEntries);

    final entryRepository = getIt<EntryRepository>();

    entryRepository.deleteEntry(
      entry: entry,
      isPlusUser: isPlusUser(),
    );
  }

  List<Entry> entriesForMonth(DateTime month) {
    return state.entries.where((entry) {
      return entry.createdAt.year == month.year &&
          entry.createdAt.month == month.month;
    }).toList()
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
  }

  MonthlySummary monthlySummary(DateTime month) {
    double income = 0;
    double expenses = 0;

    for (final entry in entriesForMonth(month)) {
      if (entry.amount >= 0) {
        income += entry.amount;
      } else {
        expenses += entry.amount.abs();
      }
    }

    return MonthlySummary(income: income, expenses: expenses);
  }

  double getNetAmount() {
    double netAmount = 0;

    for (final entry in state.entries) {
      netAmount += entry.amount;
    }

    return netAmount;
  }

  bool isPlusUser() {
    final entitlement = ref.watch(entitlementProvider);
    return entitlement == Entitlement.plus;
  }

  StreamSubscription<List<ConnectivityResult>> syncEntriesWhenConnected() {
    final entitlement = ref.watch(entitlementProvider);

    final onConnectivityChanged = Connectivity().onConnectivityChanged;

    return onConnectivityChanged.listen((result) async {
      if (entitlement != Entitlement.plus) return;

      final connectivityService = ConnectivityService();
      final isConnected = connectivityService.checkIfConnectedByResult(result);

      if (isConnected) _syncEntries();
    });
  }

  Future<void> _syncEntries() async {
    final entryRepository = getIt<EntryRepository>();
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId != null) {
      state = state.copyWith(isSyncing: true);
      await entryRepository.syncLocalEntriesToRemote(userId);
      state = state.copyWith(isSyncing: false);

      getEntries();
    }
  }
}
