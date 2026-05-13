import 'package:flutter/material.dart';
import '../../../core/values/app_color.dart';
import '../../../l10n/app_localizations.dart';

class RunningSubtabWidgets extends StatelessWidget {
  const RunningSubtabWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            indicatorColor: AppColors.colorPrimary,
            labelColor: AppColors.colorPrimary,
            unselectedLabelColor: AppColors.colorPrimaryGray,

            tabs: [
              Tab(text: l10n.t('running')),
              Tab(text: l10n.t('cycling')),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Center(child: Text(l10n.t('runningInUnderWorking'))),
                Center(child: Text(l10n.t('cyclingInUnderWorking'))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}