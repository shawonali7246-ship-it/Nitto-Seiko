import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_color.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

class RankingViewList extends StatelessWidget {
  final List<Map<String, dynamic>>? rankingData;
  final String? currentUserUid; // 👈 Add this line

  const RankingViewList({
    super.key,
    required this.rankingData,
    this.currentUserUid, // 👈 And this
  });

  @override
  Widget build(BuildContext context) {
    if (rankingData == null || rankingData!.isEmpty) {
      return const Center(
        child: Text(
          'No previous rankings',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: rankingData!.length,
      itemBuilder: (context, index) {
        final item = rankingData![index];
        final int rank = item['rank'] ?? index + 1;
        final String name = item['name'] ?? 'Unknown';
        final int steps = item['steps'] ?? 0;
        final bool isCurrentUser = item['uid'] == currentUserUid;

        return Card(
          color: isCurrentUser ? Colors.blue.shade50 : Colors.white,
          elevation: 1.5,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isCurrentUser
                  ? Colors.blue
                  : AppColors.colorAccentGreen,
              child: Text("$rank", style: titleTextStyleWhite),
            ),
            title: Text(
              isCurrentUser ? "$name (You)" : name,
              style: subTitleTextStyleBlack.copyWith(
                fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: Text("$steps Step's", style: othersTextStyleGray),
          ),
        );
      },
    );
  }
}