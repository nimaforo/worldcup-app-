import 'package:flutter/material.dart';
import '../models/match_model.dart';

class MatchDetailScreen extends StatelessWidget {
  final WorldCupMatch match;

  const MatchDetailScreen({super.key, required this.match});

  static const Color worldCupGreen = Color(0xFF003F2D);
  static const Color worldCupGold = Color(0xFFD4AF37);

  Map<String, int> _generateLiveStats() {
    List<String> scores = match.score.split('-');
    int homeGoals = 0;
    int awayGoals = 0;

    if (scores.length == 2) {
      homeGoals = int.tryParse(scores[0].trim()) ?? 0;
      awayGoals = int.tryParse(scores[1].trim()) ?? 0;
    }

    if (match.status != 'FINISHED') {
      return {
        'homePossession': 50, 'awayPossession': 50,
        'homeShots': 0, 'awayShots': 0,
        'homeShotsOnTarget': 0, 'awayShotsOnTarget': 0,
        'homeFouls': 0, 'awayFouls': 0,
      };
    }

    int homePossession = 50 + (homeGoals - awayGoals) * 3;
    homePossession = homePossession.clamp(30, 70);
    int awayPossession = 100 - homePossession;

    int homeShots = 8 + (homeGoals * 3);
    int awayShots = 8 + (awayGoals * 3);

    int homeShotsOnTarget = homeGoals + 2;
    int awayShotsOnTarget = awayGoals + 2;

    int gameIdOffset = match.homeTeam.length % 5; 
    int homeFouls = 10 + gameIdOffset;
    int awayFouls = 12 - gameIdOffset;

    return {
      'homePossession': homePossession, 'awayPossession': awayPossession,
      'homeShots': homeShots, 'awayShots': awayShots,
      'homeShotsOnTarget': homeShotsOnTarget, 'awayShotsOnTarget': awayShotsOnTarget,
      'homeFouls': homeFouls, 'awayFouls': awayFouls,
    };
  }

  @override
  Widget build(BuildContext context) {
    final stats = _generateLiveStats();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('${match.homeTeam} vs ${match.awayTeam}', 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: worldCupGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildScoreboardCard(),
            const SizedBox(height: 16),
            
            // ⚽ بخش جدید: نمایش لیست گل‌زنان مسابقه از API
            _buildScorersCard(),
            const SizedBox(height: 16),

            _buildMatchInfoCard(),
            const SizedBox(height: 16),
            _buildStatsCard(stats),
            const SizedBox(height: 16),
            _buildLineupsCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreboardCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [worldCupGreen, worldCupGreen.withValues(alpha: 0.85)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(24.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: Column(
                children: [
                  const Icon(Icons.outlined_flag_rounded, size: 55, color: worldCupGold),
                  const SizedBox(height: 10),
                  Text(match.homeTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                ],
              ),
            ),
            Column(
              children: [
                Text(match.score, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: worldCupGold, letterSpacing: 2)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                  child: Text(
                    match.status == 'FINISHED' ? 'پایان یافته' : 'برگزار نشده',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Column(
                children: [
                  const Icon(Icons.outlined_flag_rounded, size: 55, color: worldCupGold),
                  const SizedBox(height: 10),
                  Text(match.awayTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ⚽ ویجت جدید رندر کردن گل‌زنان واقعی بازی
  Widget _buildScorersCard() {
    if (match.scorers.isEmpty) {
      return const SizedBox.shrink(); // اگر بازی گلی نداشته یا هنوز برگزار نشده، چیزی نشان نده
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.sports_soccer_rounded, color: worldCupGreen, size: 20),
                SizedBox(width: 8),
                Text('گل‌زنان مسابقه', style: TextStyle(fontWeight: FontWeight.bold, color: worldCupGreen, fontSize: 14)),
              ],
            ),
            const Divider(height: 20),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: match.scorers.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      const Icon(Icons.star, color: worldCupGold, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        match.scorers[index],
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildInfoRow(Icons.calendar_today_rounded, 'تاریخ و زمان مسابقه', match.date),
            const Divider(height: 20),
            _buildInfoRow(Icons.emoji_events_rounded, 'تورنمنت فیفا', 'مقدماتی جام جهانی ۲۰۲۶'),
            const Divider(height: 20),
            _buildInfoRow(Icons.location_on_rounded, 'استادیوم میزبان', _getStadiumName(match.homeTeam)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(Map<String, int> stats) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('آمار و عملکرد زنده رقابت', style: TextStyle(fontWeight: FontWeight.bold, color: worldCupGreen, fontSize: 15)),
            const SizedBox(height: 20),
            _buildStatBar('مالکیت توپ (٪)', stats['homePossession']!, stats['awayPossession']!),
            _buildStatBar('کل شوت‌ها', stats['homeShots']!, stats['awayShots']!),
            _buildStatBar('شوت در چهارچوب', stats['homeShotsOnTarget']!, stats['awayShotsOnTarget']!),
            _buildStatBar('خطاهای تیمی', stats['homeFouls']!, stats['awayFouls']!),
          ],
        ),
      ),
    );
  }

  Widget _buildLineupsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('پیش‌نمایش ارنج تاکتیکی', style: TextStyle(fontWeight: FontWeight.bold, color: worldCupGreen, fontSize: 15)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text('سیستم ${match.homeTeam}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    const SizedBox(height: 4),
                    const Text('4-2-3-1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: worldCupGreen)),
                  ],
                ),
                Container(width: 1, height: 40, color: Colors.grey[300]),
                Column(
                  children: [
                    Text('سیستم ${match.awayTeam}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    const SizedBox(height: 4),
                    const Text('4-3-3', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: worldCupGreen)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Icon(icon, color: worldCupGreen, size: 22),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(color: Colors.black54, fontSize: 13)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
      ],
    );
  }

  Widget _buildStatBar(String label, int homeValue, int awayValue) {
    double total = (homeValue + awayValue).toDouble();
    double ratio = total > 0 ? homeValue / total : 0.5;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$homeValue', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: worldCupGreen)),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54)),
              Text('$awayValue', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: worldCupGold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: worldCupGold,
              color: worldCupGreen,
            ),
          ),
        ],
      ),
    );
  }

  String _getStadiumName(String homeTeam) {
    final name = homeTeam.toLowerCase();
    if (name.contains('usa') || name.contains('united states')) return 'استادیوم مت‌لایف (نیویورک)';
    if (name.contains('mexico')) return 'استادیوم آزتکا (مکزیکوسیتی)';
    if (name.contains('canada')) return 'استادیوم بیامو فیلد (تورنتو)';
    return 'استادیوم لوس‌آنجلس فیفا';
  }
}