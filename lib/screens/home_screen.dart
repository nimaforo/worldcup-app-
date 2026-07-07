import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';
import 'standings_screen.dart';
import 'match_detail_screen.dart';
import 'knockout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<WorldCupMatch>> _matchesFuture;
  int _currentIndex = 0;
  
  // 🎯 انتقال متغیر فیلتر به داخل کلاس برای مدیریت درست State
  String _selectedStageFilter = 'ALL'; 

  // تم سبز رسمی جام جهانی
  static const Color worldCupGreen = Color(0xFF003F2D);

  @override
  void initState() {
    super.initState();
    _matchesFuture = _apiService.getMatches();
  }

  Future<void> _refreshData() async {
    setState(() {
      _matchesFuture = _apiService.getMatches();
    });
  }

  // ویجت کمکی برای رندر لوگوی تیم با مدیریت خطا
  Widget _buildTeamLogo(String logoUrl) {
    if (logoUrl.isNotEmpty && logoUrl.contains('http')) {
      return Image.network(
        logoUrl,
        width: 45,
        height: 45,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildDefaultFlagIcon(),
      );
    } else {
      return _buildDefaultFlagIcon();
    }
  }

  Widget _buildDefaultFlagIcon() {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
          color: worldCupGreen.withValues(alpha: 0.1), shape: BoxShape.circle),
      child: const Icon(Icons.outlined_flag_rounded, size: 30, color: worldCupGreen),
    );
  }

  Widget _buildMatchesList() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: worldCupGreen,
      child: FutureBuilder<List<WorldCupMatch>>(
        future: _matchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: worldCupGreen));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: Colors.red, size: 60),
                    const SizedBox(height: 16),
                    Text('${snapshot.error}', style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshData,
                      style: ElevatedButton.styleFrom(backgroundColor: worldCupGreen, foregroundColor: Colors.white),
                      child: const Text('تلاش مجدد'),
                    )
                  ],
                ),
              ),
            );
          }

          final allMatches = snapshot.data ?? [];
          
          // 📜 چاپ نام مراحل دریافتی از سرور در دباگ کنسول برای عیب‌یابی راحت‌تر شما
          debugPrint("Stages in API: ${allMatches.map((m) => m.stage).toSet()}");

          // 🔍 فیلتر هوشمند مسابقات (اگر ALL بود فیلتر نمی‌کند)
          final filteredMatches = _selectedStageFilter == 'ALL'
              ? allMatches
              : allMatches.where((match) => match.stage == _selectedStageFilter).toList();

          return Column(
            children: [
              // 🗂️ نوار فیلتر مراحل افقی
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(vertical: 8),
                color: Colors.white,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _buildFilterChip('همه بازی‌ها', 'ALL'),
                    _buildFilterChip('مرحله گروهی', 'GROUP_STAGE'),
                    _buildFilterChip('یک‌شانزدهم نهایی', 'LAST_32'),
                    _buildFilterChip('یک‌هشتم نهایی', 'LAST_16'),
                    _buildFilterChip('یک‌چهارم نهایی', 'QUARTER_FINALS'),
                    _buildFilterChip('نیمه نهایی', 'SEMI_FINALS'),
                    _buildFilterChip('فینال', 'FINAL'),
                  ],
                ),
              ),
              
              // ⚽ لیست بازی‌های فیلتر شده
              Expanded(
                child: filteredMatches.isEmpty
                    ? const Center(
                        child: Text(
                          'هیچ مسابقه‌ای در این مرحله ثبت نشده است.',
                          style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredMatches.length,
                        itemBuilder: (context, index) {
                          final match = filteredMatches[index];
                          
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MatchDetailScreen(match: match),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              elevation: 3,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // تیم میزبان
                                    Expanded(
                                      child: Column(
                                        children: [
                                          _buildTeamLogo(match.homeLogo),
                                          const SizedBox(height: 8),
                                          Text(match.homeTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                    // نتیجه و وضعیت وسط کارت
                                    Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                          decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                                          child: Text(match.score, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: match.status == 'FINISHED' ? Colors.grey[300] : Colors.green[100],
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            match.status == 'FINISHED' ? 'پایان یافته' : 'برگزار نشده',
                                            style: TextStyle(color: match.status == 'FINISHED' ? Colors.black54 : Colors.green[800], fontSize: 11, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(match.date, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                      ],
                                    ),
                                    // تیم میهمان
                                    Expanded(
                                      child: Column(
                                        children: [
                                          _buildTeamLogo(match.awayLogo),
                                          const SizedBox(height: 8),
                                          Text(match.awayTeam, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String stageKey) {
    final bool isSelected = _selectedStageFilter == stageKey;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: worldCupGreen,
        backgroundColor: Colors.grey[200],
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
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
      const StandingsScreen(), 
      const KnockoutScreen(),
    ];

    return Scaffold(
      appBar: _currentIndex == 0 
          ? AppBar(
              title: const Text('جام جهانی ۲۰۲۶', style: TextStyle(fontWeight: FontWeight.bold)),
              centerTitle: true,
              backgroundColor: worldCupGreen, 
              foregroundColor: Colors.white,
            )
          : null,
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: worldCupGreen,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_soccer), 
            label: 'مسابقات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.table_chart), 
            label: 'جدول گروه‌ها',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events), 
            label: 'مرحله حذفی',
          ),
        ],
      ),
    );
  }
}