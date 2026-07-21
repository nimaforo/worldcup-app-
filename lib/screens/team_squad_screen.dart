import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TeamSquadScreen extends StatefulWidget {
  final int teamId;
  final String teamName;
  final String selectedYear;

  const TeamSquadScreen({
    super.key,
    required this.teamId,
    required this.teamName,
    required this.selectedYear,
  });

  @override
  State<TeamSquadScreen> createState() => _TeamSquadScreenState();
}

class _TeamSquadScreenState extends State<TeamSquadScreen> {
  final ApiService _apiService = ApiService();
  // تغییر تایپ متغیر به List<dynamic>
  late Future<List<dynamic>> _squadFuture;

  @override
  void initState() {
    super.initState();
    _squadFuture = _apiService.getTeamSquad(widget.teamName, year: widget.selectedYear);
  }

  @override
  void didUpdateWidget(covariant TeamSquadScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedYear != widget.selectedYear || oldWidget.teamName != widget.teamName) {
      setState(() {
        _squadFuture = _apiService.getTeamSquad(widget.teamName, year: widget.selectedYear);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('بازیکنان تیم ${widget.teamName}'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _squadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('خطا در دریافت لیست بازیکنان: ${snapshot.error}'),
            );
          }

          final List<dynamic> squad = snapshot.data ?? [];

          if (squad.isEmpty) {
            return const Center(child: Text('بازیکنی یافت نشد.'));
          }

          return ListView.builder(
            itemCount: squad.length,
            itemBuilder: (context, index) {
              final player = squad[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text('${player['jersey'] ?? '-'}'),
                ),
                title: Text(player['name'] ?? 'نامشخص'),
                subtitle: Text('پست: ${player['position'] ?? '-'} | باشگاه: ${player['club']?['name'] ?? '-'}'),
              );
            },
          );
        },
      ),
    );
  }
}