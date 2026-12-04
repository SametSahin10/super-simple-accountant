// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_quota_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AiQuotaNotifier)
final aiQuotaProvider = AiQuotaNotifierProvider._();

final class AiQuotaNotifierProvider
    extends $NotifierProvider<AiQuotaNotifier, int> {
  AiQuotaNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiQuotaProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiQuotaNotifierHash();

  @$internal
  @override
  AiQuotaNotifier create() => AiQuotaNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$aiQuotaNotifierHash() => r'a2cedd569c4293cdd07e9d43f454ce5eba029c19';

abstract class _$AiQuotaNotifier extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
