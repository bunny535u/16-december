import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/app_constants.dart';
import '../services/gemini_service.dart';
import '../services/settings_service.dart';
import '../widgets/sharad_logo.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsService settings;
  final GeminiService geminiService;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.geminiService,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _apiKeyController;
  bool _obscureKey = true;
  bool _testing = false;
  bool _loadingModels = false;
  String? _testStatus;
  List<String> _liveModels = [];

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController(text: widget.settings.apiKey);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadLiveModels() async {
    await widget.settings.setApiKey(_apiKeyController.text);
    if (!widget.settings.hasApiKey) return;

    setState(() => _loadingModels = true);
    try {
      final fetched =
          await widget.geminiService.fetchAvailableModels(widget.settings.apiKey);
      if (!mounted) return;
      setState(() {
        _liveModels = fetched;
        _loadingModels = false;
      });
      if (fetched.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${fetched.length} लाइव Gemini मॉडल लोड हुए ✅')),
        );
      }
    } catch (_) {
      if (mounted) setState(() => _loadingModels = false);
    }
  }

  Future<void> _saveAndTest() async {
    await widget.settings.setApiKey(_apiKeyController.text);
    setState(() {
      _testing = true;
      _testStatus = null;
    });

    try {
      await widget.geminiService.testConnection(
        apiKey: widget.settings.apiKey,
        model: widget.settings.chatModel,
      );
      final fetched =
          await widget.geminiService.fetchAvailableModels(widget.settings.apiKey);
      if (!mounted) return;
      setState(() {
        _testing = false;
        if (fetched.isNotEmpty) _liveModels = fetched;
        _testStatus = 'सफलतापूर्वक जुड़ गया! Gemini AI तैयार है ✅';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testStatus = 'त्रुटि: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Parivar Samman')),
      body: ListenableBuilder(
        listenable: widget.settings,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Parivar & Dedication Tribute Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SharadLogo(size: 72, animate: true),
                      const SizedBox(height: 10),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppConstants.geminiAstroGradient.createShader(b),
                        child: const Text(
                          'Sharad AI',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'समर्पित: आदरणीय पंडित राकेश शर्मा (लाला ममा) जी',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppConstants.sacredGold,
                        ),
                      ),
                      const Text(
                        'निवासी: खमरौंध (कोतमा के पास, मध्य प्रदेश)',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5),
                      ),
                      const Divider(height: 22),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'परिवार एवं निर्माता परिचय (Parivar & Creator):',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '• निर्माता (Creator): शरद (शहडोल, म.प्र.) — लाला ममा की बहन के सुपुत्र (भांजा), जिन्होंने अत्यंत श्रद्धा और स्नेह से यह बुद्धिमान AI ऐप बनाया है।\n'
                        '• लाला ममा (पं. राकेश शर्मा जी): खमरौंध के सुप्रसिद्ध विद्वान पंडित जी, जो अत्यंत मधुर एवं भावपूर्ण श्रीमद्भागवत कथा सुनाते हैं।\n'
                        '• पूज्य मामी जी: श्रीमती उषा शर्मा जी (लाला ममा की धर्मपत्नी)\n'
                        '• मामा जी एवं मौसी जी: धीरज मामा (मंझले भाई), पंकज मामा (सबसे छोटे भाई) एवं पारो मौसी (सबसे छोटी बहन)\n'
                        '• विशेष स्नेह व प्रार्थना: कक्का की पुत्री पम्मी के सुपुत्र (जो नानी जी के अस्वस्थ होने पर मिलने आए) एवं आदरणीय नानी जी के शीघ्र पूर्ण स्वास्थ्य लाभ की ईश्वर से प्रार्थना। 🙏',
                        style: TextStyle(fontSize: 13, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Gemini API Key Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gemini API Configuration',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _apiKeyController,
                        obscureText: _obscureKey,
                        decoration: InputDecoration(
                          labelText: 'Gemini API Key',
                          hintText: 'AIza...',
                          prefixIcon: const Icon(Icons.key_rounded),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureKey
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                            ),
                            onPressed: () =>
                                setState(() => _obscureKey = !_obscureKey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _testing ? null : _saveAndTest,
                              icon: _testing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_outline),
                              label: Text(_testing ? 'जांच रहा है...' : 'Save & Test'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () {
                              launchUrl(
                                Uri.parse('https://aistudio.google.com/apikey'),
                                mode: LaunchMode.externalApplication,
                              );
                            },
                            child: const Text('Get Free Key'),
                          ),
                        ],
                      ),
                      if (_testStatus != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _testStatus!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: _testStatus!.contains('✅')
                                ? Colors.greenAccent
                                : Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Model & Preferences Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'AI Model & Preferences',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _loadingModels ? null : _loadLiveModels,
                            icon: _loadingModels
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Live Models'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Builder(
                        builder: (_) {
                          final chatOptions = <String>{
                            widget.settings.chatModel,
                            ...AppConstants.availableChatModels,
                            ..._liveModels,
                          }.toList();
                          final imageOptions = <String>{
                            widget.settings.imageModel,
                            ...AppConstants.availableImageModels,
                            ..._liveModels.where(
                              (m) =>
                                  m.contains('image') || m.contains('banana'),
                            ),
                          }.toList();
                          return Column(
                            children: [
                              DropdownButtonFormField<String>(
                                value: widget.settings.chatModel,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Gemini Chat Model',
                                ),
                                items: chatOptions
                                    .map((m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(
                                            m,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) widget.settings.setChatModel(v);
                                },
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                value: widget.settings.imageModel,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Gemini AI Image Edit Model',
                                ),
                                items: imageOptions
                                    .map((m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(
                                            m,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    widget.settings.setImageModel(v);
                                  }
                                },
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'उत्तर का आकार (Reply Length):',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      SegmentedButton<ReplyLengthMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ReplyLengthMode.auto,
                            label: Text('Auto', maxLines: 1, softWrap: false),
                          ),
                          ButtonSegment(
                            value: ReplyLengthMode.concise,
                            label: Text('Short', maxLines: 1, softWrap: false),
                          ),
                          ButtonSegment(
                            value: ReplyLengthMode.detailed,
                            label:
                                Text('Detailed', maxLines: 1, softWrap: false),
                          ),
                        ],
                        selected: {widget.settings.replyMode},
                        onSelectionChanged: (s) =>
                            widget.settings.setReplyMode(s.first),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Theme (रंग रूप):',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                          ),
                        ],
                        selected: {widget.settings.themeMode},
                        onSelectionChanged: (s) =>
                            widget.settings.setThemeMode(s.first),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
