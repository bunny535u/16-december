import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../core/constants/app_constants.dart';

class VoiceNoteRecorderBar extends StatefulWidget {
  final void Function(String path, Duration duration) onRecorded;
  final VoidCallback onCancel;

  const VoiceNoteRecorderBar({
    super.key,
    required this.onRecorded,
    required this.onCancel,
  });

  @override
  State<VoiceNoteRecorderBar> createState() => _VoiceNoteRecorderBarState();
}

class _VoiceNoteRecorderBarState extends State<VoiceNoteRecorderBar> {
  final AudioRecorder _recorder = AudioRecorder();
  Timer? _timer;
  int _seconds = 0;
  String? _filePath;
  bool _isRecording = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startRecording();
  }

  Future<void> _startRecording() async {
    try {
      final hasPerm = await _recorder.hasPermission();
      if (!hasPerm) {
        if (mounted) {
          setState(() => _error = 'माइक्रोफ़ोन की अनुमति (Permission) आवश्यक है।');
        }
        return;
      }

      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/vn_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 96000,
          sampleRate: 44100,
        ),
        path: path,
      );

      if (!mounted) return;
      setState(() {
        _filePath = path;
        _isRecording = true;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() => _seconds++);
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'रिकॉर्डिंग शुरू नहीं हो सकी: $e');
      }
    }
  }

  Future<void> _finishAndSend() async {
    _timer?.cancel();
    final recordedPath = await _recorder.stop();
    final finalPath = recordedPath ?? _filePath;
    if (finalPath != null && finalPath.isNotEmpty) {
      widget.onRecorded(finalPath, Duration(seconds: _seconds));
    } else {
      widget.onCancel();
    }
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    if (_isRecording) {
      await _recorder.stop();
    }
    widget.onCancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_seconds % 60).toString().padLeft(2, '0');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppConstants.tilakRed.withValues(alpha: 0.7)),
      ),
      child: _error != null
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
                TextButton(onPressed: widget.onCancel, child: const Text('बंद करें')),
              ],
            )
          : Row(
              children: [
                const Icon(Icons.mic, color: AppConstants.tilakRed),
                const SizedBox(width: 8),
                Text(
                  'VN Recording • $mm:$ss',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Cancel',
                  onPressed: _cancel,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
                FilledButton.icon(
                  onPressed: _isRecording ? _finishAndSend : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppConstants.saffronGold,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('भेजें'),
                ),
              ],
            ),
    );
  }
}
