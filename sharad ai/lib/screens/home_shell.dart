import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/chat_message.dart';
import '../services/audio_chant_service.dart';
import '../services/gemini_service.dart';
import '../services/settings_service.dart';
import '../widgets/sharad_logo.dart';
import 'chat_screen.dart';
import 'image_editor_screen.dart';
import 'news_screen.dart';
import 'pooja_suite_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  final SettingsService settings;
  final GeminiService geminiService;
  final AudioChantService audioService;

  const HomeShell({
    super.key,
    required this.settings,
    required this.geminiService,
    required this.audioService,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedTab = 0;
  ChatSession? _activeSession;
  String? _pendingPrompt;

  void _openNewChat() {
    setState(() {
      _activeSession = null;
      _selectedTab = 0;
    });
  }

  void _askAiInChat(String prompt) {
    setState(() {
      _pendingPrompt = prompt;
      _selectedTab = 0;
    });
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          settings: widget.settings,
          geminiService: widget.geminiService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 6,
        title: Row(
          children: [
            const SharadLogo(size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppConstants.geminiAstroGradient.createShader(b),
                        child: const Text(
                          'Sharad AI',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppConstants.saffronGold.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Astro & Puja',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppConstants.saffronGold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'पं. राकेश शर्मा (लाला ममा) • खमरौंध',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppConstants.sacredGold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_selectedTab == 0)
            IconButton(
              tooltip: 'New Chat',
              onPressed: _openNewChat,
              icon: const Icon(Icons.edit_square),
            ),
          IconButton(
            tooltip: 'Settings & Parivar',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      drawer: _buildGeminiDrawer(context),
      body: IndexedStack(
        index: _selectedTab,
        children: [
          ChatScreen(
            settings: widget.settings,
            geminiService: widget.geminiService,
            audioService: widget.audioService,
            activeSession: _activeSession,
            onSessionUpdated: (session) {
              _activeSession = session;
              widget.settings.saveSession(session);
            },
            onOpenSettings: _openSettings,
            pendingPrompt: _pendingPrompt,
            onPendingPromptConsumed: () => _pendingPrompt = null,
          ),
          PoojaSuiteScreen(
            settings: widget.settings,
            audioService: widget.audioService,
            onAskAi: _askAiInChat,
          ),
          ImageEditorScreen(
            settings: widget.settings,
            geminiService: widget.geminiService,
          ),
          NewsScreen(
            onSummarizeWithAi: _askAiInChat,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (idx) => setState(() => _selectedTab = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'AI Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.temple_hindu_outlined),
            selectedIcon: Icon(Icons.temple_hindu_rounded),
            label: 'पूजा-पाठ',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_fix_high_outlined),
            selectedIcon: Icon(Icons.auto_fix_high_rounded),
            label: 'Photo Edit',
          ),
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper_rounded),
            label: 'Live News',
          ),
        ],
      ),
    );
  }

  Widget _buildGeminiDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppConstants.saffronGold.withValues(alpha: 0.22),
                    AppConstants.geminiBlue.withValues(alpha: 0.14),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SharadLogo(size: 40, animate: true),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sharad AI',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                            Text(
                              'Made by Sharad (Shahdol)',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'समर्पित: पं. राकेश शर्मा (लाला ममा)\nखमरौंध, कोतमा (मध्य प्रदेश)',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppConstants.sacredGold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    Navigator.pop(context);
                    _openNewChat();
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('नई बातचीत (New Chat)'),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'पिछली बातचीत (History)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.settings,
                builder: (context, _) {
                  final list = widget.settings.sessions;
                  if (list.isEmpty) {
                    return const Center(
                      child: Text(
                        'अभी कोई चैट इतिहास नहीं है',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (ctx, i) {
                      final s = list[i];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.chat_bubble_outline_rounded,
                            size: 18),
                        title: Text(
                          s.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => widget.settings.deleteSession(s.id),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          setState(() {
                            _activeSession = s;
                            _selectedTab = 0;
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: const Text('Settings & Parivar Samman'),
              onTap: () {
                Navigator.pop(context);
                _openSettings();
              },
            ),
          ],
        ),
      ),
    );
  }
}
