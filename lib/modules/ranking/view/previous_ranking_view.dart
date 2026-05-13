import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/ranking_view_list_widgets.dart';

class PreviousRankingView extends StatelessWidget {
  const PreviousRankingView({
    super.key,
    required this.date,
    required this.data,
  });

  final String date;
  final dynamic data;

  String? get currentUserUid => FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> rankingDataSafe =
    (data is List) ? data.cast<Map<String, dynamic>>() : const [];

    return Column(
      children: [
        Expanded(
          child: RankingViewList(
            rankingData: rankingDataSafe,
            currentUserUid: currentUserUid,
          ),
        ),
      ],
    );
  }
}