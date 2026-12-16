class ChoghadiyaSlot {
  final String nameHi;
  final String nameEn;
  final String quality; // 'अति शुभ', 'शुभ', 'लाभ', 'सामान्य', 'अशुभ'
  final String timeRange;
  final bool isAuspicious;

  const ChoghadiyaSlot({
    required this.nameHi,
    required this.nameEn,
    required this.quality,
    required this.timeRange,
    required this.isAuspicious,
  });
}

class PanchangSummary {
  final String dateLabel;
  final String vaarHi;
  final String vaarDeity;
  final int vikramSamvat;
  final String pakshaHi;
  final String tithiHi;
  final String rahuKaal;
  final String abhijitMuhurat;
  final List<ChoghadiyaSlot> dayChoghadiya;
  final List<ChoghadiyaSlot> nightChoghadiya;

  const PanchangSummary({
    required this.dateLabel,
    required this.vaarHi,
    required this.vaarDeity,
    required this.vikramSamvat,
    required this.pakshaHi,
    required this.tithiHi,
    required this.rahuKaal,
    required this.abhijitMuhurat,
    required this.dayChoghadiya,
    required this.nightChoghadiya,
  });
}

class PanchangService {
  static const List<String> _tithis = [
    'प्रतिपदा',
    'द्वितीया',
    'तृतीया',
    'चतुर्थी',
    'पंचमी',
    'षष्ठी',
    'सप्तमी',
    'अष्टमी',
    'नवमी',
    'दशमी',
    'एकादशी',
    'द्वादशी',
    'त्रयोदशी',
    'चतुर्दशी',
  ];

  // Weekday index: DateTime.monday == 1 ... DateTime.sunday == 7
  static const Map<int, String> _vaarNames = {
    DateTime.sunday: 'रविवार (Sunday)',
    DateTime.monday: 'सोमवार (Monday)',
    DateTime.tuesday: 'मंगलवार (Tuesday)',
    DateTime.wednesday: 'बुधवार (Wednesday)',
    DateTime.thursday: 'गुरुवार (Thursday)',
    DateTime.friday: 'शुक्रवार (Friday)',
    DateTime.saturday: 'शनिवार (Saturday)',
  };

  static const Map<int, String> _vaarDeities = {
    DateTime.sunday: 'सूर्य देव • आदित्य हृदय स्तोत्र',
    DateTime.monday: 'भगवान शिव • रुद्राभिषेक व शिव चालीसा',
    DateTime.tuesday: 'श्री हनुमान जी • सुंदरकांड व हनुमान चालीसा',
    DateTime.wednesday: 'श्री गणेश जी • गणपति अथर्वशीर्ष',
    DateTime.thursday: 'श्री हरि विष्णु व बृहस्पति देव • भागवत पाठ',
    DateTime.friday: 'माँ लक्ष्मी व जगदम्बा • श्री सूक्त व दुर्गा आरती',
    DateTime.saturday: 'शनि देव व हनुमान जी • दशरथ कृत शनि स्तोत्र',
  };

  static const Map<int, String> _rahuKaalMap = {
    DateTime.sunday: '04:30 PM – 06:00 PM',
    DateTime.monday: '07:30 AM – 09:00 AM',
    DateTime.tuesday: '03:00 PM – 04:30 PM',
    DateTime.wednesday: '12:00 PM – 01:30 PM',
    DateTime.thursday: '01:30 PM – 03:00 PM',
    DateTime.friday: '10:30 AM – 12:00 PM',
    DateTime.saturday: '09:00 AM – 10:30 AM',
  };

  static const List<String> _daySequence = [
    'उद्वेग',
    'चर',
    'लाभ',
    'अमृत',
    'काल',
    'शुभ',
    'रोग',
  ];

  static const List<String> _nightSequence = [
    'शुभ',
    'अमृत',
    'चर',
    'रोग',
    'काल',
    'लाभ',
    'उद्वेग',
  ];

  static const Map<int, int> _dayStartIndex = {
    DateTime.sunday: 0, // Udveg
    DateTime.monday: 3, // Amrit
    DateTime.tuesday: 6, // Rog
    DateTime.wednesday: 2, // Labh
    DateTime.thursday: 5, // Shubh
    DateTime.friday: 1, // Char
    DateTime.saturday: 4, // Kaal
  };

  static const Map<int, int> _nightStartIndex = {
    DateTime.sunday: 0, // Shubh
    DateTime.monday: 2, // Char
    DateTime.tuesday: 4, // Kaal
    DateTime.wednesday: 6, // Udveg
    DateTime.thursday: 1, // Amrit
    DateTime.friday: 3, // Rog
    DateTime.saturday: 5, // Labh
  };

  PanchangSummary calculateForDate(DateTime date) {
    final weekday = date.weekday;

    // Lunar cycle approximation (known new moon reference: 2000-01-06 18:14 UTC)
    final utcDate = DateTime.utc(date.year, date.month, date.day, 12);
    final refNewMoon = DateTime.utc(2000, 1, 6, 18, 14);
    const synodicMonth = 29.53058867;
    final daysSince = utcDate.difference(refNewMoon).inMinutes / 1440.0;
    final moonAge = ((daysSince % synodicMonth) + synodicMonth) % synodicMonth;
    final tithiNum = ((moonAge / synodicMonth) * 30).floor().clamp(0, 29);

    final isShukla = tithiNum < 15;
    final pakshaHi = isShukla ? 'शुक्ल पक्ष' : 'कृष्ण पक्ष';
    final pakshaIndex = isShukla ? tithiNum : tithiNum - 15;
    final tithiHi = pakshaIndex == 14
        ? (isShukla ? 'पूर्णिमा' : 'अमावस्या')
        : _tithis[pakshaIndex];

    // Approximate Vikram Samvat (shifts near Chaitra ~ late March/April)
    final vikramSamvat =
        (date.month > 3 || (date.month == 3 && date.day >= 25))
            ? date.year + 57
            : date.year + 56;

    final daySlots = _buildChoghadiyaSlots(
      sequence: _daySequence,
      startIdx: _dayStartIndex[weekday] ?? 0,
      startHourMinutes: 6 * 60, // 06:00 AM
    );

    final nightSlots = _buildChoghadiyaSlots(
      sequence: _nightSequence,
      startIdx: _nightStartIndex[weekday] ?? 0,
      startHourMinutes: 18 * 60, // 06:00 PM
    );

    final monthNames = [
      '',
      'जनवरी',
      'फ़रवरी',
      'मार्च',
      'अप्रैल',
      'मई',
      'जून',
      'जुलाई',
      'अगस्त',
      'सितम्बर',
      'अक्टूबर',
      'नवम्बर',
      'दिसम्बर',
    ];

    return PanchangSummary(
      dateLabel: '${date.day} ${monthNames[date.month]} ${date.year}',
      vaarHi: _vaarNames[weekday] ?? '',
      vaarDeity: _vaarDeities[weekday] ?? '',
      vikramSamvat: vikramSamvat,
      pakshaHi: pakshaHi,
      tithiHi: '$pakshaHi $tithiHi (लगभग)',
      rahuKaal: _rahuKaalMap[weekday] ?? '',
      abhijitMuhurat:
          weekday == DateTime.wednesday ? 'बुधवार को अभिजीत वर्जित' : '11:52 AM – 12:40 PM',
      dayChoghadiya: daySlots,
      nightChoghadiya: nightSlots,
    );
  }

  List<ChoghadiyaSlot> _buildChoghadiyaSlots({
    required List<String> sequence,
    required int startIdx,
    required int startHourMinutes,
  }) {
    final slots = <ChoghadiyaSlot>[];
    for (int i = 0; i < 8; i++) {
      final name = sequence[(startIdx + i) % sequence.length];
      final fromMin = startHourMinutes + i * 90;
      final toMin = fromMin + 90;
      slots.add(
        ChoghadiyaSlot(
          nameHi: name,
          nameEn: _enName(name),
          quality: _quality(name),
          timeRange: '${_fmt(fromMin)} – ${_fmt(toMin)}',
          isAuspicious: name == 'अमृत' || name == 'शुभ' || name == 'लाभ' || name == 'चर',
        ),
      );
    }
    return slots;
  }

  String _enName(String hi) => switch (hi) {
        'अमृत' => 'Amrit',
        'शुभ' => 'Shubh',
        'लाभ' => 'Labh',
        'चर' => 'Char',
        'रोग' => 'Rog',
        'काल' => 'Kaal',
        _ => 'Udveg',
      };

  String _quality(String hi) => switch (hi) {
        'अमृत' => 'अति उत्तम',
        'शुभ' => 'शुभ',
        'लाभ' => 'लाभकारी',
        'चर' => 'सामान्य/यात्रा',
        _ => 'अशुभ (त्याज्य)',
      };

  String _fmt(int totalMinutes) {
    final wrapped = totalMinutes % (24 * 60);
    final h24 = wrapped ~/ 60;
    final m = wrapped % 60;
    final suffix = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    final mm = m.toString().padLeft(2, '0');
    return '$h12:$mm $suffix';
  }
}
