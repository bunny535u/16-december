import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants/app_constants.dart';
import '../data/aarti_data.dart';
import '../data/pooja_vidhi_data.dart';
import '../models/aarti_item.dart';
import '../services/audio_chant_service.dart';
import '../services/panchang_service.dart';
import '../services/settings_service.dart';
import 'aarti_detail_screen.dart';

class PoojaSuiteScreen extends StatefulWidget {
  final SettingsService settings;
  final AudioChantService audioService;
  final ValueChanged<String> onAskAi;

  const PoojaSuiteScreen({
    super.key,
    required this.settings,
    required this.audioService,
    required this.onAskAi,
  });

  @override
  State<PoojaSuiteScreen> createState() => _PoojaSuiteScreenState();
}

class _PoojaSuiteScreenState extends State<PoojaSuiteScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final PanchangService _panchangService = PanchangService();
  String _searchQuery = '';
  DevotionalCategory? _selectedCat;
  String _selectedMantra = 'ॐ नमः शिवाय';
  int _malaTarget = 108;

  static const List<String> _mantraOptions = [
    'ॐ नमः शिवाय',
    'ॐ नमो भगवते वासुदेवाय',
    'श्री राम जय राम जय जय राम',
    'ॐ गं गणपतये नमः',
    'ॐ त्र्यम्बकं यजामहे...',
    'हरे कृष्ण हरे राम',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(14, 4, 14, 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppConstants.saffronGold.withValues(alpha: 0.20),
                AppConstants.geminiPurple.withValues(alpha: 0.14),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppConstants.saffronGold.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              const Text('🪔', style: TextStyle(fontSize: 26)),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'पूजा-पाठ एवं श्रीमद्भागवत संगम',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    Text(
                      'पं. राकेश शर्मा (लाला ममा) • खमरौंध, कोतमा',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppConstants.sacredGold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'घंटी बजाएं (Bell)',
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  widget.audioService.playTempleBell();
                },
                icon: const Icon(Icons.notifications_active_rounded,
                    color: AppConstants.saffronGold),
              ),
              IconButton(
                tooltip: 'शंखनाद (Shankh)',
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  widget.audioService.playShankh();
                },
                icon: const Icon(Icons.graphic_eq_rounded,
                    color: AppConstants.sacredGold),
              ),
            ],
          ),
        ),
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppConstants.saffronGold,
          labelColor: AppConstants.saffronGold,
          tabs: const [
            Tab(text: 'आरती संग्रह'),
            Tab(text: 'पूजा विधि व भागवत'),
            Tab(text: 'पंचांग व मुहूर्त'),
            Tab(text: 'जप माला (108)'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAartiTab(),
              _buildVidhiTab(),
              _buildPanchangTab(),
              _buildMalaTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAartiTab() {
    final filtered = kDevotionalCollection.where((item) {
      final matchesCat =
          _selectedCat == null || item.category == _selectedCat;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.titleHi.toLowerCase().contains(q) ||
          item.titleEn.toLowerCase().contains(q) ||
          item.deity.toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'आरती, चालीसा या मंत्र खोजें (e.g. गणेश, भागवत, शिव)...',
              prefixIcon: Icon(Icons.search_rounded),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              FilterChip(
                label: const Text('सभी'),
                selected: _selectedCat == null,
                onSelected: (_) => setState(() => _selectedCat = null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('आरती'),
                selected: _selectedCat == DevotionalCategory.aarti,
                onSelected: (_) =>
                    setState(() => _selectedCat = DevotionalCategory.aarti),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('चालीसा'),
                selected: _selectedCat == DevotionalCategory.chalisa,
                onSelected: (_) =>
                    setState(() => _selectedCat = DevotionalCategory.chalisa),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('वैदिक मंत्र'),
                selected: _selectedCat == DevotionalCategory.mantraStotra,
                onSelected: (_) => setState(
                    () => _selectedCat = DevotionalCategory.mantraStotra),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filtered.length,
            itemBuilder: (context, idx) {
              final item = filtered[idx];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: item.accentColor.withValues(alpha: 0.18),
                    child: Text(item.iconEmoji,
                        style: const TextStyle(fontSize: 22)),
                  ),
                  title: Text(
                    item.titleHi,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${item.deity} • ${item.titleEn}'),
                  trailing: const Icon(Icons.play_circle_outline_rounded,
                      color: AppConstants.saffronGold),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AartiDetailScreen(
                          item: item,
                          audioService: widget.audioService,
                          onAskAi: widget.onAskAi,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVidhiTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: kPoojaVidhis.length,
      itemBuilder: (context, idx) {
        final v = kPoojaVidhis[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: Text(v.iconEmoji, style: const TextStyle(fontSize: 26)),
            title: Text(
              v.titleHi,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(v.subtitle, style: const TextStyle(fontSize: 12)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppConstants.saffronGold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      v.mantraSanskrit,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppConstants.sacredGold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(v.mantraMeaning, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'पूजन सामग्री:',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 4),
              ...v.samagri.map(
                (s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ',
                          style: TextStyle(color: AppConstants.saffronGold)),
                      Expanded(child: Text(s)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'क्रमबद्ध विधि:',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 4),
              ...v.steps.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.key + 1}. ',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppConstants.geminiBlue,
                            ),
                          ),
                          Expanded(child: Text(e.value)),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        widget.audioService.speak(v.mantraSanskrit);
                      },
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('मंत्र सुनें'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        widget.onAskAi(
                          '${v.titleHi} के लिए खमरौंध (कोतमा, मध्य प्रदेश) स्थान और यजमान के नाम के लिए पूर्ण शास्त्रीय संस्कृत संकल्प व मुख्य मंत्र लिखकर दें।',
                        );
                      },
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('AI संकल्प बनवाएं'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPanchangTab() {
    final p = _panchangService.calculateForDate(DateTime.now());
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wb_sunny_rounded,
                        color: AppConstants.saffronGold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'आज का पंचांग • ${p.dateLabel}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),
                _panchangRow('वार (Day)', p.vaarHi),
                _panchangRow('विक्रम संवत्', '${p.vikramSamvat}'),
                _panchangRow('तिथि (अनुमानित)', p.tithiHi),
                _panchangRow('आज के देवता / पाठ', p.vaarDeity),
                _panchangRow('अभिजीत मुहूर्त', p.abhijitMuhurat),
                _panchangRow('राहुकाल (अशुभ)', p.rahuKaal),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      widget.onAskAi(
                        'आज (${p.dateLabel}, ${p.vaarHi}) के पूजा-पाठ, शुभ मुहूर्त और विशेष उपाय बताएं।',
                      );
                    },
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Sharad AI से विस्तृत मुहूर्त पूछें'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'दिन का चौघड़िया (06:00 AM – 06:00 PM)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        ...p.dayChoghadiya.map(_buildChoghadiyaTile),
        const SizedBox(height: 14),
        const Text(
          'रात्रि का चौघड़िया (06:00 PM – 06:00 AM)',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 8),
        ...p.nightChoghadiya.map(_buildChoghadiyaTile),
      ],
    );
  }

  Widget _panchangRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildChoghadiyaTile(ChoghadiyaSlot slot) {
    final badgeColor =
        slot.isAuspicious ? Colors.greenAccent.shade400 : Colors.redAccent;
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: Icon(
          slot.isAuspicious
              ? Icons.check_circle_outline_rounded
              : Icons.do_not_disturb_on_outlined,
          color: badgeColor,
        ),
        title: Text('${slot.nameHi} (${slot.nameEn}) — ${slot.quality}'),
        trailing: Text(
          slot.timeRange,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildMalaTab() {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final beads = widget.settings.currentBeadCount;
        final totalMalas = widget.settings.totalMalaCount;
        final progress = (beads / _malaTarget).clamp(0.0, 1.0);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedMantra,
                decoration: const InputDecoration(
                  labelText: 'जप मंत्र चुनें',
                  prefixIcon: Icon(Icons.self_improvement_rounded),
                ),
                items: _mantraOptions
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedMantra = v);
                },
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [11, 21, 51, 108].map((t) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text('$t'),
                      selected: _malaTarget == t,
                      onSelected: (_) => setState(() => _malaTarget = t),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  final next = beads + 1;
                  if (next >= _malaTarget) {
                    HapticFeedback.heavyImpact();
                    widget.audioService.playTempleBell();
                    widget.settings.updateMalaProgress(0, totalMalas + 1);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('१ माला ($_malaTarget जप) पूर्ण हुई! ॐ नमः शिवाय 🙏'),
                      ),
                    );
                  } else {
                    widget.settings.updateMalaProgress(next, totalMalas);
                  }
                },
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 210,
                        height: 210,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 12,
                          backgroundColor: Colors.white12,
                          color: AppConstants.saffronGold,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('📿', style: TextStyle(fontSize: 34)),
                          Text(
                            '$beads / $_malaTarget',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Text(
                            'मनका जपने हेतु स्पर्श करें',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.workspace_premium_rounded,
                      color: AppConstants.sacredGold),
                  title: const Text('कुल पूर्ण मालाएँ (Total Malas)'),
                  trailing: Text(
                    '$totalMalas',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppConstants.saffronGold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () =>
                        widget.audioService.speak(_selectedMantra, rate: 0.40),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('मंत्र उच्चारण सुनें'),
                  ),
                  const SizedBox(width: 12),
                  TextButton.icon(
                    onPressed: () =>
                        widget.settings.updateMalaProgress(0, totalMalas),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reset Bead'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
