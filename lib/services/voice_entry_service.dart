import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';

class VoiceEntryService {
  final FirebaseFunctions _functions;

  VoiceEntryService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  Future<VoiceParseResult> parseVoiceRecording({
    required Uint8List audioBytes,
    required String mimeType,
    required bool isPlus,
    String? defaultCurrency,
  }) async {
    final now = DateTime.now();
    final localDate = DateFormat('yyyy-MM-dd').format(now);
    final timezone = now.timeZoneName;

    try {
      final callable = _functions.httpsCallable('parseVoiceEntry');

      final result = await callable.call<dynamic>({
        'audioBase64': base64Encode(audioBytes),
        'mimeType': mimeType,
        'localDate': localDate,
        'timezone': timezone,
        'defaultCurrency': defaultCurrency ?? 'USD',
        'isPlus': isPlus,
      });

      final rawData = result.data;

      if (rawData is! Map) {
        throw Exception('Unexpected response format from parseVoiceEntry.');
      }

      return VoiceParseResult.fromMap(Map<String, dynamic>.from(rawData));
    } on FirebaseFunctionsException catch (error) {
      if (error.code == 'resource-exhausted' &&
          error.message?.contains('free_quota_exceeded') == true) {
        throw const AiQuotaExceededException();
      }

      rethrow;
    }
  }
}
