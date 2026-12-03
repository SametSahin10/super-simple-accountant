// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entitlement_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EntitlementNotifier)
final entitlementProvider = EntitlementNotifierProvider._();

final class EntitlementNotifierProvider
    extends $NotifierProvider<EntitlementNotifier, Entitlement> {
  EntitlementNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'entitlementProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$entitlementNotifierHash();

  @$internal
  @override
  EntitlementNotifier create() => EntitlementNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Entitlement value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Entitlement>(value),
    );
  }
}

String _$entitlementNotifierHash() =>
    r'e8ca675b05312780b3e9779e6b3bf2d92ea60ce0';

abstract class _$EntitlementNotifier extends $Notifier<Entitlement> {
  Entitlement build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Entitlement, Entitlement>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<Entitlement, Entitlement>, Entitlement, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
