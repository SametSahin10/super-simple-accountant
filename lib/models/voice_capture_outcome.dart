import 'dart:typed_data';

import 'package:super_simple_accountant/models/entry_capture_action.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';

class VoiceCaptureOutcome {
  final VoiceParseResult? result;
  final bool quotaExceeded;
  final Uint8List? pendingAudioBytes;
  final EntryCaptureAction? switchToAction;

  const VoiceCaptureOutcome({
    this.result,
    this.quotaExceeded = false,
    this.pendingAudioBytes,
    this.switchToAction,
  });
}
