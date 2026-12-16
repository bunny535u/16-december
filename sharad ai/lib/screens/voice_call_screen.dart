import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../core/constants/app_constants.dart';
import '../models/chat_message.dart';
import '../services/audio_chant_service.dart';
import '../services/gemini_service.dart';
import '../services/settings_service.dart';
import '../widgets/sharad_logo.dart';

class VoiceCallScreen extends StatefulWidget {
  final SettingsService settings;
  final GeminiService geminiService;
  final AudioChantService audioService;

  const VoiceCallScreen({
    super.key,
    required this.settings,
    required this.geminiService,
    required this.audioService,
  });

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();
  final List<ChatMessage> _callHistory = [];

  late final AnimationController _pulseController;
  bool _speechReady = false;
  bool _isListening = false;
  bool _isThinking = false;
  bool _isMuted = false;
  bool _handsFreeLoop = true;
  String _localeId = 'hi_IN';
  String _statusText = 'कॉल जुड़ रहा है...';
  String _lastTranscript = '';
  String _lastReply = 'प्रणाम पंडित राकेश शर्मा जी! बोलिए, मैं सुन रहा हूँ।';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _initCall();
  }

  Future<void> _initCall() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (!mounted) return;
        if (status == 'done' || status == 'notListening') {
          if (_isListening) {
            setState(() => _isListening = false);
            if (_lastTranscript.trim().isNotEmpty && !_isThinking) {
              _processSpokenInput(_lastTranscript.trim());
            }
          }
        }
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _isListening = false;
          _statusText = 'बोलने के लिए माइक दबाएं (${err.errorMsg})';
        });
      },
    );

    if (!mounted) return;
    setState(() {
      _speechReady = available;
      _statusText = available
          ? 'जुड़ गया • बोलिए या माइक टैप करें'
          : 'वॉइस पहचान उपलब्ध नहीं (Microphone permission जांचें)';
    });

    if (!_isMuted) {
      await widget.audioService.speak(
        _lastReply,
        onComplete: () {
          if (mounted && _handsFreeLoop && _speechReady) {
            _startListening();
          }
        },
      );
    }
  }

  Future<void> _startListening() async {
    if (!_speechReady || _isThinking) return;
    await widget.audioService.stopSpeaking();
    setState(() {
      _isListening = true;
      _lastTranscript = '';
      _statusText = _localeId == 'hi_IN' ? 'सुन रहा हूँ (हिन्दी)...' : 'Listening (English)...';
    });

    await _speech.listen(
      localeId: _localeId,
      listenFor: const Duration(seconds: 25),
      pauseFor: const Duration(seconds: 3),
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _lastTranscript = result.recognizedWords;
        });
        if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
          _speech.stop();
          setState(() => _isListening = false);
          _processSpokenInput(result.recognizedWords.trim());
        }
      },
    );
  }

  Future<void> _stopListeningAndSend() async {
    await _speech.stop();
    setState(() => _isListening = false);
    if (_lastTranscript.trim().isNotEmpty && !_isThinking) {
      await _processSpokenInput(_lastTranscript.trim());
    }
  }

  Future<void> _processSpokenInput(String spoken) async {
    setState(() {
      _isThinking = true;
      _statusText = 'Sharad AI सोच रहा है...';
    });

    _callHistory.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        role: MessageRole.user,
        text: spoken,
        timestamp: DateTime.now(),
      ),
    );

    try {
      final reply = await widget.geminiService.sendChatMessage(
        apiKey: widget.settings.apiKey,
        model: widget.settings.chatModel,
        replyMode: ReplyLengthMode.concise,
        history: _callHistory,
        prompt: spoken,
      );

      if (!mounted) return;
      _callHistory.add(
        ChatMessage(
          id: '${DateTime.now().millisecondsSinceEpoch}_ai',
          role: MessageRole.model,
          text: reply,
          timestamp: DateTime.now(),
        ),
      );

      setState(() {
        _isThinking = false;
        _lastReply = reply;
        _statusText = _isMuted ? 'उत्तर तैयार है (Muted)' : 'बोल रहा हूँ...';
      });

      if (!_isMuted) {
        await widget.audioService.speak(
          reply,
          onComplete: () {
            if (mounted && _handsFreeLoop && _speechReady) {
              _startListening();
            }
          },
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isThinking = false;
        _lastReply = e.toString();
        _statusText = 'त्रुटि: माइक दबाकर पुनः प्रयास करें';
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    widget.audioService.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0D14),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppConstants.saffronGold),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sharad AI • Live Voice Call',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Dedicated to Pandit Rakesh Sharma (Lala Mama)',
                          style: TextStyle(
                            color: AppConstants.sacredGold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ActionChip(
                    label: Text(_localeId == 'hi_IN' ? 'हिन्दी' : 'English'),
                    onPressed: () {
                      setState(() {
                        _localeId = _localeId == 'hi_IN' ? 'en_IN' : 'hi_IN';
                      });
                    },
                  ),
                ],
              ),
            ),
            const Spacer(),
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final scale = 1.0 +
                    (_isListening || _isThinking
                        ? _pulseController.value * 0.16
                        : _pulseController.value * 0.06);
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (_isListening
                                ? AppConstants.saffronGold
                                : AppConstants.geminiBlue)
                            .withValues(alpha: 0.28 * scale),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Transform.scale(
                    scale: scale,
                    child: const SharadLogo(size: 132, animate: true),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              _statusText,
              style: const TextStyle(
                color: AppConstants.geminiBlue,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D29),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_lastTranscript.isNotEmpty) ...[
                      Text(
                        'आप: $_lastTranscript',
                        style: const TextStyle(
                          color: AppConstants.sacredGold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 140),
                      child: SingleChildScrollView(
                        child: Text(
                          _lastReply,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 28, left: 24, right: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton.filledTonal(
                    iconSize: 28,
                    onPressed: () {
                      setState(() => _isMuted = !_isMuted);
                      if (_isMuted) {
                        widget.audioService.stopSpeaking();
                      }
                    },
                    icon: Icon(
                      _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    ),
                  ),
                  GestureDetector(
                    onTap: _isListening
                        ? _stopListeningAndSend
                        : _startListening,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _isListening
                            ? const LinearGradient(
                                colors: [Colors.orange, Colors.deepOrange],
                              )
                            : AppConstants.geminiAstroGradient,
                      ),
                      child: Icon(
                        _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    iconSize: 28,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      _handsFreeLoop = false;
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.call_end_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
