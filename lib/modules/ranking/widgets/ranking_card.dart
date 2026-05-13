import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/core/values/app_color.dart';
import 'package:nittoseiko_health_care/core/values/app_style.dart';

class RankingCardWidgets extends StatelessWidget {
  const RankingCardWidgets({
    super.key,
    required this.currentUserUid,
    required this.rankingList,
  });

  final String currentUserUid;
  final List<Map<String, dynamic>> rankingList;
  int? getUserRank(
      String currentUserUid,
      List<Map<String, dynamic>> rankingList,
      ) {
    for (final item in rankingList) {
      if (item['uid'] == currentUserUid) {
        return item['rank'] as int?;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int?>(
      future: Future.value(getUserRank(currentUserUid, rankingList)),
      builder: (context, snapshot) {
        final userRank = snapshot.data;

        return Row(
          children: [
            // Rank Circle
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppColors.colorBorderGray,
                          width: 9,
                        ),
                        shape: BoxShape.circle,
                        color: AppColors.pageBackgroundWhite,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        snapshot.connectionState == ConnectionState.waiting
                            ? CircularProgressIndicator(strokeWidth: 2)
                            : Text(
                          userRank?.toString() ?? "--",
                          style: titleTextStylePrimary,
                        ),
                        Text("Rank", style: titleTextStyleGray),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(width: 20),
            // Bar Chart
            Expanded(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 10000,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          // Safely access names from rankingList
                          if (value.toInt() < rankingList.length) {
                            return Text(
                              rankingList[value.toInt()]['name'],
                              style: TextStyle(fontSize: 10),
                            );
                          } else {
                            return const Text('');
                          }
                        },
                        reservedSize: 30,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(rankingList.length, (index) {
                    return _makeBarGroup(
                      index + 1,
                      rankingList[index]['steps']?.toDouble() ?? 0.0,
                    );
                  }),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  BarChartGroupData _makeBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppColors.colorPrimary,
          width: 16,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}