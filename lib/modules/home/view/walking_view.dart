import 'package:flutter/material.dart';

import '../../../core/values/app_color.dart';
import '../../../core/values/app_style.dart';
import '../widgets/previous_list_view_widgets.dart';
import '../widgets/walking_button_widget.dart';

class WalkingView extends StatelessWidget {
  final List<Map<String, String>> walkData = List.generate(
    15,
        (index) => {
      "duration": "1.10 Hour Walking",
      "date": "04/06/2025",
      "steps": "8,000 Steps",
    },
  );

  WalkingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(top: 10, bottom: 20, left: 16, right: 15),
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.colorShadow),
            borderRadius: BorderRadius.circular(12),
            color: AppColors.pageBackgroundWhite,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 130,
                height: 130,
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.colorBorderGray,
                    width: 9,
                  ),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Column(
                  children: [
                    Text('Today', style: subTitleTextStyleGray),
                    SizedBox(height: 5),
                    Text(
                      '4.10',
                      style: TextStyle(
                        fontSize: 28,
                        color: AppColors.colorPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('Hour', style: subTitleTextStyleGray),
                  ],
                ),
              ),
              Column(
                children: [
                  WalkingbuttonWidgets(
                    title: 'Start',
                    color: AppColors.colorAccentGreen,
                    onPressed: () {},
                  ),
                  WalkingbuttonWidgets(
                    title: 'POSS',
                    color: AppColors.colorAccentGray,
                    onPressed: () {},
                  ),
                  WalkingbuttonWidgets(
                    title: 'STOP',
                    color: AppColors.colorAccentRed,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(child: PreviousListViewWidgets(walkData: walkData)),
      ],
    );
  }
}