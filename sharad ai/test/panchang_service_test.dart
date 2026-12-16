import 'package:flutter_test/flutter_test.dart';
import 'package:sharad_ai/core/constants/app_constants.dart';
import 'package:sharad_ai/data/aarti_data.dart';
import 'package:sharad_ai/services/panchang_service.dart';

void main() {
  group('PanchangService', () {
    test('calculates valid day and night choghadiya slots', () {
      final service = PanchangService();
      final summary = service.calculateForDate(DateTime(2026, 12, 16));

      expect(summary.dayChoghadiya.length, 8);
      expect(summary.nightChoghadiya.length, 8);
      expect(summary.vikramSamvat, 2083);
      expect(summary.vaarHi, contains('बुधवार'));
    });
  });

  group('Sharad AI Identity & Collection', () {
    test('system prompt honors Sharad, Pandit Rakesh Sharma, and family', () {
      final prompt = AppConstants.buildSystemPrompt(ReplyLengthMode.auto);

      expect(prompt, contains('Sharad'));
      expect(prompt, contains('Shahdol'));
      expect(prompt, contains('Pandit Rakesh Sharma'));
      expect(prompt, contains('Lala Mama'));
      expect(prompt, contains('Khamraudh'));
      expect(prompt, contains('Kotma'));
      expect(prompt, contains('Usha Mami'));
      expect(prompt, contains('Dheeraj Mama'));
      expect(prompt, contains('Pankaj Mama'));
      expect(prompt, contains('Paro Mausi'));
      expect(prompt, contains('Pammi'));
      expect(prompt, contains('Nani Ji'));
    });

    test('devotional collection includes Bhagwat Aarti & Hanuman Chalisa', () {
      final ids = kDevotionalCollection.map((e) => e.id).toSet();
      expect(ids, contains('bhagwat_aarti'));
      expect(ids, contains('ganesh_aarti'));
      expect(ids, contains('hanuman_chalisa'));
      expect(ids, contains('mahamrityunjaya_gayatri'));
      expect(AppConstants.defaultChatModel, 'gemini-3.5-flash-lite');
      expect(AppConstants.availableChatModels, contains('gemini-3.5-flash-lite'));
    });
  });
}
