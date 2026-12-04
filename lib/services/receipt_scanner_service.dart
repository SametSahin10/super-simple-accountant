import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:super_simple_accountant/models/receipt/receipt_analysis_result.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';

class ReceiptScannerService {
  final _picker = ImagePicker();
  final FirebaseFunctions _functions;

  ReceiptScannerService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  Future<XFile?> captureReceipt(ImageSource source) {
    return _picker.pickImage(
      source: source,
      preferredCameraDevice: CameraDevice.rear,
    );
  }

  Future<ReceiptAnalysisResult?> processReceipt(
    Uint8List image, {
    required bool isPlus,
  }) async {
    final base64Image = base64Encode(image);
    final localDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    try {
      final result = await _functions.httpsCallable('analyzeReceipt').call({
        'imageBase64': base64Image,
        'localDate': localDate,
        'isPlus': isPlus,
      });

      final rawData = result.data;

      if (rawData is Map) {
        return ReceiptAnalysisResult.fromDynamicMap(
          Map<String, dynamic>.from(rawData),
        );
      }

      if (rawData is String) {
        final cleaned =
            rawData.replaceAll('```json', '').replaceAll('```', '').trim();
        final decoded = jsonDecode(cleaned) as Map<String, dynamic>;

        return ReceiptAnalysisResult.fromDynamicMap(decoded);
      }

      return null;
    } on FirebaseFunctionsException catch (error, stackTrace) {
      if (error.code == 'resource-exhausted' &&
          error.message?.contains('free_quota_exceeded') == true) {
        throw const AiQuotaExceededException();
      }

      _recordError(error, stackTrace);
      return null;
    } catch (error, stackTrace) {
      _recordError(error, stackTrace);
      return null;
    }
  }

  void _recordError(Object error, StackTrace stackTrace) {
    if (Firebase.apps.isNotEmpty) {
      FirebaseCrashlytics.instance.recordError(
        Exception('Failed to analyze receipt: $error'),
        stackTrace,
      );
    }
  }
}
