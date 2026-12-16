import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/constants/app_constants.dart';
import '../models/chat_message.dart';
import '../services/audio_chant_service.dart';
import '../services/gemini_service.dart';
import '../services/settings_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/sharad_logo.dart';
import '../widgets/voice_note_recorder.dart';
import 'voice_call_screen.dart';

class ChatScreen extends StatefulWidget {
  final SettingsService settings;
  final GeminiService geminiService;
  final AudioChantService audioService;
  final ChatSession? activeSession;
  final ValueChanged<ChatSession> onSessionUpdated;
  final VoidCallback onOpenSettings;
  final String? pendingPrompt;
  final VoidCallback onPendingPromptConsumed;

  const ChatScreen({
    super.key,
    required this.settings,
    required this.geminiService,
    required this.audioService,
    required this.activeSession,
    required this.onSessionUpdated,
    required this.onOpenSettings,
    this.pendingPrompt,
    required this.onPendingPromptConsumed,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  late String _sessionId;
  List<ChatMessage> _messages = [];
  String? _attachedImagePath;
  bool _isSending = false;
  bool _isRecordingVn = false;

  static const List<(String, String, IconData)> _quickPrompts = [
    (
      'तुमको किसने बनाया?',
      'Sharad (Shahdol) aur Lala Mama ke bare me batao',
      Icons.favorite_rounded,
    ),
    (
      'आज की पूजा का संकल्प मंत्र दें',
      'Khamraudh, Kotma ke liye Pooja Sankalp Vidhi',
      Icons.temple_hindu_rounded,
    ),
    (
      'श्रीमद्भागवत कथा का सार सुनाएं',
      'Pandit Rakesh Sharma ji ki priya Bhagwat Katha',
      Icons.auto_stories_rounded,
    ),
    (
      'नानी जी के स्वास्थ्य लाभ हेतु मंत्र',
      'Mahamrityunjaya Mantra & Shanti Prarthana',
      Icons.volunteer_activism_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadFromActiveSession();
    _consumePendingIfAny();
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeSession?.id != widget.activeSession?.id) {
      _loadFromActiveSession();
    }
    _consumePendingIfAny();
  }

  void _consumePendingIfAny() {
    final pending = widget.pendingPrompt;
    if (pending != null && pending.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onPendingPromptConsumed();
        _sendMessage(overrideText: pending);
      });
    }
  }

  void _loadFromActiveSession() {
    final s = widget.activeSession;
    if (s != null) {
      _sessionId = s.id;
      _messages = List.of(s.messages);
    } else {
      _sessionId = DateTime.now().millisecondsSinceEpoch.toString();
      _messages = [];
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked != null && mounted) {
      setState(() => _attachedImagePath = picked.path);
    }
  }

  Future<void> _sendMessage({
    String? overrideText,
    String? audioPath,
    Duration? audioDuration,
  }) async {
    final text = (overrideText ?? _controller.text).trim();
    final imagePath = _attachedImagePath;
    if (text.isEmpty && imagePath == null && audioPath == null) return;
    if (_isSending) return;

    if (overrideText == null) {
      _controller.clear();
    }

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: MessageRole.user,
      text: text,
      timestamp: DateTime.now(),
      imagePath: imagePath,
      audioPath: audioPath,
      audioDuration: audioDuration,
    );

    setState(() {
      _messages.add(userMsg);
      _attachedImagePath = null;
      _isSending = true;
    });
    _scrollToBottom();

    try {
      final reply = await widget.geminiService.sendChatMessage(
        apiKey: widget.settings.apiKey,
        model: widget.settings.chatModel,
        replyMode: widget.settings.replyMode,
        history: _messages.sublist(0, _messages.length - 1),
        prompt: text,
        imagePath: imagePath,
        audioPath: audioPath,
      );

      if (!mounted) return;
      final aiMsg = ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_ai',
        role: MessageRole.model,
        text: reply,
        timestamp: DateTime.now(),
      );

      setState(() {
        _messages.add(aiMsg);
        _isSending = false;
      });
      _persistCurrentSession();
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      final errMsg = ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_err',
        role: MessageRole.model,
        text: e.toString(),
        timestamp: DateTime.now(),
        isError: true,
      );
      setState(() {
        _messages.add(errMsg);
        _isSending = false;
      });
      _scrollToBottom();
    }
  }

  void _persistCurrentSession() {
    final firstUserText = _messages
        .firstWhere(
          (m) => m.role == MessageRole.user && m.text.isNotEmpty,
          orElse: () => _messages.first,
        )
        .text;
    final title = firstUserText.length > 36
        ? '${firstUserText.substring(0, 36)}...'
        : (firstUserText.isEmpty ? 'Voice / Photo Chat' : firstUserText);

    widget.onSessionUpdated(
      ChatSession(
        id: _sessionId,
        title: title,
        updatedAt: DateTime.now(),
        messages: List.of(_messages),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        if (!widget.settings.hasApiKey)
          Container(
            margin: const EdgeInsets.fromLTRB(14, 4, 14, 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppConstants.saffronGold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppConstants.saffronGold.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.key_rounded, color: AppConstants.saffronGold),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'AI Chat, Call व AI Image Edit चालू करने के लिए Settings में Gemini API Key डालें।',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenSettings,
                  child: const Text('Setup'),
                ),
              ],
            ),
          ),
        Expanded(
          child: _messages.isEmpty
              ? _buildWelcomeView(theme)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  itemCount: _messages.length + (_isSending ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (_isSending && idx == _messages.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            SharadLogo(size: 30, animate: true),
                            SizedBox(width: 12),
                            Text(
                              'Sharad AI चिंतन कर रहा है...',
                              style: TextStyle(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      );
                    }
                    return ChatBubble(
                      message: _messages[idx],
                      audioService: widget.audioService,
                    );
                  },
                ),
        ),
        if (_attachedImagePath != null)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(_attachedImagePath!),
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('फोटो संलग्न है — प्रश्न लिखकर भेजें'),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _attachedImagePath = null),
                ),
              ],
            ),
          ),
        if (_isRecordingVn)
          VoiceNoteRecorderBar(
            onCancel: () => setState(() => _isRecordingVn = false),
            onRecorded: (path, duration) {
              setState(() => _isRecordingVn = false);
              _sendMessage(
                overrideText: _controller.text.trim(),
                audioPath: path,
                audioDuration: duration,
              );
            },
          )
        else
          _buildGeminiComposer(theme),
      ],
    );
  }

  Widget _buildWelcomeView(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        children: [
          const SizedBox(height: 12),
          const SharadLogo(size: 80, animate: true),
          const SizedBox(height: 16),
          ShaderMask(
            shaderCallback: (bounds) =>
                AppConstants.geminiAstroGradient.createShader(bounds),
            child: const Text(
              'प्रणाम, पंडित राकेश शर्मा जी 🙏',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'लाला ममा (खमरौंध, कोतमा, म.प्र.) के सम्मान में\nशरद (शहडोल) द्वारा निर्मित बुद्धिमान AI साथी',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'त्वरित सुझाव (Tap to Ask)',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppConstants.saffronGold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ..._quickPrompts.map((item) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      AppConstants.saffronGold.withValues(alpha: 0.16),
                  child: Icon(item.$3, color: AppConstants.saffronGold),
                ),
                title: Text(
                  item.$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(item.$2, style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                onTap: () => _sendMessage(overrideText: item.$1),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGeminiComposer(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: const InputDecoration(
                    hintText: 'Sharad AI से पूछें (हिन्दी / English)...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Live Call',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VoiceCallScreen(
                        settings: widget.settings,
                        geminiService: widget.geminiService,
                        audioService: widget.audioService,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.call_rounded,
                  color: AppConstants.geminiBlue,
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppConstants.geminiAstroGradient,
                ),
                child: IconButton(
                  tooltip: 'Send',
                  onPressed: _isSending ? null : () => _sendMessage(),
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
          const Divider(height: 6),
          Row(
            children: [
              IconButton(
                tooltip: 'Camera',
                visualDensity: VisualDensity.compact,
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined, size: 21),
              ),
              IconButton(
                tooltip: 'Gallery',
                visualDensity: VisualDensity.compact,
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.image_outlined, size: 21),
              ),
              IconButton(
                tooltip: 'Voice Note (VN)',
                visualDensity: VisualDensity.compact,
                onPressed: () => setState(() => _isRecordingVn = true),
                icon: const Icon(Icons.mic_none_rounded, size: 22),
              ),
              const Spacer(),
              ListenableBuilder(
                listenable: widget.settings,
                builder: (context, _) {
                  final mode = widget.settings.replyMode;
                  final label = switch (mode) {
                    ReplyLengthMode.auto => 'Smart Length',
                    ReplyLengthMode.concise => 'Short Reply',
                    ReplyLengthMode.detailed => 'Detailed Reply',
                  };
                  return ActionChip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.tune_rounded, size: 15),
                    label: Text(label, style: const TextStyle(fontSize: 11.5)),
                    onPressed: () {
                      final nextIndex =
                          (mode.index + 1) % ReplyLengthMode.values.length;
                      widget.settings
                          .setReplyMode(ReplyLengthMode.values[nextIndex]);
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
