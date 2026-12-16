import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../models/news_item.dart';

class NewsService {
  Future<List<NewsItem>> fetchFeed(String feedUrl) async {
    final response = await http
        .get(
          Uri.parse(feedUrl),
          headers: {
            'User-Agent': 'Mozilla/5.0 (Linux; Android 14) SharadAI/1.0',
          },
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('समाचार लोड करने में समस्या (${response.statusCode})');
    }

    final doc = XmlDocument.parse(response.body);
    final items = doc.findAllElements('item');

    return items.take(25).map((item) {
      final rawTitle = item.getElement('title')?.innerText.trim() ?? '';
      final link = item.getElement('link')?.innerText.trim() ?? '';
      final pubDate = item.getElement('pubDate')?.innerText.trim() ?? '';
      final rawDesc = item.getElement('description')?.innerText.trim() ?? '';
      final sourceElem = item.getElement('source')?.innerText.trim() ?? '';

      // Google News titles often end with " - Source Name"
      String cleanTitle = rawTitle;
      String inferredSource = sourceElem;
      final dashIndex = rawTitle.lastIndexOf(' - ');
      if (dashIndex > 10 && inferredSource.isEmpty) {
        cleanTitle = rawTitle.substring(0, dashIndex).trim();
        inferredSource = rawTitle.substring(dashIndex + 3).trim();
      }

      return NewsItem(
        title: cleanTitle,
        link: link,
        source: inferredSource.isEmpty ? 'News' : inferredSource,
        publishedAt: _formatRssDate(pubDate),
        summary: _stripHtml(rawDesc),
      );
    }).toList();
  }

  String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _formatRssDate(String raw) {
    if (raw.isEmpty) return '';
    // Keep readable date + time portion from RFC-822 string
    final parts = raw.split(' ');
    if (parts.length >= 5) {
      return '${parts[0]} ${parts[1]} ${parts[2]} • ${parts[4].substring(0, 5)}';
    }
    return raw;
  }
}
