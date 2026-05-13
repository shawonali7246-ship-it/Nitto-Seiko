import 'package:flutter/material.dart';
import 'package:nittoseiko_health_care/modules/home/view/walking_view.dart';
import '../../../core/values/app_color.dart';
import '../view/steps_view.dart';

class WalkingSubtabWidgets extends StatelessWidget {
  const WalkingSubtabWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            indicatorColor: AppColors.colorPrimary,
            labelColor: AppColors.colorPrimary,
            unselectedLabelColor: AppColors.colorPrimaryGray,

            tabs: [
              Tab(text: 'Steps'),
              Tab(text: 'Walking'),
            ],
          ),
          Expanded(child: TabBarView(children: [StepsView(), WalkingView()])),
        ],
      ),
    );
  }
}