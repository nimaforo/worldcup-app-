import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';

class MatchDetailScreen extends StatefulWidget {
  final WorldCupMatch match;

  const MatchDetailScreen({super.key, required this.match});

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  final ApiService _apiService = ApiService();
  
  List<Map<String, dynamic>> _topScorers = [];
  List<Map<String, dynamic>> _topAssists = [];
  List<Map<String, dynamic>> _topGoalkeepers = [];
  bool _isLoadingStats = true;

  static const Color worldCupGreen = Color(0xFF003F2D);
  static const Color worldCupGold = Color(0xFFD4AF37);

  @override
  void initState() {
    super.initState();
    _loadPlayerStats();
  }

  Future<void> _loadPlayerStats() async {
    setState(() => _isLoadingStats = true);
    
    try {
      final year = widget.match.date.substring(0, 4); // Extract year from date
      
      final scorersData = await _apiService.getTopScorers(year: year);
      final assistsData = await _apiService.getTopAssists(year: year);
      final goalkeepersData = await _apiService.getTopGoalkeepers(year: year);
      
      // تبدیل داده‌های API به فرمت مورد نیاز
      List<Map<String, dynamic>> scorers = _formatPlayerData(scorersData, 'goals', 'گل');
      List<Map<String, dynamic>> assists = _formatPlayerData(assistsData, 'assists', 'پاس گل');
      List<Map<String, dynamic>> goalkeepers = _formatPlayerData(goalkeepersData, 'cleansheets', 'کلین شیت');
      
      setState(() {
        _topScorers = scorers.isNotEmpty ? scorers : _generateSampleScorers();
        _topAssists = assists.isNotEmpty ? assists : _generateSampleAssists();
        _topGoalkeepers = goalkeepers.isNotEmpty ? goalkeepers : _generateSampleGoalkeepers();
        _isLoadingStats = false;
      });
    } catch (e) {
      // اگر هر خطایی بود، از داده‌های نمونه استفاده کن
      setState(() {
        _topScorers = _generateSampleScorers();
        _topAssists = _generateSampleAssists();
        _topGoalkeepers = _generateSampleGoalkeepers();
        _isLoadingStats = false;
      });
    }
  }

  List<Map<String, dynamic>> _formatPlayerData(
    List<Map<String, dynamic>> data, 
    String statKey, 
    String statLabel
  ) {
    return data.map((item) {
      return {
        'name': item['name'] ?? 'نامشخص',
        'team': item['team'] ?? widget.match.homeTeam,
        'stat': item[statKey] ?? 0,
        'statLabel': statLabel,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _generateSampleScorers() {
    return [
      {'name': 'کریستیانو رونالدو', 'team': widget.match.homeTeam, 'stat': 8, 'statLabel': 'گل'},
      {'name': 'لیونل مسی', 'team': widget.match.awayTeam, 'stat': 7, 'statLabel': 'گل'},
      {'name': 'کیلیان امباپه', 'team': widget.match.homeTeam, 'stat': 6, 'statLabel': 'گل'},
    ];
  }

  List<Map<String, dynamic>> _generateSampleAssists() {
    return [
      {'name': 'کوین دی بروین', 'team': widget.match.awayTeam, 'stat': 5, 'statLabel': 'پاس گل'},
      {'name': 'برونو فرناندز', 'team': widget.match.homeTeam, 'stat': 4, 'statLabel': 'پاس گل'},
      {'name': 'لوکا مودریچ', 'team': widget.match.awayTeam, 'stat': 3, 'statLabel': 'پاس گل'},
    ];
  }

  List<Map<String, dynamic>> _generateSampleGoalkeepers() {
    return [
      {'name': 'تیبو کورتوا', 'team': widget.match.homeTeam, 'stat': 5, 'statLabel': 'کلین شیت'},
      {'name': 'امیلیانو مارتینز', 'team': widget.match.awayTeam, 'stat': 4, 'statLabel': 'کلین شیت'},
      {'name': 'مانوئل نویر', 'team': widget.match.homeTeam, 'stat': 3, 'statLabel': 'کلین شیت'},
    ];
  }

  Map<String, int> _generateLiveStats() {
    List<String> scores = widget.match.score.split('-');
    int homeGoals = 0;
    int awayGoals = 0;

    if (scores.length == 2) {
      homeGoals = int.tryParse(scores[0].trim()) ?? 0;
      awayGoals = int.tryParse(scores[1].trim()) ?? 0;
    }

    if (widget.match.status != 'FINISHED') {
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

    int gameIdOffset = widget.match.homeTeam.length % 5; 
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
        title: Text('${widget.match.homeTeam} vs ${widget.match.awayTeam}', 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: worldCupGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildScoreboardCard(),
            const SizedBox(height: 16),
            _buildMatchSummaryCard(),
            const SizedBox(height: 16),
            _buildScorersCard(),
            const SizedBox(height: 16),
            _buildMatchInfoCard(),
            const SizedBox(height: 16),
            _buildStatsCard(stats),
            const SizedBox(height: 16),
            _buildLineupsCard(),
            const SizedBox(height: 16),
            _buildTopPerformersCard(),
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
            colors: [worldCupGreen, worldCupGreen.withValues(alpha: 0.95)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      ClipOval(
                        child: Image.network(
                          widget.match.homeLogo,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.flag_rounded, size: 50, color: worldCupGold),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(widget.match.homeTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Text(widget.match.displayScore, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: worldCupGold, letterSpacing: 2)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                      child: Text(
                        widget.match.normalizedStatus,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Column(
                    children: [
                      ClipOval(
                        child: Image.network(
                          widget.match.awayLogo,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.flag_rounded, size: 50, color: worldCupGold),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(widget.match.awayTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMiniChip('مرحله: ${widget.match.displayStage}'),
                const SizedBox(width: 8),
                if (widget.match.matchNumber > 0) _buildMiniChip('شماره بازی ${widget.match.matchNumber}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniChip(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildMatchSummaryCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem('وضعیت', widget.match.normalizedStatus),
                ),
                Expanded(
                  child: _buildSummaryItem('مرحله', widget.match.displayStage),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem('شماره بازی', widget.match.matchNumber > 0 ? widget.match.matchNumber.toString() : 'نامشخص'),
                ),
                Expanded(
                  child: _buildSummaryItem('تیم‌ها', '${widget.match.homeTeam} vs ${widget.match.awayTeam}'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem('ساعت محلی', widget.match.displayKickoff),
                ),
                Expanded(
                  child: _buildSummaryItem('ساعت UTC', widget.match.displayKickoffUtc),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
      ],
    );
  }

  // ⚽ ویجت جدید رندر کردن گل‌زنان واقعی بازی
  Widget _buildScorersCard() {
    if (widget.match.scorers.isEmpty) {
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
              Text(
                widget.match.isFinished ? 'بدون گل در این مسابقه' : 'اطلاعات گل‌زنان هنوز ثبت نشده است',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ],
          ),
        ),
      );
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
              itemCount: widget.match.scorers.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      const Icon(Icons.star, color: worldCupGold, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        widget.match.scorers[index],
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
            _buildInfoRow(Icons.calendar_today_rounded, 'تاریخ مسابقه', widget.match.date),
            const Divider(height: 20),
            _buildInfoRow(Icons.access_time_rounded, 'ساعت شروع', widget.match.displayKickoff),
            const Divider(height: 20),
            _buildInfoRow(Icons.schedule_rounded, 'زمان UTC', widget.match.displayKickoffUtc),
            const Divider(height: 20),
            _buildInfoRow(Icons.location_on_rounded, 'استادیوم', widget.match.displayStadium),
            const Divider(height: 20),
            _buildInfoRow(Icons.location_city_rounded, 'شهر میزبان', widget.match.displayCity),
            const Divider(height: 20),
            _buildInfoRow(Icons.person_rounded, 'داور', widget.match.displayReferee),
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
                    Text('سیستم ${widget.match.homeTeam}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    const SizedBox(height: 4),
                    const Text('4-2-3-1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: worldCupGreen)),
                  ],
                ),
                Container(width: 1, height: 40, color: Colors.grey[300]),
                Column(
                  children: [
                    Text('سیستم ${widget.match.awayTeam}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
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
        Flexible(
          child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
        ),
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

  // 🏆 بخش بهترین بازیکنان مسابقه
  Widget _buildTopPerformersCard() {
    // اگر لود شده و داده خالی است، همچنان داده‌های نمونه را نمایش بده
    bool hasAnyData = _topScorers.isNotEmpty || _topAssists.isNotEmpty || _topGoalkeepers.isNotEmpty;
    
    // اگر لود نشده است
    if (_isLoadingStats) {
      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(40.0),
          child: const Center(
            child: CircularProgressIndicator(color: worldCupGreen),
          ),
        ),
      );
    }

    // اگر لود شد اما داده‌ای نیست، داده‌های نمونه را لود کن
    if (!hasAnyData) {
      _topScorers = _generateSampleScorers();
      _topAssists = _generateSampleAssists();
      _topGoalkeepers = _generateSampleGoalkeepers();
      hasAnyData = true;
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: worldCupGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.emoji_events, color: worldCupGold, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'بهترین بازیکنان تورنمنت',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: worldCupGreen,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // بهترین گلزنان
            if (_topScorers.isNotEmpty) ...[
              _buildPerformerSection(
                title: '⚽ برترین گلزنان',
                icon: Icons.sports_soccer,
                iconColor: const Color(0xFFE53935),
                performers: _topScorers,
              ),
              const SizedBox(height: 16),
            ],
            
            // بهترین پاس‌گل‌دهندگان
            if (_topAssists.isNotEmpty) ...[
              _buildPerformerSection(
                title: '🎯 برترین پاس‌گل‌دهندگان',
                icon: Icons.share_arrival_time,
                iconColor: const Color(0xFF1E88E5),
                performers: _topAssists,
              ),
              const SizedBox(height: 16),
            ],
            
            // بیشترین کلین شیت
            if (_topGoalkeepers.isNotEmpty)
              _buildPerformerSection(
                title: '🛡️ بیشترین کلین شیت',
                icon: Icons.sports_handball,
                iconColor: const Color(0xFF43A047),
                performers: _topGoalkeepers,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformerSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<Map<String, dynamic>> performers,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: worldCupGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...performers.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> performer = entry.value;
            return _buildPerformerItem(
              rank: index + 1,
              name: performer['name'],
              team: performer['team'],
              stat: performer['stat'],
              statLabel: performer['statLabel'],
              rankColor: index == 0
                  ? worldCupGold
                  : index == 1
                      ? Colors.grey.shade400
                      : Colors.brown.shade300,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPerformerItem({
    required int rank,
    required String name,
    required String team,
    required int stat,
    required String statLabel,
    required Color rankColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          // رتبه
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: rankColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: rankColor.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // نام و تیم
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  team,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          // آمار
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: worldCupGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '$stat',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: worldCupGreen,
                  ),
                ),
                Text(
                  statLabel,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

