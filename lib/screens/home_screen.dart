import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';
import 'standings_screen.dart';
import 'match_detail_screen.dart'; // اضافه شدن ایمپورت صفحه جزئیات

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<WorldCupMatch>> _matchesFuture;
  int _currentIndex = 0;

  // تم سبز رسمی جام جهانی ۲۰۲۶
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

          final matches = snapshot.data ?? [];
          if (matches.isEmpty) {
            return const Center(child: Text('هیچ مسابقه‌ای یافت نشد.'));
          }

          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              
              // استفاده از InkWell برای فعال کردن قابلیت کلیک روی کل کارت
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
                        // نتیجه و وضعیت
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
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildMatchesList(),
      const StandingsScreen(), 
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
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.sports_soccer), label: 'مسابقات'),
          BottomNavigationBarItem(icon: Icon(Icons.table_chart), label: 'جدول گروه‌ها'),
        ],
      ),
    );
  }
}