import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'team_squad_screen.dart'; // ایمپورت صفحه جدید بازیکنان

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<dynamic>> _standingsFuture;

  static const Color worldCupGreen = Color(0xFF003F2D);

  @override
  void initState() {
    super.initState();
    _standingsFuture = _apiService.getStandings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جدول گروه‌های جام جهانی ۲۰۲۶',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        centerTitle: true,
        backgroundColor: worldCupGreen,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _standingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: worldCupGreen));
          }
          if (snapshot.hasError || snapshot.data == null) {
            return const Center(child: Text('خطا در بارگذاری جدول رده‌بندی.'));
          }

          final standings = snapshot.data!;

          return ListView.builder(
            itemCount: standings.length,
            itemBuilder: (context, index) {
              final groupData = standings[index];
              final String groupName =
                  groupData['group']?.toString().replaceAll('_', ' ') ?? 'گروه';
              final List<dynamic> table = groupData['table'] ?? [];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          groupName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: worldCupGreen),
                        ),
                      ),
                      Table(
                        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                        columnWidths: const {
                          0: FlexColumnWidth(0.8), // رتبه
                          1: FlexColumnWidth(3.2), // تیم
                          2: FlexColumnWidth(0.8), // بازی
                          3: FlexColumnWidth(1),   // تفاضل
                          4: FlexColumnWidth(1.2), // امتیاز
                        },
                        children: [
                          const TableRow(
                            decoration: BoxDecoration(color: Colors.black12),
                            children: [
                              Padding(padding: EdgeInsets.all(8.0), child: Text('رتبه', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('تیم (مشاهده بازیکنان)', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('بازی', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('تفاضل', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                              Padding(padding: EdgeInsets.all(8.0), child: Text('امتیاز', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            ],
                          ),
                          ...table.map((row) {
                            final team = row['team'] ?? {};
                            return TableRow(
                              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.black12))),
                              children: [
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(row['position'].toString(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
                                
                                // بخش کلیک‌بر بر روی نام تیم برای انتقال به صفحه بازیکنان
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => TeamSquadScreen(
                                            teamId: team['id'],
                                            teamName: team['name'] ?? 'تیم ملی',
                                          ),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(4),
                                    child: Row(
                                      children: [
                                        (team['crest'] != null && team['crest'].toString().isNotEmpty)
                                            ? Image.network(team['crest'], width: 20, height: 20, errorBuilder: (c, e, s) => const Icon(Icons.outlined_flag_rounded, size: 18, color: worldCupGreen))
                                            : const Icon(Icons.outlined_flag_rounded, size: 18, color: worldCupGreen),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            team['name'] ?? 'نامشخص',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12, color: Colors.blue, decoration: TextDecoration.underline, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(row['playedGames'].toString(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(row['goalDifference'].toString(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
                                Padding(padding: const EdgeInsets.all(8.0), child: Text(row['points'].toString(), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: worldCupGreen))),
                              ],
                            );
                          }).toList(),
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
    );
  }
}