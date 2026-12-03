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
        isAutoDispose: false,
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
    r'b4920761fd7ca06e2b255b66198150fc568cd8d4';

abstract class _$EntitlementNotifier extends $Notifier<Entitlement> {
  Entitlement build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Entitlement, Entitlement>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Entitlement, Entitlement>,
              Entitlement,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
