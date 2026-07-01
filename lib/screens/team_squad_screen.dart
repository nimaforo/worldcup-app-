import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TeamSquadScreen extends StatelessWidget {
  final int teamId;
  final String teamName;

  const TeamSquadScreen({super.key, required this.teamId, required this.teamName});

  static const Color worldCupGreen = Color(0xFF003F2D);
  static const Color worldCupGold = Color(0xFFD4AF37);

  // 📋 متد کمکی برای ترجمه و زیباسازی نام پست‌ها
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('لیست بازیکنان $teamName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: worldCupGreen,
        foregroundColor: Colors.white,
        centerTitle: true,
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

          // 🗂️ دسته‌بندی هوشمند بازیکنان بر اساس پست بازی
          Map<String, List<dynamic>> categorizedSquad = {
            'Goalkeeper': [],
            'Defence': [],
            'Midfield': [],
            'Offence': [],
          };

          for (var player in squad) {
            String pos = player['position'] ?? 'Other';
            if (categorizedSquad.containsKey(pos)) {
              categorizedSquad[pos]!.add(player);
            } else {
              // اگر پستی خارج از این ۴ دسته بود (مثلاً تستی)، در بخش مهاجمان یا سایرین قرار گیرد
              categorizedSquad['Offence']!.add(player);
            }
          }

          // تبدیل نقش‌های پر شده به یک لیست برای ساخت داینامیک اسکرول
          final activeSections = categorizedSquad.keys
              .where((key) => categorizedSquad[key]!.isNotEmpty)
              .toList();

          return Column(
            children: [
              // کارت هدر برای نمایش نام سرمربی
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: worldCupGreen.withValues(alpha: 0.08),
                  border: const Border(bottom: BorderSide(color: Colors.black12)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.person_pin_rounded, color: worldCupGreen, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      'سرمربی: $coach',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: worldCupGreen, fontSize: 14),
                    ),
                  ],
                ),
              ),
              
              // لیست دسته‌بندی شده بازیکنان همراه با خط جداکننده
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
                        // 🛠️ خط جداکننده و عنوان پست بازی
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0, left: 16, right: 16, bottom: 8),
                          child: Row(
                            children: [
                              Text(
                                _getSectionTitle(positionKey),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold, 
                                  color: worldCupGreen, 
                                  fontSize: 14
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Divider(color: worldCupGold, thickness: 1.5)
                              ),
                            ],
                          ),
                        ),
                        
                        // رندر کردن بازیکنان مربوط به این پست خاص
                        ...playersInPosition.map((player) {
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            elevation: 0.5,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: worldCupGreen.withValues(alpha: 0.1),
                                radius: 18,
                                child: const Icon(Icons.person, color: worldCupGreen, size: 20),
                              ),
                              title: Text(
                                player['name'] ?? 'نامشخص',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              subtitle: Text(
                                'ملیت: ${player['nationality'] ?? 'نامشخص'}',
                                style: TextStyle(color: Colors.grey[600], fontSize: 11),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(6)
                                ),
                                child: Text(
                                  'سن: ${player['dateOfBirth'] != null ? (DateTime.now().year - DateTime.parse(player['dateOfBirth']).year) : '--'}',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black87),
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