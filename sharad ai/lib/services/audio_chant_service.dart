import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AudioChantService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _fxPlayer = AudioPlayer();
  final AudioPlayer _voicePlayer = AudioPlayer();

  bool _isSpeaking = false;
  bool _isPlayingVoice = false;
  String? _activeVoicePath;
  VoidCallback? _onSpeakComplete;

  bool get isSpeaking => _isSpeaking;
  bool get isPlayingVoice => _isPlayingVoice;
  String? get activeVoicePath => _activeVoicePath;

  Future<void> init() async {
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.45);
    await _tts.awaitSpeakCompletion(true);

    _tts.setStartHandler(() {
      _isSpeaking = true;
      notifyListeners();
    });
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      notifyListeners();
      final cb = _onSpeakComplete;
      _onSpeakComplete = null;
      cb?.call();
    });
    _tts.setCancelHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });
    _tts.setErrorHandler((_) {
      _isSpeaking = false;
      notifyListeners();
    });

    _voicePlayer.onPlayerComplete.listen((_) {
      _isPlayingVoice = false;
      _activeVoicePath = null;
      notifyListeners();
    });
  }

  bool _containsDevanagari(String text) {
    return RegExp(r'[\u0900-\u097F]').hasMatch(text);
  }

  Future<void> speak(
    String text, {
    double rate = 0.46,
    VoidCallback? onComplete,
  }) async {
    await stopSpeaking();
    final clean = text
        .replaceAll(RegExp(r'[*#`_~>]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (clean.isEmpty) {
      onComplete?.call();
      return;
    }

    _onSpeakComplete = onComplete;
    final lang = _containsDevanagari(clean) ? 'hi-IN' : 'en-IN';
    await _tts.setLanguage(lang);
    await _tts.setSpeechRate(rate);
    _isSpeaking = true;
    notifyListeners();
    await _tts.speak(clean);
  }

  Future<void> stopSpeaking() async {
    _onSpeakComplete = null;
    await _tts.stop();
    if (_isSpeaking) {
      _isSpeaking = false;
      notifyListeners();
    }
  }

  Future<void> playTempleBell() async {
    await _fxPlayer.stop();
    await _fxPlayer.play(AssetSource('audio/temple_bell.wav'));
  }

  Future<void> playShankh() async {
    await _fxPlayer.stop();
    await _fxPlayer.play(AssetSource('audio/shankh.wav'));
  }

  Future<void> toggleVoiceNote(String filePath) async {
    if (_isPlayingVoice && _activeVoicePath == filePath) {
      await _voicePlayer.stop();
      _isPlayingVoice = false;
      _activeVoicePath = null;
      notifyListeners();
      return;
    }

    await _voicePlayer.stop();
    _activeVoicePath = filePath;
    _isPlayingVoice = true;
    notifyListeners();
    await _voicePlayer.play(DeviceFileSource(filePath));
  }

  @override
  void dispose() {
    _tts.stop();
    _fxPlayer.dispose();
    _voicePlayer.dispose();
    super.dispose();
  }
}
