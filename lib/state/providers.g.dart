// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(currencyFormatter)
final currencyFormatterProvider = CurrencyFormatterProvider._();

final class CurrencyFormatterProvider
    extends
        $FunctionalProvider<
          CurrencyFormatter?,
          CurrencyFormatter?,
          CurrencyFormatter?
        >
    with $Provider<CurrencyFormatter?> {
  CurrencyFormatterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currencyFormatterProvider',
        isAutoDispose: true,
        dependencies: <ProviderOrFamily>[],
        $allTransitiveDependencies: <ProviderOrFamily>[],
      );

  @override
  String debugGetCreateSourceHash() => _$currencyFormatterHash();

  @$internal
  @override
  $ProviderElement<CurrencyFormatter?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CurrencyFormatter? create(Ref ref) {
    return currencyFormatter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CurrencyFormatter? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CurrencyFormatter?>(value),
    );
  }
}

String _$currencyFormatterHash() => r'46414e6c17a9b80f9fc4e3f3eba58a959ca436ac';

@ProviderFor(addEntryScreenModel)
final addEntryScreenModelProvider = AddEntryScreenModelProvider._();

final class AddEntryScreenModelProvider
    extends
        $FunctionalProvider<
          AddEntryScreenModel,
          AddEntryScreenModel,
          AddEntryScreenModel
        >
    with $Provider<AddEntryScreenModel> {
  AddEntryScreenModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addEntryScreenModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addEntryScreenModelHash();

  @$internal
  @override
  $ProviderElement<AddEntryScreenModel> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AddEntryScreenModel create(Ref ref) {
    return addEntryScreenModel(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddEntryScreenModel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddEntryScreenModel>(value),
    );
  }
}

String _$addEntryScreenModelHash() =>
    r'e143cd6459b16e772dfe7a6e18620af2af5ab9d9';

@ProviderFor(SelectedCategoryNotifier)
final selectedCategoryProvider = SelectedCategoryNotifierProvider._();

final class SelectedCategoryNotifierProvider
    extends $NotifierProvider<SelectedCategoryNotifier, Category?> {
  SelectedCategoryNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedCategoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedCategoryNotifierHash();

  @$internal
  @override
  SelectedCategoryNotifier create() => SelectedCategoryNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Category? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Category?>(value),
    );
  }
}

String _$selectedCategoryNotifierHash() =>
    r'54eb168307fe5e94caf7c0e950e51e6341e090ae';

abstract class _$SelectedCategoryNotifier extends $Notifier<Category?> {
  Category? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Category?, Category?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Category?, Category?>,
              Category?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(userStream)
final userStreamProvider = UserStreamProvider._();

final class UserStreamProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  UserStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userStreamProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userStreamHash();

  @$internal
  @override
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return userStream(ref);
  }
}

String _$userStreamHash() => r'891d00f2a9a605c37a4e9b0081237f0addbd2787';
