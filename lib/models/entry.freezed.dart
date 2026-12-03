// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Entry {
  String? get id;
  double get amount;
  DateTime get createdAt;
  String? get description;
  Category? get category;
  EntrySource? get source;
  String? get userId;
  bool get isSynced;

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EntryCopyWith<Entry> get copyWith =>
      _$EntryCopyWithImpl<Entry>(this as Entry, _$identity);

  /// Serializes this Entry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Entry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Entry &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.amount, _this.amount) ||
                other.amount == _this.amount) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.userId, _this.userId) ||
                other.userId == _this.userId) &&
            (identical(other.isSynced, _this.isSynced) ||
                other.isSynced == _this.isSynced));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Entry;
    return Object.hash(
        runtimeType,
        _this.id,
        _this.amount,
        _this.createdAt,
        _this.description,
        _this.category,
        _this.source,
        _this.userId,
        _this.isSynced);
  }

  @override
  String toString() {
    final _this = this as Entry;
    return 'Entry(id: ${_this.id}, amount: ${_this.amount}, createdAt: ${_this.createdAt}, description: ${_this.description}, category: ${_this.category}, source: ${_this.source}, userId: ${_this.userId}, isSynced: ${_this.isSynced})';
  }
}

/// @nodoc
abstract mixin class $EntryCopyWith<$Res> {
  factory $EntryCopyWith(Entry value, $Res Function(Entry) _then) =
      _$EntryCopyWithImpl;
  @useResult
  $Res call(
      {String? id,
      double amount,
      DateTime createdAt,
      String? description,
      Category? category,
      EntrySource? source,
      String? userId,
      bool isSynced});

  $CategoryCopyWith<$Res>? get category;
  $EntrySourceCopyWith<$Res>? get source;
}

/// @nodoc
class _$EntryCopyWithImpl<$Res> implements $EntryCopyWith<$Res> {
  _$EntryCopyWithImpl(this._self, this._then);

  final Entry _self;
  final $Res Function(Entry) _then;

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? amount = null,
    Object? createdAt = null,
    Object? description = freezed,
    Object? category = freezed,
    Object? source = freezed,
    Object? userId = freezed,
    Object? isSynced = null,
  }) {
    return _then(Entry(
      id: freezed == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as Category?,
      source: freezed == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as EntrySource?,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      isSynced: null == isSynced
          ? _self.isSynced
          : isSynced // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
      return null;
    }

    return $CategoryCopyWith<$Res>(_self.category!, (value) {
      return _then(_self.copyWith(category: value));
    });
  }

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EntrySourceCopyWith<$Res>? get source {
    if (_self.source == null) {
      return null;
    }

    return $EntrySourceCopyWith<$Res>(_self.source!, (value) {
      return _then(_self.copyWith(source: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Entry].
extension EntryPatterns on Entry {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_Entry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Entry() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_Entry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Entry():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_Entry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Entry() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String? id,
            double amount,
            DateTime createdAt,
            String? description,
            Category? category,
            EntrySource? source,
            String? userId,
            bool isSynced)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Entry() when $default != null:
        return $default(
            _that.id,
            _that.amount,
            _that.createdAt,
            _that.description,
            _that.category,
            _that.source,
            _that.userId,
            _that.isSynced);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String? id,
            double amount,
            DateTime createdAt,
            String? description,
            Category? category,
            EntrySource? source,
            String? userId,
            bool isSynced)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Entry():
        return $default(
            _that.id,
            _that.amount,
            _that.createdAt,
            _that.description,
            _that.category,
            _that.source,
            _that.userId,
            _that.isSynced);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String? id,
            double amount,
            DateTime createdAt,
            String? description,
            Category? category,
            EntrySource? source,
            String? userId,
            bool isSynced)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Entry() when $default != null:
        return $default(
            _that.id,
            _that.amount,
            _that.createdAt,
            _that.description,
            _that.category,
            _that.source,
            _that.userId,
            _that.isSynced);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Entry implements Entry {
  const _Entry(
      {this.id,
      required this.amount,
      required this.createdAt,
      this.description,
      this.category,
      this.source,
      this.userId,
      this.isSynced = false});
  factory _Entry.fromJson(Map<String, dynamic> json) => _$EntryFromJson(json);

  @override
  final String? id;
  @override
  final double amount;
  @override
  final DateTime createdAt;
  @override
  final String? description;
  @override
  final Category? category;
  @override
  final EntrySource? source;
  @override
  final String? userId;
  @override
  @JsonKey()
  final bool isSynced;

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EntryCopyWith<_Entry> get copyWith =>
      __$EntryCopyWithImpl<_Entry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$EntryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Entry &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.isSynced, isSynced) ||
                other.isSynced == isSynced));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, amount, createdAt, description,
        category, source, userId, isSynced);
  }

  @override
  String toString() {
    return 'Entry(id: $id, amount: $amount, createdAt: $createdAt, description: $description, category: $category, source: $source, userId: $userId, isSynced: $isSynced)';
  }
}

/// @nodoc
abstract mixin class _$EntryCopyWith<$Res> implements $EntryCopyWith<$Res> {
  factory _$EntryCopyWith(_Entry value, $Res Function(_Entry) _then) =
      __$EntryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String? id,
      double amount,
      DateTime createdAt,
      String? description,
      Category? category,
      EntrySource? source,
      String? userId,
      bool isSynced});

  @override
  $CategoryCopyWith<$Res>? get category;
  @override
  $EntrySourceCopyWith<$Res>? get source;
}

/// @nodoc
class __$EntryCopyWithImpl<$Res> implements _$EntryCopyWith<$Res> {
  __$EntryCopyWithImpl(this._self, this._then);

  final _Entry _self;
  final $Res Function(_Entry) _then;

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = freezed,
    Object? amount = null,
    Object? createdAt = null,
    Object? description = freezed,
    Object? category = freezed,
    Object? source = freezed,
    Object? userId = freezed,
    Object? isSynced = null,
  }) {
    return _then(_Entry(
      id: freezed == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      amount: null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as Category?,
      source: freezed == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as EntrySource?,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      isSynced: null == isSynced
          ? _self.isSynced
          : isSynced // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
      return null;
    }

    return $CategoryCopyWith<$Res>(_self.category!, (value) {
      return _then(_self.copyWith(category: value));
    });
  }

  /// Create a copy of Entry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $EntrySourceCopyWith<$Res>? get source {
    if (_self.source == null) {
      return null;
    }

    return $EntrySourceCopyWith<$Res>(_self.source!, (value) {
      return _then(_self.copyWith(source: value));
    });
  }
}

EntrySource _$EntrySourceFromJson(Map<String, dynamic> json) {
  switch (json['runtimeType']) {
    case 'basic':
      return BasicEntrySource.fromJson(json);
    case 'receipt':
      return ReceiptEntrySource.fromJson(json);

    default:
      throw CheckedFromJsonException(json, 'runtimeType', 'EntrySource',
          'Invalid union type "${json['runtimeType']}"!');
  }
}

/// @nodoc
mixin _$EntrySource {
  /// Serializes this EntrySource to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is EntrySource);
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'EntrySource()';
  }
}

/// @nodoc
class $EntrySourceCopyWith<$Res> {
  $EntrySourceCopyWith(EntrySource _, $Res Function(EntrySource) __);
}

/// Adds pattern-matching-related methods to [EntrySource].
extension EntrySourcePatterns on EntrySource {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(BasicEntrySource value)? basic,
    TResult Function(ReceiptEntrySource value)? receipt,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case BasicEntrySource() when basic != null:
        return basic(_that);
      case ReceiptEntrySource() when receipt != null:
        return receipt(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(BasicEntrySource value) basic,
    required TResult Function(ReceiptEntrySource value) receipt,
  }) {
    final _that = this;
    switch (_that) {
      case BasicEntrySource():
        return basic(_that);
      case ReceiptEntrySource():
        return receipt(_that);
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(BasicEntrySource value)? basic,
    TResult? Function(ReceiptEntrySource value)? receipt,
  }) {
    final _that = this;
    switch (_that) {
      case BasicEntrySource() when basic != null:
        return basic(_that);
      case ReceiptEntrySource() when receipt != null:
        return receipt(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? basic,
    TResult Function(String imagePath, String? imageUrl, String merchantName,
            String? rawText)?
        receipt,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case BasicEntrySource() when basic != null:
        return basic();
      case ReceiptEntrySource() when receipt != null:
        return receipt(
            _that.imagePath, _that.imageUrl, _that.merchantName, _that.rawText);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() basic,
    required TResult Function(String imagePath, String? imageUrl,
            String merchantName, String? rawText)
        receipt,
  }) {
    final _that = this;
    switch (_that) {
      case BasicEntrySource():
        return basic();
      case ReceiptEntrySource():
        return receipt(
            _that.imagePath, _that.imageUrl, _that.merchantName, _that.rawText);
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? basic,
    TResult? Function(String imagePath, String? imageUrl, String merchantName,
            String? rawText)?
        receipt,
  }) {
    final _that = this;
    switch (_that) {
      case BasicEntrySource() when basic != null:
        return basic();
      case ReceiptEntrySource() when receipt != null:
        return receipt(
            _that.imagePath, _that.imageUrl, _that.merchantName, _that.rawText);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class BasicEntrySource implements EntrySource {
  const BasicEntrySource({String? $type}) : $type = $type ?? 'basic';
  factory BasicEntrySource.fromJson(Map<String, dynamic> json) =>
      _$BasicEntrySourceFromJson(json);

  @JsonKey(name: 'runtimeType')
  final String $type;

  @override
  Map<String, dynamic> toJson() {
    return _$BasicEntrySourceToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is BasicEntrySource);
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'EntrySource.basic()';
  }
}

/// @nodoc
@JsonSerializable()
class ReceiptEntrySource implements EntrySource {
  const ReceiptEntrySource(
      {required this.imagePath,
      this.imageUrl,
      required this.merchantName,
      this.rawText,
      String? $type})
      : $type = $type ?? 'receipt';
  factory ReceiptEntrySource.fromJson(Map<String, dynamic> json) =>
      _$ReceiptEntrySourceFromJson(json);

  final String imagePath;
  final String? imageUrl;
  final String merchantName;
  final String? rawText;

  @JsonKey(name: 'runtimeType')
  final String $type;

  /// Create a copy of EntrySource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReceiptEntrySourceCopyWith<ReceiptEntrySource> get copyWith =>
      _$ReceiptEntrySourceCopyWithImpl<ReceiptEntrySource>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ReceiptEntrySourceToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReceiptEntrySource &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            (identical(other.merchantName, merchantName) ||
                other.merchantName == merchantName) &&
            (identical(other.rawText, rawText) || other.rawText == rawText));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, imagePath, imageUrl, merchantName, rawText);
  }

  @override
  String toString() {
    return 'EntrySource.receipt(imagePath: $imagePath, imageUrl: $imageUrl, merchantName: $merchantName, rawText: $rawText)';
  }
}

/// @nodoc
abstract mixin class $ReceiptEntrySourceCopyWith<$Res>
    implements $EntrySourceCopyWith<$Res> {
  factory $ReceiptEntrySourceCopyWith(
          ReceiptEntrySource value, $Res Function(ReceiptEntrySource) _then) =
      _$ReceiptEntrySourceCopyWithImpl;
  @useResult
  $Res call(
      {String imagePath,
      String? imageUrl,
      String merchantName,
      String? rawText});
}

/// @nodoc
class _$ReceiptEntrySourceCopyWithImpl<$Res>
    implements $ReceiptEntrySourceCopyWith<$Res> {
  _$ReceiptEntrySourceCopyWithImpl(this._self, this._then);

  final ReceiptEntrySource _self;
  final $Res Function(ReceiptEntrySource) _then;

  /// Create a copy of EntrySource
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? imagePath = null,
    Object? imageUrl = freezed,
    Object? merchantName = null,
    Object? rawText = freezed,
  }) {
    return _then(ReceiptEntrySource(
      imagePath: null == imagePath
          ? _self.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String,
      imageUrl: freezed == imageUrl
          ? _self.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      merchantName: null == merchantName
          ? _self.merchantName
          : merchantName // ignore: cast_nullable_to_non_nullable
              as String,
      rawText: freezed == rawText
          ? _self.rawText
          : rawText // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
