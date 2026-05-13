import 'package:flutter/material.dart';

import '../../../core/values/app_color.dart';

class PreviousListViewWidgets extends StatelessWidget {
  const PreviousListViewWidgets({super.key, required this.walkData});

  final List<Map<String, String>> walkData;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: walkData.length,
      itemBuilder: (context, index) {
        final walk = walkData[index];
        return ListTile(
          leading: Container(
            decoration: BoxDecoration(
              color: AppColors.colorAccentGreen.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(6),
            ),
            padding: EdgeInsets.all(10),
            child: Icon(Icons.directions_walk, color: Colors.black),
          ),
          title: Text(
            walk["duration"]!,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(walk["date"]!),
          trailing: Text(
            walk["steps"]!,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}

