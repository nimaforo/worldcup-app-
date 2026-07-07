class WorldCupMatch {
  final String homeTeam;
  final String awayTeam;
  final String homeLogo;
  final String awayLogo;
  final String score;
  final String status;
  final String date;
  final List<String> scorers; // لیست جدید برای ذخیره نام گل‌زنان
  final String stage;
  
  WorldCupMatch({
    required this.homeTeam,
    required this.awayTeam,
    required this.homeLogo,
    required this.awayLogo,
    required this.score,
    required this.status,
    required this.date,
    required this.scorers,
    required this.stage
  });

  factory WorldCupMatch.fromJson(Map<String, dynamic> json) {
    // استخراج گل‌ها
    final homeScore = json['score']?['fullTime']?['home'] ?? 0;
    final awayScore = json['score']?['fullTime']?['away'] ?? 0;
    
    // استخراج و پردازش زنندگان گل از بخش goals در API
    List<String> scorersList = [];
    final List<dynamic> goals = json['goals'] ?? [];
    for (var goal in goals) {
      final playerName = goal['scorer']?['name'] ?? 'نامشخص';
      final minute = goal['minute'] ?? '';

      
      // ذخیره به فرمت: "مسی (دقیقه ۳۴) - آرژانتین"
      scorersList.add("$playerName ($minute')");
    }

    // فرمت‌دهی تاریخ
    String rawDate = json['utcDate'] ?? '';
    String formattedDate = rawDate.isNotEmpty ? rawDate.substring(0, 10) : 'تاریخ نامشخص';

    return WorldCupMatch(
      homeTeam: json['homeTeam']?['name'] ?? 'میزبان',
      awayTeam: json['awayTeam']?['name'] ?? 'میهمان',
      homeLogo: json['homeTeam']?['crest'] ?? '',
      awayLogo: json['awayTeam']?['crest'] ?? '',
      score: json['status'] == 'TIMED' ? 'vs' : '$homeScore - $awayScore',
      status: json['status'] ?? 'TIMED',
      date: formattedDate,
      scorers: scorersList,
      stage: json['stage'] ?? 'GROUP_STAGE',
    );
  }
}