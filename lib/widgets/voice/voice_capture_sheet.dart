import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/enums.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/models/entry_capture_action.dart';
import 'package:super_simple_accountant/models/voice_capture_outcome.dart';
import 'package:super_simple_accountant/models/voice_parse_result.dart';
import 'package:super_simple_accountant/services/voice_entry_service.dart';
import 'package:super_simple_accountant/state/ai_quota_notifier.dart';
import 'package:super_simple_accountant/state/app_preferences_notifier.dart';
import 'package:super_simple_accountant/state/entitlement_notifier.dart';

class VoiceCaptureSheet extends ConsumerStatefulWidget {
  const VoiceCaptureSheet({super.key});

  @override
  ConsumerState<VoiceCaptureSheet> createState() => _VoiceCaptureSheetState();
}

class _VoiceCaptureSheetState extends ConsumerState<VoiceCaptureSheet> {
  final AudioRecorder _recorder = AudioRecorder();
  final List<double> _levels = List<double>.filled(24, 0.12, growable: true);

  StreamSubscription<Amplitude>? _amplitudeSub;
  Timer? _timer;

  bool _permissionDenied = false;
  bool _isRecording = false;
  bool _isAnalyzing = false;
  bool _hasTrackedCaptureStart = false;
  int _elapsedSeconds = 0;
  String? _recordingPath;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startCapture();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSub?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startCapture() async {
    setState(() {
      _permissionDenied = false;
      _errorMessage = null;
    });

    final hasPermission = await _recorder.hasPermission();

    if (!mounted) return;

    if (!hasPermission) {
      setState(() => _permissionDenied = true);
      return;
    }

    try {
      final tempDir = await getTemporaryDirectory();
      final filePath = path.join(
        tempDir.path,
        'voice_entry_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 64000,
          sampleRate: 16000,
        ),
        path: filePath,
      );

      if (!mounted) return;

      _recordingPath = filePath;

      if (!_hasTrackedCaptureStart) {
        _hasTrackedCaptureStart = true;
        unawaited(
          ref.read(analyticsServiceProvider).track(
                AnalyticsEvents.voiceCaptureStarted,
              ),
        );
      }

      _amplitudeSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 80))
          .listen((amp) {
        if (!mounted) return;

        // Normalize dBFS [-50..0] -> [0.12..1.0]
        final normalized = ((amp.current + 50) / 50).clamp(0.12, 1.0);

        setState(() {
          _levels.removeAt(0);
          _levels.add(normalized);
        });
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;

        setState(() => _elapsedSeconds += 1);

        if (_elapsedSeconds >= 45) {
          _finishAndParse();
        }
      });

      setState(() => _isRecording = true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Could not start microphone recording.';
      });
    }
  }

  Future<void> _switchCaptureMethod(EntryCaptureAction action) async {
    _timer?.cancel();
    await _amplitudeSub?.cancel();

    if (_isRecording) {
      await _recorder.stop();
    }

    await _cleanupTempFile();

    if (mounted) {
      Navigator.of(context).pop(VoiceCaptureOutcome(switchToAction: action));
    }
  }

  Future<void> _cancelRecording() async {
    _timer?.cancel();
    await _amplitudeSub?.cancel();

    if (_isRecording) {
      await _recorder.stop();
    }

    await _cleanupTempFile();

    if (mounted) {
      Navigator.of(context).pop(const VoiceCaptureOutcome());
    }
  }

  Future<void> _finishAndParse() async {
    if (_isAnalyzing) return;

    _timer?.cancel();
    await _amplitudeSub?.cancel();

    setState(() {
      _isRecording = false;
      _isAnalyzing = true;
      _errorMessage = null;
    });

    Uint8List? capturedAudioBytes;

    try {
      final stoppedPath = await _recorder.stop();
      final targetPath = stoppedPath ?? _recordingPath;

      if (targetPath == null) {
        throw Exception('No audio file recorded.');
      }

      final audioBytes = await File(targetPath).readAsBytes();
      await _cleanupTempFile();

      if (audioBytes.isEmpty) {
        throw Exception('Recorded audio was empty.');
      }

      capturedAudioBytes = audioBytes;

      final isPlus = ref.read(entitlementProvider) == Entitlement.plus;
      final currencyCode = ref.read(appPreferencesProvider).currencyCode;

      final result = await VoiceEntryService().parseVoiceRecording(
        audioBytes: audioBytes,
        mimeType: 'audio/mp4',
        isPlus: isPlus,
        defaultCurrency: currencyCode,
      );

      if (result.previewGated) {
        await ref.read(aiQuotaProvider.notifier).markQuotaExhausted();

        if (!mounted) return;

        Navigator.of(context).pop(
          VoiceCaptureOutcome(
            result: result,
            quotaExceeded: true,
          ),
        );
        return;
      }

      if (result.remainingFreeActions != null) {
        await ref
            .read(aiQuotaProvider.notifier)
            .setRemaining(result.remainingFreeActions!);
      }

      if (!mounted) return;

      Navigator.of(context).pop(VoiceCaptureOutcome(result: result));
    } on AiQuotaExceededException {
      await ref.read(aiQuotaProvider.notifier).markQuotaExhausted();

      if (!mounted) return;

      Navigator.of(context).pop(
        VoiceCaptureOutcome(
          quotaExceeded: true,
          pendingAudioBytes: capturedAudioBytes,
        ),
      );
    } catch (error) {
      debugPrint('Voice capture failed: $error');
      await _cleanupTempFile();

      if (!mounted) return;

      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Could not understand the recording. Please try again.';
      });
    }
  }

  Future<void> _cleanupTempFile() async {
    final target = _recordingPath;
    _recordingPath = null;

    if (target == null) return;

    try {
      final file = File(target);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore temp cleanup failure.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final isPlus = ref.watch(entitlementProvider) == Entitlement.plus;
    final remainingFree = ref.watch(aiQuotaProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.voiceToEntryTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!isPlus)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      context.l10n.freeAiRemaining(remainingFree),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.voiceHintExample,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            if (_permissionDenied)
              _PermissionDeniedView(
                onRetry: _startCapture,
                onCancel: () => Navigator.of(context).pop(
                  const VoiceCaptureOutcome(),
                ),
              )
            else if (_isAnalyzing)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.voiceAnalyzing,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              )
            else if (_errorMessage != null)
              _VoiceErrorView(
                message: _errorMessage!,
                onRetry: _startCapture,
                onCancel: () => Navigator.of(context).pop(
                  const VoiceCaptureOutcome(),
                ),
              )
            else ...[
              _WaveformVisualizer(levels: _levels),
              const SizedBox(height: 14),
              Text(
                _formatElapsed(_elapsedSeconds),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _cancelRecording,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(context.l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _isRecording ? _finishAndParse : null,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(
                        context.l10n.done,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (!_isAnalyzing) ...[
              const SizedBox(height: 18),
              _CaptureMethodSwitcher(
                onSelectMethod: _switchCaptureMethod,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatElapsed(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _CaptureMethodSwitcher extends StatelessWidget {
  final ValueChanged<EntryCaptureAction> onSelectMethod;

  const _CaptureMethodSwitcher({required this.onSelectMethod});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      children: [
        Divider(color: colors.border, height: 1),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.voiceSwitchMethodLabel,
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
            const SizedBox(width: 8),
            ActionChip(
              key: const ValueKey('voice_switch_scan_chip'),
              avatar: const Icon(Icons.document_scanner_outlined, size: 16),
              label: Text(context.l10n.scanAction),
              onPressed: () => onSelectMethod(EntryCaptureAction.scanReceipt),
            ),
            const SizedBox(width: 6),
            ActionChip(
              key: const ValueKey('voice_switch_manual_chip'),
              avatar: const Icon(Icons.edit_outlined, size: 16),
              label: Text(context.l10n.addAction),
              onPressed: () => onSelectMethod(EntryCaptureAction.manualEntry),
            ),
          ],
        ),
      ],
    );
  }
}

class _WaveformVisualizer extends StatelessWidget {
  final List<double> levels;

  const _WaveformVisualizer({required this.levels});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final colors = context.appColors;

    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.subtleSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: levels.map((level) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            width: 5,
            height: 10 + (level * 44),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  const _PermissionDeniedView({
    required this.onRetry,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.mic_off_rounded, size: 40),
        const SizedBox(height: 12),
        Text(
          context.l10n.voicePermissionRequired,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                child: Text(context.l10n.cancel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: onRetry,
                child: Text(context.l10n.tryAgain),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VoiceErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  const _VoiceErrorView({
    required this.message,
    required this.onRetry,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                child: Text(context.l10n.cancel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: onRetry,
                child: Text(context.l10n.recordAgain),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
