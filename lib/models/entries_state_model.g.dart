// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entries_state_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EntriesStateModel _$EntriesStateModelFromJson(Map<String, dynamic> json) =>
    _EntriesStateModel(
      entries: (json['entries'] as List<dynamic>)
          .map((e) => Entry.fromJson(e as Map<String, dynamic>))
          .toList(),
      widgetState: $enumDecode(_$WidgetStateEnumMap, json['widgetState']),
      isSyncing: json['isSyncing'] as bool,
    );

Map<String, dynamic> _$EntriesStateModelToJson(_EntriesStateModel instance) =>
    <String, dynamic>{
      'entries': instance.entries.map((e) => e.toJson()).toList(),
      'widgetState': _$WidgetStateEnumMap[instance.widgetState]!,
      'isSyncing': instance.isSyncing,
    };

const _$WidgetStateEnumMap = {
  WidgetState.initial: 'initial',
  WidgetState.loading: 'loading',
  WidgetState.loaded: 'loaded',
  WidgetState.error: 'error',
};
