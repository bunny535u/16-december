import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants/app_constants.dart';
import '../models/aarti_item.dart';
import '../services/audio_chant_service.dart';

class AartiDetailScreen extends StatefulWidget {
  final AartiItem item;
  final AudioChantService audioService;
  final ValueChanged<String> onAskAi;

  const AartiDetailScreen({
    super.key,
    required this.item,
    required this.audioService,
    required this.onAskAi,
  });

  @override
  State<AartiDetailScreen> createState() => _AartiDetailScreenState();
}

class _AartiDetailScreenState extends State<AartiDetailScreen> {
  bool _showHinglish = false;
  double _fontSize = 18;
  double _speechRate = 0.43;

  @override
  void dispose() {
    widget.audioService.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lyrics =
        _showHinglish ? widget.item.lyricsHinglish : widget.item.lyricsHi;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item.titleHi),
        actions: [
          IconButton(
            tooltip: 'मंदिर घंटी (Bell)',
            onPressed: widget.audioService.playTempleBell,
            icon: const Icon(Icons.notifications_active_rounded,
                color: AppConstants.saffronGold),
          ),
          IconButton(
            tooltip: 'शंख ध्वनि (Shankh)',
            onPressed: widget.audioService.playShankh,
            icon: const Icon(Icons.graphic_eq_rounded,
                color: AppConstants.sacredGold),
          ),
          IconButton(
            tooltip: 'Share',
            onPressed: () {
              Share.share(
                '${widget.item.titleHi}\n\n$lyrics\n\n— Shared via Sharad AI (Dedicated to Pandit Rakesh Sharma)',
              );
            },
            icon: const Icon(Icons.share_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.item.accentColor.withValues(alpha: 0.22),
                  AppConstants.saffronGold.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.item.accentColor.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(widget.item.iconEmoji,
                        style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.titleEn,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            widget.item.deity,
                            style: TextStyle(
                              color: widget.item.accentColor,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('हिन्दी')),
                        ButtonSegment(value: true, label: Text('Eng')),
                      ],
                      selected: {_showHinglish},
                      onSelectionChanged: (val) {
                        setState(() => _showHinglish = val.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.item.significance,
                  style: const TextStyle(fontSize: 12.5, height: 1.35),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: SelectableText(
                lyrics,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: _fontSize,
                  height: 1.75,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Font Smaller',
                      onPressed: () => setState(
                          () => _fontSize = (_fontSize - 2).clamp(14, 28)),
                      icon: const Icon(Icons.text_decrease_rounded),
                    ),
                    IconButton(
                      tooltip: 'Font Larger',
                      onPressed: () => setState(
                          () => _fontSize = (_fontSize + 2).clamp(14, 28)),
                      icon: const Icon(Icons.text_increase_rounded),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: widget.audioService,
                        builder: (context, _) {
                          final playing = widget.audioService.isSpeaking;
                          return FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: playing
                                  ? AppConstants.tilakRed
                                  : AppConstants.saffronGold,
                              foregroundColor:
                                  playing ? Colors.white : Colors.black,
                            ),
                            onPressed: () {
                              if (playing) {
                                widget.audioService.stopSpeaking();
                              } else {
                                widget.audioService.speak(
                                  widget.item.lyricsHi,
                                  rate: _speechRate,
                                );
                              }
                            },
                            icon: Icon(playing
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded),
                            label: Text(
                              playing ? 'गायन रोकें (Stop)' : 'आरती सुनें (Play)',
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: 'AI से भावार्थ पूछें',
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onAskAi(
                          '${widget.item.titleHi} का भावार्थ और पूजा में इसका महत्व विस्तार से बताएं।',
                        );
                      },
                      icon: const Icon(Icons.auto_awesome_rounded),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Text('गति (Speed):', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: _speechRate,
                        min: 0.30,
                        max: 0.65,
                        onChanged: (v) => setState(() => _speechRate = v),
                      ),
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
