import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match_model.dart';

class ApiService {
  static const String baseUrl = 'https://api.zafronix.com/fifa/worldcup/v1';
  
  // 🔑 کلید جدید شما قرار داده شد
  static const String apiKey = 'zwc_free_231aa7a377244405d2490d9a'; 

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-Key': apiKey,
      };

  /// دریافت مسابقات بر اساس سال و تبدیل خروجی به `List<WorldCupMatch>`
  Future<List<WorldCupMatch>> getMatches({String year = '2026'}) async {
    final Uri url = Uri.parse('$baseUrl/matches?year=$year');

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        final List<dynamic> matchesJson = body['data'] as List<dynamic>? ?? [];
        
        return matchesJson
            .map((json) => WorldCupMatch.fromJson(json))
            .toList();
      } else {
        throw Exception('خطا در دریافت مسابقات (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// دریافت لیست بازیکنان یک تیم (Roster / Squad)
  Future<List<dynamic>> getTeamSquad(String teamName, {String year = '2026'}) async {
    final String encodedTeamName = Uri.encodeComponent(teamName);
    final Uri url = Uri.parse('$baseUrl/teams/$encodedTeamName/roster?year=$year');

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 200) {
        final List<dynamic> squadJson = json.decode(response.body);
        return squadJson;
      } else {
        throw Exception('خطا در دریافت لیست بازیکنان (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// دریافت جدول گروه‌ها (Standings)
  Future<Map<String, dynamic>> getStandings({String year = '2026'}) async {
    final Uri url = Uri.parse('$baseUrl/standings?year=$year');

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('خطا در دریافت جدول (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// دریافت مراحل حذفی (Bracket)
  Future<Map<String, dynamic>> getBracket({String year = '2026'}) async {
    final Uri url = Uri.parse('$baseUrl/bracket?year=$year');

    try {
      final response = await http.get(url, headers: _headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('خطا در دریافت مراحل حذفی (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// دریافت تمام مسابقات و استخراج آمار برترین گلزنان
  Future<List<Map<String, dynamic>>> getTopScorers({String year = '2026'}) async {
    try {
      final Uri url = Uri.parse('$baseUrl/matches?year=$year');
      
      final response = await http.get(url, headers: _headers);
      
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final List<dynamic> matchesJson = body is Map 
            ? (body['data'] as List<dynamic>? ?? [])
            : (body as List<dynamic>? ?? []);
        
        // نقشه برای جمع‌آوری گل‌های هر بازیکن
        Map<String, Map<String, dynamic>> scorersMap = {};
        
        // استخراج گل‌زنان از تمام مسابقات
        for (var match in matchesJson) {
          if (match is Map && match['goals'] is List) {
            for (var goal in match['goals'] as List) {
              if (goal is Map) {
                String scorerName = goal['scorer'] is Map 
                    ? (goal['scorer']['name'] ?? 'نامشخص')
                    : (goal['scorer']?.toString() ?? 'نامشخص');
                
                String teamName = goal['team'] ?? 'نامشخص';
                
                if (!scorersMap.containsKey(scorerName)) {
                  scorersMap[scorerName] = {
                    'name': scorerName,
                    'team': teamName,
                    'goals': 0,
                  };
                }
                scorersMap[scorerName]!['goals']++;
              }
            }
          }
        }
        
        // مرتب کردن و برگرداندن ۳ نفر برتر
        final sortedScorers = scorersMap.values.toList()
            ..sort((a, b) => (b['goals'] as int).compareTo(a['goals'] as int));
        
        return sortedScorers.take(3).toList().cast<Map<String, dynamic>>();
      }
    } catch (e) {
      // خاموشی خطا
    }
    
    return [];
  }

  /// دریافت آمار برترین پاس‌گل‌دهندگان
  Future<List<Map<String, dynamic>>> getTopAssists({String year = '2026'}) async {
    try {
      final Uri url = Uri.parse('$baseUrl/matches?year=$year');
      
      final response = await http.get(url, headers: _headers);
      
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final List<dynamic> matchesJson = body is Map 
            ? (body['data'] as List<dynamic>? ?? [])
            : (body as List<dynamic>? ?? []);
        
        // استخراج پاس‌گل‌دهندگان از تمام مسابقات
        Map<String, Map<String, dynamic>> assistsMap = {};
        
        for (var match in matchesJson) {
          if (match is Map && match['goals'] is List) {
            for (var goal in match['goals'] as List) {
              if (goal is Map && goal['assist'] != null) {
                String assistName = goal['assist'] is Map 
                    ? (goal['assist']['name'] ?? 'نامشخص')
                    : (goal['assist']?.toString() ?? 'نامشخص');
                
                String teamName = goal['team'] ?? 'نامشخص';
                
                if (!assistsMap.containsKey(assistName)) {
                  assistsMap[assistName] = {
                    'name': assistName,
                    'team': teamName,
                    'assists': 0,
                  };
                }
                assistsMap[assistName]!['assists']++;
              }
            }
          }
        }
        
        final sortedAssists = assistsMap.values.toList()
            ..sort((a, b) => (b['assists'] as int).compareTo(a['assists'] as int));
        
        return sortedAssists.take(3).toList().cast<Map<String, dynamic>>();
      }
    } catch (e) {
      // خاموشی خطا
    }
    
    return [];
  }

  /// دریافت آمار بیشترین کلین شیت
  Future<List<Map<String, dynamic>>> getTopGoalkeepers({String year = '2026'}) async {
    try {
      final Uri url = Uri.parse('$baseUrl/matches?year=$year');
      
      final response = await http.get(url, headers: _headers);
      
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final List<dynamic> matchesJson = body is Map 
            ? (body['data'] as List<dynamic>? ?? [])
            : (body as List<dynamic>? ?? []);
        
        // شمارش کلین شیت‌ها (بازی‌هایی که دروازه بان تیم گل نخورد)
        Map<String, Map<String, dynamic>> goalkeepersMap = {};
        
        for (var match in matchesJson) {
          if (match is Map) {
            int homeScore = match['homeScore'] ?? 0;
            int awayScore = match['awayScore'] ?? 0;
            
            // کلین شیت برای تیم میزبان
            if (homeScore > 0 && awayScore == 0) {
              String teamName = match['homeTeam'] ?? 'نامشخص';
              if (!goalkeepersMap.containsKey(teamName)) {
                goalkeepersMap[teamName] = {
                  'name': teamName,
                  'team': teamName,
                  'cleansheets': 0,
                };
              }
              goalkeepersMap[teamName]!['cleansheets']++;
            }
            
            // کلین شیت برای تیم دهنده
            if (awayScore > 0 && homeScore == 0) {
              String teamName = match['awayTeam'] ?? 'نامشخص';
              if (!goalkeepersMap.containsKey(teamName)) {
                goalkeepersMap[teamName] = {
                  'name': teamName,
                  'team': teamName,
                  'cleansheets': 0,
                };
              }
              goalkeepersMap[teamName]!['cleansheets']++;
            }
          }
        }
        
        final sortedGoalkeepers = goalkeepersMap.values.toList()
            ..sort((a, b) => (b['cleansheets'] as int).compareTo(a['cleansheets'] as int));
        
        return sortedGoalkeepers.take(3).toList().cast<Map<String, dynamic>>();
      }
    } catch (e) {
      // خاموشی خطا
    }
    
    return [];
  }
}