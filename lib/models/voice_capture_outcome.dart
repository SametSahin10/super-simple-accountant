import 'package:super_simple_accountant/models/entry_capture_action.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';

class VoiceCaptureOutcome {
  final VoiceParseResult? result;
  final bool quotaExceeded;
  final EntryCaptureAction? switchToAction;

  const VoiceCaptureOutcome({
    this.result,
    this.quotaExceeded = false,
    this.switchToAction,
  });
}
