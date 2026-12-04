// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Entry _$EntryFromJson(Map<String, dynamic> json) => _Entry(
  id: json['id'] as String?,
  amount: (json['amount'] as num).toDouble(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  description: json['description'] as String?,
  category: json['category'] == null
      ? null
      : Category.fromJson(json['category'] as Map<String, dynamic>),
  source: json['source'] == null
      ? null
      : EntrySource.fromJson(json['source'] as Map<String, dynamic>),
  userId: json['userId'] as String?,
  isSynced: json['isSynced'] as bool? ?? false,
);

Map<String, dynamic> _$EntryToJson(_Entry instance) => <String, dynamic>{
  'id': instance.id,
  'amount': instance.amount,
  'createdAt': instance.createdAt.toIso8601String(),
  'description': instance.description,
  'category': instance.category?.toJson(),
  'source': instance.source?.toJson(),
  'userId': instance.userId,
  'isSynced': instance.isSynced,
};

BasicEntrySource _$BasicEntrySourceFromJson(Map<String, dynamic> json) =>
    BasicEntrySource($type: json['runtimeType'] as String?);

Map<String, dynamic> _$BasicEntrySourceToJson(BasicEntrySource instance) =>
    <String, dynamic>{'runtimeType': instance.$type};

ReceiptEntrySource _$ReceiptEntrySourceFromJson(Map<String, dynamic> json) =>
    ReceiptEntrySource(
      imagePath: json['imagePath'] as String,
      imageUrl: json['imageUrl'] as String?,
      merchantName: json['merchantName'] as String,
      rawText: json['rawText'] as String?,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$ReceiptEntrySourceToJson(ReceiptEntrySource instance) =>
    <String, dynamic>{
      'imagePath': instance.imagePath,
      'imageUrl': instance.imageUrl,
      'merchantName': instance.merchantName,
      'rawText': instance.rawText,
      'runtimeType': instance.$type,
    };

VoiceEntrySource _$VoiceEntrySourceFromJson(Map<String, dynamic> json) =>
    VoiceEntrySource(
      transcript: json['transcript'] as String,
      $type: json['runtimeType'] as String?,
    );

Map<String, dynamic> _$VoiceEntrySourceToJson(VoiceEntrySource instance) =>
    <String, dynamic>{
      'transcript': instance.transcript,
      'runtimeType': instance.$type,
    };
