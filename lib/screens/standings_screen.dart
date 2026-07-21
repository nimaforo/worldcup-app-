import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'team_squad_screen.dart';

class StandingsScreen extends StatefulWidget {
  final String selectedYear;

  const StandingsScreen({
    super.key,
    this.selectedYear = '2026',
  });

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  final ApiService _apiService = ApiService();
  late Future<Map<String, dynamic>> _standingsFuture;

  static const Color worldCupGreen = Color(0xFF003F2D);

  @override
  void initState() {
    super.initState();
    _fetchStandings();
  }

  @override
  void didUpdateWidget(covariant StandingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedYear != widget.selectedYear) {
      _fetchStandings();
    }
  }

  void _fetchStandings() {
    setState(() {
      _standingsFuture = _apiService.getStandings(year: widget.selectedYear);
    });
  }

  List<dynamic> _groupsToList(dynamic groups) {
    if (groups is Map<String, dynamic>) {
      return groups.entries.map((entry) {
        return {
          'stage': 'group_${entry.key.toString().toLowerCase()}',
          'teams': entry.value is List ? entry.value : [],
        };
      }).toList();
    }
    return [];
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value.replaceAll(RegExp(r'[^0-9-]'), '')) ?? 0;
    }
    return 0;
  }

  String _getFallbackFlagUrl(String teamName) {
    final String normalized = teamName.toLowerCase().replaceAll(RegExp(r"[\s'’\u00E9\u00E7\u00F6\u00FC]"), '');
    final Map<String, String> mapping = {
      'mexico': 'mx',
      'southafrica': 'za',
      'korearepublic': 'kr',
      'czechia': 'cz',
      'bosniaandherzegovina': 'ba',
      'qatar': 'qa',
      'switzerland': 'ch',
      'canada': 'ca',
      'usa': 'us',
      'unitedstates': 'us',
      'australia': 'au',
      'paraguay': 'py',
      'turkiye': 'tr',
      'turkey': 'tr',
      'brazil': 'br',
      'japan': 'jp',
      'france': 'fr',
      'sweden': 'se',
      'germany': 'de',
      'netherlands': 'nl',
      'morocco': 'ma',
      'ecuador': 'ec',
      'cotedivoire': 'ci',
      'colombia': 'co',
      'spain': 'es',
      'england': 'gb',
      'portugal': 'pt',
      'argentina': 'ar',
      'iran': 'ir',
      'saudiarabia': 'sa',
      'egypt': 'eg',
    };
    final String code = mapping[normalized] ?? mapping[teamName.toLowerCase().replaceAll(RegExp(r"[\s'’]"), '')] ?? 'un';
    return 'https://flagcdn.com/w80/$code.png';
  }

  // تابع استاندارد برای تبدیل کلیدهای API (Legacy & Canonical) به عناوین فارسی
  String _getStageDisplayName(String? stage) {
    if (stage == null || stage.isEmpty) return 'گروه';

    final String cleanedStage = stage.toLowerCase().trim();

    final Map<String, String> stageMapper = {
      // --- مرحله گروهی (A تا L) ---
      'group_a': 'گروه A',
      'group_b': 'گروه B',
      'group_c': 'گروه C',
      'group_d': 'گروه D',
      'group_e': 'گروه E',
      'group_f': 'گروه F',
      'group_g': 'گروه G',
      'group_h': 'گروه H',
      'group_i': 'گروه I',
      'group_j': 'گروه J',
      'group_k': 'گروه K',
      'group_l': 'گروه L',
    };

    if (stageMapper.containsKey(cleanedStage)) {
      return stageMapper[cleanedStage]!;
    }

    // اگر به صورت تکی مثل 'a' یا 'group a' ارسال شده باشد
    if (cleanedStage.length == 1 && cleanedStage.compareTo('a') >= 0 && cleanedStage.compareTo('l') <= 0) {
      return 'گروه ${cleanedStage.toUpperCase()}';
    }

    return cleanedStage.replaceAll('_', ' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'جدول گروه‌های جام جهانی ${widget.selectedYear}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        centerTitle: true,
        backgroundColor: worldCupGreen,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _fetchStandings();
          await _standingsFuture;
        },
        color: worldCupGreen,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _standingsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: worldCupGreen),
              );
            }

            if (snapshot.hasError || snapshot.data == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('خطا در بارگذاری جدول رده‌بندی.'),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _fetchStandings,
                      icon: const Icon(Icons.refresh),
                      label: const Text('تلاش مجدد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: worldCupGreen,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            }

            final Map<String, dynamic> responseData = snapshot.data!;

            // استخراج لیست از کلید data یا standings یا groups
            final List<dynamic> standings = responseData['data'] is List
                ? responseData['data']
                : (responseData['standings'] as List? ?? _groupsToList(responseData['groups']));

            if (standings.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('جدولی برای نمایش این سال وجود ندارد.'),
                    const SizedBox(height: 8),
                    Text(
                      'سال انتخاب شده: ${widget.selectedYear}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: standings.length,
              itemBuilder: (context, index) {
                final groupData = standings[index];

                // پشتیبانی از کلیدهای stageNormalized, stage, group_name و group
                final String rawStage = groupData['stageNormalized'] ??
                    groupData['stage'] ??
                    groupData['group_name'] ??
                    groupData['group'] ??
                    '';

                final String groupName = _getStageDisplayName(rawStage);

                // استخراج لیست تیم‌ها
                final List<dynamic> table =
                    groupData['teams'] ?? groupData['table'] ?? [];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            groupName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: worldCupGreen,
                            ),
                          ),
                        ),
                        Table(
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          columnWidths: const {
                            0: FlexColumnWidth(0.8),
                            1: FlexColumnWidth(3.2),
                            2: FlexColumnWidth(0.8),
                            3: FlexColumnWidth(1.0),
                            4: FlexColumnWidth(1.2),
                          },
                          children: [
                            const TableRow(
                              decoration: BoxDecoration(color: Colors.black12),
                              children: [
                                _HeaderCell(text: 'رتبه'),
                                _HeaderCell(
                                    text: 'تیم (مشاهده بازیکنان)',
                                    align: TextAlign.right),
                                _HeaderCell(text: 'بازی'),
                                _HeaderCell(text: 'برد'),
                                _HeaderCell(text: 'مساوی'),
                                _HeaderCell(text: 'باخت'),
                                _HeaderCell(text: 'تفاضل'),
                                _HeaderCell(text: 'امتیاز'),
                              ],
                            ),
                            ...table.map((row) {
                              final Map<String, dynamic> rowMap = row is Map<String, dynamic>
                                  ? row
                                  : <String, dynamic>{};
                              final dynamic teamField = rowMap['team'];
                              final String teamName = rowMap['team_name'] ??
                                  rowMap['name'] ??
                                  (teamField is Map<String, dynamic>
                                      ? teamField['name']?.toString()
                                      : (teamField is String ? teamField : null)) ??
                                  'نامشخص';
                              String crestUrl = rowMap['flag'] ??
                                  rowMap['logo'] ??
                                  (teamField is Map<String, dynamic> ? teamField['crest']?.toString() : null) ??
                                  '';
                              if (crestUrl.isEmpty && teamName.isNotEmpty && teamName != 'نامشخص') {
                                crestUrl = _getFallbackFlagUrl(teamName);
                              }
                              final int position = _parseInt(rowMap['position'] ?? rowMap['rank']);
                              final int playedGames = _parseInt(rowMap['played'] ?? rowMap['playedGames']);
                              final int wins = _parseInt(rowMap['won'] ?? rowMap['wins']);
                              final int draws = _parseInt(rowMap['drawn'] ?? rowMap['draws'] ?? rowMap['ties']);
                              final int losses = _parseInt(rowMap['lost'] ?? rowMap['losses']);
                              final int goalDifference = _parseInt(rowMap['gd'] ?? rowMap['goalDifference']);
                              final int points = _parseInt(rowMap['pts'] ?? rowMap['points']);
                              final int teamId = _parseInt(rowMap['id'] ?? (teamField is Map<String, dynamic> ? teamField['id'] : null));

                              return TableRow(
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: Colors.black12),
                                  ),
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      position > 0 ? '$position' : '-',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0, horizontal: 4.0),
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => TeamSquadScreen(
                                              teamId: teamId,
                                              teamName: teamName,
                                              selectedYear: widget.selectedYear,
                                            ),
                                          ),
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(4),
                                      child: Row(
                                        children: [
                                          _buildCrestWidget(crestUrl),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              teamName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue,
                                                decoration:
                                                    TextDecoration.underline,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      '$playedGames',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      '$wins',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      '$draws',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      '$losses',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      '$goalDifference',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      '$points',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: worldCupGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCrestWidget(String crestUrl) {
    if (crestUrl.isEmpty) {
      return const Icon(Icons.outlined_flag_rounded,
          size: 18, color: worldCupGreen);
    }
    return Image.network(
      crestUrl,
      width: 20,
      height: 20,
      errorBuilder: (c, e, s) =>
          const Icon(Icons.outlined_flag_rounded, size: 18, color: worldCupGreen),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final TextAlign align;

  const _HeaderCell({required this.text, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        textAlign: align,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}