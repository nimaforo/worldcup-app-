import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match_model.dart';

class ApiService {
  static const String _baseUrl = "https://api.football-data.org/v4/competitions/WC";

  // متد گرفتن مسابقات زنده
  Future<List<WorldCupMatch>> getMatches() async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl/matches"),
        headers: {'X-Auth-Token': 'e2a60447be9d45bfb7d30be0044ab9d0'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = jsonDecode(response.body);
        final List<dynamic> matchesJson = decodedData['matches'] ?? [];
        return matchesJson.map((item) => WorldCupMatch.fromJson(item)).toList();
      } else {
        throw Exception("خطا در پاسخ سرور: کد ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("ارتباط برقرار نشد! اینترنت خود را بررسی کنید.");
    }
  }

  // متد گرفتن جدول گروه‌ها
  Future<List<dynamic>> getStandings() async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl/standings"),
        headers: {'X-Auth-Token': 'e2a60447be9d45bfb7d30be0044ab9d0'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> decodedData = jsonDecode(response.body);
        return decodedData['standings'] ?? [];
      } else {
        throw Exception("خطا در دریافت جدول مسابقات");
      }
    } catch (e) {
      throw Exception("خطا در شبکه");
    }
  }

  // متد جدید برای دریافت لیست بازیکنان و کادر فنی یک تیم خاص
  Future<Map<String, dynamic>> getTeamSquad(int teamId) async {
    try {
      final response = await http.get(
        Uri.parse("https://api.football-data.org/v4/teams/$teamId"),
        headers: {'X-Auth-Token': 'e2a60447be9d45bfb7d30be0044ab9d0'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("خطا در دریافت لیست بازیکنان");
      }
    } catch (e) {
      throw Exception("عدم اتصال به شبکه برای دریافت لیست بازیکنان");
    }
  }
}