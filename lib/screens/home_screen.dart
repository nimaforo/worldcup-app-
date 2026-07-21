import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';
import 'standings_screen.dart';
import 'match_detail_screen.dart';
import 'knockout_screen.dart';
import 'welcome_screen.dart';

class HomeScreen extends StatefulWidget {
  final String selectedYear;

  const HomeScreen({super.key, this.selectedYear = '2026'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<WorldCupMatch>> _matchesFuture;
  int _currentIndex = 0;

  String _selectedStageFilter = 'ALL';

  final Map<String, Map<String, Color>> _wcThemes = {
    '2026': {'primary': const Color(0xFF003F2D), 'accent': const Color(0xFFBC9B51)},
    '2022': {'primary': const Color(0xFF58111A), 'accent': const Color(0xFFEEC772)},
    '2018': {'primary': const Color(0xFF881337), 'accent': const Color(0xFFF59E0B)},
    '2014': {'primary': const Color(0xFF047857), 'accent': const Color(0xFFFACC15)},
    '2010': {'primary': const Color(0xFFD97706), 'accent': const Color(0xFF10B981)},
    '2006': {'primary': const Color(0xFF1F2937), 'accent': const Color(0xFFEF4444)},
    '2002': {'primary': const Color(0xFF1D4ED8), 'accent': const Color(0xFFDC2626)},
    '1998': {'primary': const Color(0xFF1E3A8A), 'accent': const Color(0xFFEF4444)},
  };

  Color get primaryColor => _wcThemes[widget.selectedYear]?['primary'] ?? const Color(0xFF003F2D);
  Color get accentColor => _wcThemes[widget.selectedYear]?['accent'] ?? const Color(0xFFBC9B51);
  static const Color bgLight = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _fetchMatches();
  }

  void _fetchMatches() {
    setState(() {
      _matchesFuture = _apiService.getMatches(year: widget.selectedYear);
    });
  }

  Widget _buildTeamLogo(String logoUrl) {
    if (logoUrl.isNotEmpty && logoUrl.contains('http')) {
      return Image.network(
        logoUrl,
        width: 42,
        height: 42,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildDefaultFlagIcon(),
      );
    }
    return _buildDefaultFlagIcon();
  }

  Widget _buildDefaultFlagIcon() {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.sports_soccer_rounded, size: 24, color: primaryColor),
    );
  }

  /// 🔍 منطق هوشمند برای فیلتر کردن مسابقات بر اساس مرحله
  bool _matchBelongsToStage(WorldCupMatch match, String stageFilter) {
    if (stageFilter == 'ALL') return true;

    final String stage = match.stage.toLowerCase();

    switch (stageFilter) {
      case 'GROUP_STAGE':
        return stage.contains('group') || stage.contains('گروه') || stage == 'group_stage';
      case 'LAST_32':
        return stage == 'r32' || stage.contains('32') || stage.contains('1/16') || stage.contains('round of 32') || stage.contains('round_of_32');
      case 'LAST_16':
        return stage == 'r16' || stage.contains('16') || stage.contains('1/8') || stage.contains('round of 16') || stage.contains('round_of_16');
      case 'QUARTER_FINALS':
        return stage == 'qf' || stage.contains('quarter') || stage.contains('1/4') || stage.contains('quarter_final') || stage.contains('quarterfinal');
      case 'SEMI_FINALS':
        return stage == 'sf' || stage.contains('semi') || stage.contains('1/2') || stage.contains('semi_final') || stage.contains('semifinal');
      case 'THIRD_PLACE':
        return stage == 'thirdplace' || stage == 'third_place' || stage.contains('third');
      case 'FINAL':
        return stage == 'final' || (stage.contains('final') && !stage.contains('semi') && !stage.contains('quarter')) || stage.contains('فینال');
      default:
        return true;
    }
  }

  Widget _buildMatchesList() {
    return RefreshIndicator(
      onRefresh: () async => _fetchMatches(),
      color: primaryColor,
      child: FutureBuilder<List<WorldCupMatch>>(
        future: _matchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryColor, strokeWidth: 3),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.wifi_off_rounded, color: Colors.redAccent, size: 48),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'خطا در دریافت اطلاعات مسابقات',
                      style: TextStyle(color: Colors.grey.shade800, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${snapshot.error}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _fetchMatches,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('تلاش مجدد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      ),
                    )
                  ],
                ),
              ),
            );
          }

          final allMatches = snapshot.data ?? [];
          
          // اعمال فیلتر هوشمند
          final filteredMatches = allMatches.where((match) => _matchBelongsToStage(match, _selectedStageFilter)).toList();

          return Container(
            color: bgLight,
            child: Column(
              children: [
                Container(
                  height: 52,
                  color: Colors.white,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    children: [
                      _buildFilterChip('همه بازی‌ها', 'ALL'),
                      _buildFilterChip('مرحله گروهی', 'GROUP_STAGE'),
                      _buildFilterChip('یک‌شانزدهم', 'LAST_32'),
                      _buildFilterChip('یک‌هشتم', 'LAST_16'),
                      _buildFilterChip('یک‌چهارم', 'QUARTER_FINALS'),
                      _buildFilterChip('نیمه‌نهایی', 'SEMI_FINALS'),
                      _buildFilterChip('رده‌بندی', 'THIRD_PLACE'),
                      _buildFilterChip('فینال', 'FINAL'),
                    ],
                  ),
                ),
                
                Expanded(
                  child: filteredMatches.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.event_busy_rounded, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                'هیچ مسابقه‌ای در این مرحله ثبت نشده است.',
                                style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: filteredMatches.length,
                          itemBuilder: (context, index) {
                            final match = filteredMatches[index];
                            return _buildMatchCard(match);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMatchCard(WorldCupMatch match) {
    final bool isFinished = match.status == 'FINISHED' || match.status == 'COMPLETED';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MatchDetailScreen(match: match),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${match.stage} • ${match.date}',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isFinished ? Colors.grey.shade100 : primaryColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isFinished ? Colors.grey.shade300 : primaryColor.withValues(alpha: 0.3),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        isFinished ? 'پایان یافته' : 'برگزار نشده',
                        style: TextStyle(
                          color: isFinished ? Colors.grey.shade700 : primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _buildTeamLogo(match.homeLogo),
                          const SizedBox(height: 8),
                          Text(
                            match.homeTeam,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        match.score,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: primaryColor,
                          letterSpacing: 2,
                        ),
                      ),
                    ),

                    Expanded(
                      child: Column(
                        children: [
                          _buildTeamLogo(match.awayLogo),
                          const SizedBox(height: 8),
                          Text(
                            match.awayTeam,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String stageKey) {
    final bool isSelected = _selectedStageFilter == stageKey;

    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: primaryColor,
        backgroundColor: Colors.grey.shade100,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.grey.shade800,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        onSelected: (bool selected) {
          if (selected) {
            setState(() {
              _selectedStageFilter = stageKey;
            });
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildMatchesList(),
      StandingsScreen(selectedYear: widget.selectedYear), 
      KnockoutScreen(
        selectedYear: widget.selectedYear,
        primaryColor: primaryColor,
        accentColor: accentColor,
      ),
    ];

    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                  );
                },
              ),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events_rounded, color: accentColor, size: 22),
                  const SizedBox(width: 8),
                  Text('جام جهانی ${widget.selectedYear}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              centerTitle: true,
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
            )
          : null,
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey.shade500,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.sports_soccer_outlined),
              activeIcon: Icon(Icons.sports_soccer),
              label: 'مسابقات',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.table_chart_outlined),
              activeIcon: Icon(Icons.table_chart),
              label: 'جدول گروه‌ها',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_tree_outlined),
              activeIcon: Icon(Icons.account_tree),
              label: 'مرحله حذفی',
            ),
          ],
        ),
      ),
    );
  }
}