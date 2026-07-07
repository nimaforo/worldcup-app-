import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';

class KnockoutScreen extends StatefulWidget {
  const KnockoutScreen({super.key});

  @override
  State<KnockoutScreen> createState() => _KnockoutScreenState();
}

class _KnockoutScreenState extends State<KnockoutScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<WorldCupMatch>> _matchesFuture;

  static const Color worldCupGreen = Color(0xFF003F2D);
  static const Color worldCupGold = Color(0xFFBC9B51);

  @override
  void initState() {
    super.initState();
    _matchesFuture = _apiService.getMatches();
  }

  @override
  Widget build(BuildContext context) {
    // 🗂️ تعداد تب‌ها را به ۵ تغییر دادیم (اضافه شدن یک‌شانزدهم)
    return DefaultTabController(
      length: 5, 
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مراحل حذفی', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: worldCupGreen,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: worldCupGold,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'یک‌شانزدهم نهایی'), // 👈 تب جدید
              Tab(text: 'یک‌هشتم نهایی'),
              Tab(text: 'یک‌چهارم نهایی'),
              Tab(text: 'نیمه نهایی'),
              Tab(text: 'فینال'),
            ],
          ),
        ),
        body: FutureBuilder<List<WorldCupMatch>>(
          future: _matchesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: worldCupGreen));
            }

            if (snapshot.hasError) {
              return Center(child: Text('خطا در دریافت اطلاعات: ${snapshot.error}'));
            }

            final allMatches = snapshot.data ?? [];

            // 🔍 فیلتر کردن مسابقات حذفی بر اساس کلیدهای دقیق API شما
            final round32 = allMatches.where((m) => m.stage == 'LAST_32').toList(); 
            final last16 = allMatches.where((m) => m.stage == 'LAST_16').toList();
            final quarters = allMatches.where((m) => m.stage == 'QUARTER_FINALS').toList();
            final semifinals = allMatches.where((m) => m.stage == 'SEMI_FINALS').toList();
            final finalMatch = allMatches.where((m) => m.stage == 'FINAL').toList();

            return TabBarView(
              children: [
                _buildMatchList(context, round32, 'بازی‌های مرحله یک‌شانزدهم نهایی هنوز مشخص نشده‌اند.'),
                _buildMatchList(context, last16, 'بازی‌های مرحله یک‌هشتم نهایی هنوز مشخص نشده‌اند.'),
                _buildMatchList(context, quarters, 'بازی‌های مرحله یک‌چهارم نهایی هنوز مشخص نشده‌اند.'),
                _buildMatchList(context, semifinals, 'بازی‌های مرحله نیمه‌نهایی هنوز مشخص نشده‌اند.'),
                _buildMatchList(context, finalMatch, 'بازی فینال هنوز مشخص نشده است.'),
              ],
            );
          },
        ),
      ),
    );
  }

  // ویجت کمکی برای رندر لیست بازی‌های هر تب حذفی
  Widget _buildMatchList(BuildContext context, List<WorldCupMatch> matches, String emptyMessage) {
    if (matches.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: const TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      );
    }

    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(match.homeTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                  child: Text(match.score, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Expanded(
                  child: Text(match.awayTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}