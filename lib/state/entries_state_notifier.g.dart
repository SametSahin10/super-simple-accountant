// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entries_state_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EntriesStateNotifier)
final entriesStateProvider = EntriesStateNotifierProvider._();

final class EntriesStateNotifierProvider
    extends $NotifierProvider<EntriesStateNotifier, EntriesStateModel> {
  EntriesStateNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'entriesStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$entriesStateNotifierHash();

  @$internal
  @override
  EntriesStateNotifier create() => EntriesStateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EntriesStateModel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EntriesStateModel>(value),
    );
  }
}

String _$entriesStateNotifierHash() =>
    r'ab5b0a95b8ceceae1b10ab313ad1c81859be8585';

abstract class _$EntriesStateNotifier extends $Notifier<EntriesStateModel> {
  EntriesStateModel build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EntriesStateModel, EntriesStateModel>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EntriesStateModel, EntriesStateModel>,
              EntriesStateModel,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
