class WorldCupMatch {
  final String homeTeam;
  final String awayTeam;
  final String homeLogo;
  final String awayLogo;
  final String score;
  final String status;
  final String date;
  final String kickoff;
  final String kickoffUtc;
  final String stadium;
  final String city;
  final String referee;
  final int matchNumber;
  final String stage;
  final List<String> scorers;

  WorldCupMatch({
    required this.homeTeam,
    required this.awayTeam,
    required this.homeLogo,
    required this.awayLogo,
    required this.score,
    required this.status,
    required this.date,
    required this.kickoff,
    required this.kickoffUtc,
    required this.stadium,
    required this.city,
    required this.referee,
    required this.matchNumber,
    required this.stage,
    required this.scorers,
  });

  factory WorldCupMatch.fromJson(Map<String, dynamic> json) {
    // 1. دریافت ایمن نام تیم‌ها
    String getTeamName(dynamic teamData, String defaultName) {
      if (teamData is Map<String, dynamic>) {
        return teamData['name']?.toString() ?? defaultName;
      } else if (teamData != null) {
        return teamData.toString();
      }
      return defaultName;
    }

    final String hTeam = getTeamName(json['home_team'] ?? json['homeTeam'], 'میزبان');
    final String aTeam = getTeamName(json['away_team'] ?? json['awayTeam'], 'میهمان');

    // 2. ساخت لینک پرچم/لوگو با پشتیبانی از FlagCDN
    String getTeamLogo(dynamic teamData, String teamName) {
      String logoUrl = '';
      
      if (teamData is Map<String, dynamic>) {
        logoUrl = teamData['flag']?.toString() ??
            teamData['logo']?.toString() ??
            teamData['crest']?.toString() ??
            '';
      }

      // اگر لینک کامل بود از همان استفاده کن
      if (logoUrl.startsWith('http')) {
        return logoUrl;
      }

      // اگر کد کشور ۲ حرفی بود (مثلا 'ar' یا 'br')
      if (logoUrl.length == 2) {
        return 'https://flagcdn.com/w160/${logoUrl.toLowerCase()}.png';
      }

      // اگر API لوگو نفرستاده بود، بر اساس نام تیم لینک پرچم را تولید کن
      final String code = _getCountryCodeByName(teamName);
      return 'https://flagcdn.com/w160/$code.png';
    }

    final String hLogo = getTeamLogo(json['home_team'] ?? json['homeTeam'], hTeam);
    final String aLogo = getTeamLogo(json['away_team'] ?? json['awayTeam'], aTeam);

    // 3. دریافت ایمن گل‌ها
    final int homeScore = json['home_score'] ??
        json['homeScore'] ??
        json['score']?['fullTime']?['home'] ??
        0;
    final int awayScore = json['away_score'] ??
        json['awayScore'] ??
        json['score']?['fullTime']?['away'] ??
        0;

    // 4. استخراج لیست گل‌زنان
    List<String> scorersList = [];
    final List<dynamic> goals = json['goals'] as List<dynamic>? ?? [];

    for (var goal in goals) {
      if (goal is Map<String, dynamic>) {
        String playerName = 'نامشخص';
        if (goal['scorer'] is Map) {
          playerName = goal['scorer']['name']?.toString() ?? 'نامشخص';
        } else if (goal['player_name'] != null) {
          playerName = goal['player_name'].toString();
        } else if (goal['scorer'] != null) {
          playerName = goal['scorer'].toString();
        }

        final String minute = goal['minute']?.toString() ?? '';
        scorersList.add(minute.isNotEmpty ? "$playerName ($minute')" : playerName);
      }
    }

    // 5. تاریخ و وضعیت
    String rawDate = (json['date'] ?? json['utcDate'] ?? json['match_date'] ?? '').toString();
    String formattedDate = rawDate.length >= 10 ? rawDate.substring(0, 10) : 'تاریخ نامشخص';
    String matchStatus = json['status']?.toString() ?? 'SCHEDULED';
    String matchStage = json['stage']?.toString() ?? json['round']?.toString() ?? 'مرحله گروهی';
    final String stadiumName = json['stadium']?.toString() ?? json['venue']?.toString() ?? '';
    final String cityName = json['city']?.toString() ?? '';
    final String kickoffTime = json['kickoff']?.toString() ?? json['kickoffUtc']?.toString() ?? '';
    final String kickoffUtcTime = json['kickoffUtc']?.toString() ?? '';
    final String refereeName = json['referee'] is Map<String, dynamic>
        ? json['referee']['name']?.toString() ?? ''
        : json['referee']?.toString() ?? '';
    final int matchNo = int.tryParse(json['matchNo']?.toString() ?? json['match_number']?.toString() ?? '') ?? 0;

    return WorldCupMatch(
      homeTeam: hTeam,
      awayTeam: aTeam,
      homeLogo: hLogo,
      awayLogo: aLogo,
      score: (matchStatus == 'SCHEDULED' || matchStatus == 'TIMED')
          ? 'vs'
          : '$homeScore - $awayScore',
      status: matchStatus,
      date: formattedDate,
      kickoff: kickoffTime,
      kickoffUtc: kickoffUtcTime,
      stadium: stadiumName,
      city: cityName,
      referee: refereeName,
      matchNumber: matchNo,
      scorers: scorersList,
      stage: matchStage,
    );
  }

  bool get isFinished {
    final normalized = status.toUpperCase();
    return normalized == 'FINISHED' || normalized == 'ENDED' || normalized == 'FT';
  }

  String get normalizedStatus {
    switch (status.toUpperCase()) {
      case 'FINISHED':
      case 'ENDED':
      case 'FT':
        return 'پایان یافته';
      case 'IN_PLAY':
      case 'PLAYING':
      case 'LIVE':
        return 'در حال برگزاری';
      case 'SCHEDULED':
      case 'TIMED':
      case 'NS':
        return 'برگزار نشده';
      default:
        return status;
    }
  }

  String get displayKickoff => kickoff.isNotEmpty ? kickoff : 'نامشخص';

  String get displayKickoffUtc => kickoffUtc.isNotEmpty ? kickoffUtc : 'نامشخص';

  String get displayStadium => stadium.isNotEmpty ? stadium : 'نامشخص';

  String get displayCity => city.isNotEmpty ? city : 'نامشخص';

  String get displayReferee => referee.isNotEmpty ? referee : 'نامشخص';

  String get displayScore => score == 'vs' ? 'vs' : score;

  String get displayStage => stage.isNotEmpty ? stage : 'نامشخص';

  // مپ کوچک برای تبدیل نام تیم به کد کشور (در صورت عدم دریافت کد از API)
  static String _getCountryCodeByName(String name) {
    final Map<String, String> countryCodes = {
      'Argentina': 'ar', 'آرژانتین': 'ar',
      'Brazil': 'br', 'برزیل': 'br',
      'France': 'fr', 'فرانسه': 'fr',
      'Germany': 'de', 'آلمان': 'de',
      'Spain': 'es', 'اسپانیا': 'es',
      'England': 'gb-eng', 'انگلستان': 'gb-eng',
      'Portugal': 'pt', 'پرتغال': 'pt',
      'Netherlands': 'nl', 'هلند': 'nl',
      'Italy': 'it', 'ایتالیا': 'it',
      'Iran': 'ir', 'ایران': 'ir',
      'USA': 'us', 'United States': 'us', 'آمریکا': 'us',
      'Mexico': 'mx', 'مکزیک': 'mx',
      'Canada': 'ca', 'کانادا': 'ca',
      'Japan': 'jp', 'ژاپن': 'jp',
      'South Korea': 'kr', 'کره جنوبی': 'kr',
      'Morocco': 'ma', 'مراکش': 'ma',
      'Croatia': 'hr', 'کراواسی': 'hr',
      'Uruguay': 'uy', 'اوروگوئه': 'uy',
    };

    return countryCodes[name] ?? 'un'; // 'un' پرچم سازمان ملل به عنوان fallback
  }
}