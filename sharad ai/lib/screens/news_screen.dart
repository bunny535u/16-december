import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/app_constants.dart';
import '../models/news_item.dart';
import '../services/news_service.dart';

class NewsScreen extends StatefulWidget {
  final ValueChanged<String> onSummarizeWithAi;

  const NewsScreen({
    super.key,
    required this.onSummarizeWithAi,
  });

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final NewsService _newsService = NewsService();
  int _selectedFeedIndex = 0;
  Future<List<NewsItem>>? _futureNews;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  void _loadFeed() {
    final source = kNewsFeeds[_selectedFeedIndex];
    setState(() {
      _futureNews = _newsService.fetchFeed(source.url);
    });
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
          child: Row(
            children: kNewsFeeds.asMap().entries.map((e) {
              final selected = e.key == _selectedFeedIndex;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(e.value.title),
                  selected: selected,
                  onSelected: (_) {
                    _selectedFeedIndex = e.key;
                    _loadFeed();
                  },
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _loadFeed(),
            child: FutureBuilder<List<NewsItem>>(
              future: _futureNews,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off_rounded, size: 48),
                          const SizedBox(height: 10),
                          Text(
                            'समाचार लोड नहीं हो सके:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _loadFeed,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('पुनः प्रयास करें'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final items = snapshot.data ?? [];
                if (items.isEmpty) {
                  return const Center(child: Text('अभी कोई समाचार उपलब्ध नहीं है।'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                  itemCount: items.length,
                  itemBuilder: (context, idx) {
                    final item = items[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppConstants.geminiBlue
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item.source,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppConstants.geminiBlue,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  item.publishedAt,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => _openUrl(item.link),
                                  icon: const Icon(Icons.open_in_new_rounded,
                                      size: 16),
                                  label: const Text('पूरा पढ़ें'),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.tonalIcon(
                                  onPressed: () {
                                    widget.onSummarizeWithAi(
                                      'इस ताज़ा समाचार को सरल हिन्दी/Hinglish में संक्षिप्त और स्पष्ट रूप से समझाएं:\n"${item.title}" (${item.source})',
                                    );
                                  },
                                  icon: const Icon(Icons.auto_awesome_rounded,
                                      size: 16),
                                  label: const Text('AI सार'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
