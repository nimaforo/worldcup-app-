import 'package:flutter/material.dart';
import 'dart:math';
import '../services/api_service.dart';

class TeamSquadScreen extends StatelessWidget {
  final int teamId;
  final String teamName;

  const TeamSquadScreen({super.key, required this.teamId, required this.teamName});

  static const Color worldCupGreen = Color(0xFF003F2D);
  static const Color worldCupGold = Color(0xFFD4AF37);

  // 🎨 لیست رنگ‌های شیک و ملایم برای پس‌زمینه آواتار بازیکنان
  static const List<Color> avatarColors = [
    Color(0xFF2A9D8F), Color(0xFFE76F51), Color(0xFFF4A261),
    Color(0xFF457B9D), Color(0xFF1D3557), Color(0xFF6A4C93),
    Color(0xFF8338EC), Color(0xFF3A86FF), Color(0xFF0077B6),
  ];

  // 📝 متد استخراج حروف اول نام بازیکن (مثلاً Lionel Messi -> LM)
  String _getInitials(String name) {
    if (name.isEmpty) return "P";
    List<String> words = name.trim().split(' ');
    if (words.length >= 2) {
      return (words[0][0] + words[1][0]).toUpperCase();
    }
    return words[0][0].toUpperCase();
  }

  String _getSectionTitle(String position) {
    switch (position) {
      case 'Goalkeeper': return 'دروازه‌بان‌ها (Goalkeepers)';
      case 'Defence': return 'مدافعان (Defenders)';
      case 'Midfield': return 'هافبک‌ها (Midfielders)';
      case 'Offence': return 'مهاجمان (Forwards)';
      default: return 'سایر بازیکنان';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text('لیست بازیکنان $teamName', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5)),
        backgroundColor: worldCupGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: ApiService().getTeamSquad(teamId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: worldCupGreen));
          }
          if (snapshot.hasError || snapshot.data == null) {
            return const Center(child: Text('اطلاعات بازیکنان این تیم در دسترس نیست.'));
          }

          final data = snapshot.data!;
          final List<dynamic> squad = data['squad'] ?? [];
          final String coach = data['coach']?['name'] ?? 'ثبت نشده در فیفا';

          if (squad.isEmpty) {
            return const Center(child: Text('هیچ بازیکنی برای این تیم یافت نشد.'));
          }

          Map<String, List<dynamic>> categorizedSquad = {
            'Goalkeeper': [], 'Defence': [], 'Midfield': [], 'Offence': [],
          };

          for (var player in squad) {
            String pos = player['position'] ?? 'Other';
            if (categorizedSquad.containsKey(pos)) {
              categorizedSquad[pos]!.add(player);
            } else {
              categorizedSquad['Offence']!.add(player);
            }
          }

          final activeSections = categorizedSquad.keys
              .where((key) => categorizedSquad[key]!.isNotEmpty)
              .toList();

          return Column(
            children: [
              // 👑 هدر مدرن و شیشه‌ای برای سرمربی
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [worldCupGreen, worldCupGreen.withValues(alpha: 0.85)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: worldCupGreen.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.psychology_rounded, color: worldCupGold, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'سرمربی: $coach',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: activeSections.length,
                  itemBuilder: (context, sectionIndex) {
                    final String positionKey = activeSections[sectionIndex];
                    final List<dynamic> playersInPosition = categorizedSquad[positionKey]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0, left: 16, right: 16, bottom: 8),
                          child: Row(
                            children: [
                              Text(
                                _getSectionTitle(positionKey),
                                style: const TextStyle(fontWeight: FontWeight.w800, color: worldCupGreen, fontSize: 14),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(child: Divider(color: worldCupGold, thickness: 1.5)),
                            ],
                          ),
                        ),
                        
                        ...playersInPosition.map((player) {
                          // اختصاص یک رنگ رندوم اما ثابت بر اساس نام بازیکن
                          final int colorIndex = player['name'].toString().length % avatarColors.length;
                          final Color avatarBg = avatarColors[colorIndex];

                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              leading: CircleAvatar(
                                backgroundColor: avatarBg,
                                radius: 20,
                                child: Text(
                                  _getInitials(player['name'] ?? ''),
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
                                ),
                              ),
                              title: Text(
                                player['name'] ?? 'نامشخص',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1A1A1A)),
                              ),
                              subtitle: Text(
                                'ملیت: ${player['nationality'] ?? 'نامشخص'}',
                                style: const TextStyle(color: Colors.black45, fontSize: 11),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: worldCupGreen.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'سن: ${player['dateOfBirth'] != null ? (DateTime.now().year - DateTime.parse(player['dateOfBirth']).year) : '--'}',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: worldCupGreen),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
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
}