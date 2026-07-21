import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';

// ==========================================
// 1. KNOCKOUT SCREEN
// ==========================================
class KnockoutScreen extends StatefulWidget {
  final String selectedYear;
  final Color primaryColor;
  final Color accentColor;

  const KnockoutScreen({
    super.key,
    this.selectedYear = '2026',
    this.primaryColor = const Color(0xFF003F2D),
    this.accentColor = const Color(0xFFBC9B51),
  });

  @override
  State<KnockoutScreen> createState() => _KnockoutScreenState();
}

class _KnockoutScreenState extends State<KnockoutScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<WorldCupMatch>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _fetchMatches();
  }

  @override
  void didUpdateWidget(covariant KnockoutScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedYear != widget.selectedYear) {
      setState(() {
        _fetchMatches();
      });
    }
  }

  void _fetchMatches() {
    _matchesFuture = _apiService.getMatches(year: widget.selectedYear);
  }

  List<WorldCupMatch> _filterByStage(List<WorldCupMatch> matches, String targetKey) {
    return matches.where((m) {
      final String stage = m.stage.toLowerCase();
      switch (targetKey) {
        case 'LAST_32':
          return stage == 'r32' || stage.contains('32') || stage.contains('round_of_32') || stage.contains('last_32');
        case 'LAST_16':
          return stage == 'r16' || stage.contains('16') || stage.contains('round_of_16') || stage.contains('last_16');
        case 'QUARTER_FINALS':
          return stage == 'qf' || stage.contains('quarter') || stage.contains('1/4') || stage.contains('quarter_final');
        case 'SEMI_FINALS':
          return stage == 'sf' || stage.contains('semi') || stage.contains('1/2') || stage.contains('semi_final');
        case 'THIRD_PLACE':
          return stage == 'thirdplace' || stage == 'third_place' || stage.contains('third');
        case 'FINAL':
          return stage == 'final' || (stage.contains('final') && !stage.contains('semi') && !stage.contains('quarter'));
        default:
          return false;
      }
    }).toList();
  }

  Widget _buildTeamLogo(String logoUrl) {
    if (logoUrl.isNotEmpty && logoUrl.contains('http')) {
      return Image.network(
        logoUrl,
        width: 32,
        height: 32,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildDefaultFlagIcon(),
      );
    }
    return _buildDefaultFlagIcon();
  }

  Widget _buildDefaultFlagIcon() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: widget.primaryColor.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.sports_soccer_rounded, size: 18, color: widget.primaryColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'مراحل حذفی (${widget.selectedYear})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
          backgroundColor: widget.primaryColor,
          foregroundColor: Colors.white,
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: widget.accentColor,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'یک‌شانزدهم نهایی'),
              Tab(text: 'یک‌هشتم نهایی'),
              Tab(text: 'یک‌چهارم نهایی'),
              Tab(text: 'نیمه نهایی'),
              Tab(text: 'رده‌بندی'),
              Tab(text: 'فینال'),
            ],
          ),
        ),
        body: FutureBuilder<List<WorldCupMatch>>(
          future: _matchesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator(color: widget.primaryColor));
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'خطا در دریافت اطلاعات: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              );
            }

            final allMatches = snapshot.data ?? [];

            final round32 = _filterByStage(allMatches, 'LAST_32');
            final last16 = _filterByStage(allMatches, 'LAST_16');
            final quarters = _filterByStage(allMatches, 'QUARTER_FINALS');
            final semifinals = _filterByStage(allMatches, 'SEMI_FINALS');
            final finalMatch = _filterByStage(allMatches, 'FINAL');

            return TabBarView(
              children: [
                _buildMatchList(context, round32, 'بازی‌های مرحله یک‌شانزدهم نهایی هنوز مشخص یا ثبت نشده‌اند.'),
                _buildMatchList(context, last16, 'بازی‌های مرحله یک‌هشتم نهایی هنوز مشخص یا ثبت نشده‌اند.'),
                _buildMatchList(context, quarters, 'بازی‌های مرحله یک‌چهارم نهایی هنوز مشخص یا ثبت نشده‌اند.'),
                _buildMatchList(context, semifinals, 'بازی‌های مرحله نیمه‌نهایی هنوز مشخص یا ثبت نشده‌اند.'),
                _buildMatchList(context, _filterByStage(allMatches, 'THIRD_PLACE'), 'بازی رده‌بندی هنوز مشخص یا ثبت نشده است.'),
                _buildMatchList(context, finalMatch, 'بازی فینال هنوز مشخص یا ثبت نشده است.'),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMatchList(BuildContext context, List<WorldCupMatch> matches, String emptyMessage) {
    if (matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_events_outlined, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          match.homeTeam,
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildTeamLogo(match.homeLogo),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.primaryColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    match.score,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: widget.primaryColor,
                    ),
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _buildTeamLogo(match.awayLogo),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          match.awayTeam,
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}