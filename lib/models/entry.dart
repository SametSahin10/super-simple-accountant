import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:super_simple_accountant/models/category.dart';

part 'entry.freezed.dart';
part 'entry.g.dart';

@freezed
abstract class Entry with _$Entry {
  const factory Entry({
    String? id,
    required double amount,
    required DateTime createdAt,
    String? description,
    Category? category,
    EntrySource? source,
    String? userId,
    @Default(false) bool isSynced,
  }) = _Entry;

  factory Entry.fromJson(Map<String, dynamic> json) => _$EntryFromJson(json);
}

@freezed
sealed class EntrySource with _$EntrySource {
  const factory EntrySource.basic() = BasicEntrySource;

  const factory EntrySource.receipt({
    required String imagePath,
    String? imageUrl,
    required String merchantName,
    String? rawText,
  }) = ReceiptEntrySource;

  const factory EntrySource.voice({
    required String transcript,
  }) = VoiceEntrySource;

  factory EntrySource.fromJson(Map<String, dynamic> json) =>
      _$EntrySourceFromJson(json);
}
