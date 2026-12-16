import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../core/constants/app_constants.dart';
import '../models/chat_message.dart';
import '../services/audio_chant_service.dart';
import 'sharad_logo.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final AudioChantService audioService;

  const ChatBubble({
    super.key,
    required this.message,
    required this.audioService,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (isUser) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.78,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF282A2C)
                      : const Color(0xFFE8F0FE),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (message.imagePath != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(message.imagePath!),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (message.audioPath != null)
                      _VoiceNotePlayerTile(
                        audioPath: message.audioPath!,
                        duration: message.audioDuration,
                        audioService: audioService,
                      ),
                    if (message.text.trim().isNotEmpty)
                      SelectableText(
                        message.text,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Gemini-style Assistant Bubble
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: SharadLogo(size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppConstants.geminiAstroGradient.createShader(bounds),
                      child: const Text(
                        'Sharad AI',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppConstants.saffronGold.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'ॐ पं. राकेश शर्मा जी',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppConstants.saffronGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (message.isError)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: theme.colorScheme.error.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  )
                else
                  MarkdownBody(
                    data: message.text,
                    selectable: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                      p: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                      h1: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      h2: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      blockquoteDecoration: BoxDecoration(
                        color: AppConstants.saffronGold.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: const Border(
                          left: BorderSide(
                            color: AppConstants.saffronGold,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _MiniActionButton(
                      icon: Icons.copy_rounded,
                      label: 'Copy',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: message.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('उत्तर कॉपी हो गया'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    ListenableBuilder(
                      listenable: audioService,
                      builder: (context, _) {
                        final speaking = audioService.isSpeaking;
                        return _MiniActionButton(
                          icon: speaking
                              ? Icons.stop_circle_outlined
                              : Icons.volume_up_rounded,
                          label: speaking ? 'Stop' : 'सुनें',
                          onTap: () {
                            if (speaking) {
                              audioService.stopSpeaking();
                            } else {
                              audioService.speak(message.text);
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MiniActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceNotePlayerTile extends StatelessWidget {
  final String audioPath;
  final Duration? duration;
  final AudioChantService audioService;

  const _VoiceNotePlayerTile({
    required this.audioPath,
    required this.duration,
    required this.audioService,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: audioService,
      builder: (context, _) {
        final isPlaying = audioService.isPlayingVoice &&
            audioService.activeVoicePath == audioPath;
        final secs = duration?.inSeconds ?? 0;
        final mm = (secs ~/ 60).toString().padLeft(2, '0');
        final ss = (secs % 60).toString().padLeft(2, '0');
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppConstants.saffronGold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  isPlaying
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_filled_rounded,
                  color: AppConstants.saffronGold,
                  size: 28,
                ),
                onPressed: () => audioService.toggleVoiceNote(audioPath),
              ),
              const SizedBox(width: 8),
              Text(
                'Voice Note ($mm:$ss)',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
