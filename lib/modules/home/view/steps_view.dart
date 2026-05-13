import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nittoseiko_health_care/modules/home/steps/state/steps_view_model.dart';
import 'package:nittoseiko_health_care/modules/home/steps/ui/steps_summary_card.dart';
import '../../../l10n/app_localizations.dart';

class StepsView extends StatelessWidget {
  const StepsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Consumer<StepsViewModel>(
      builder: (context, vm, child) {
        switch (vm.state) {
          case StepsState.loading:
            return const Center(child: CircularProgressIndicator());
          case StepsState.permissionDenied:
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.t('healthPermissionRequired')),
                  ElevatedButton(onPressed: vm.bootstrap, child: Text(l10n.t('grantPermission'))),
                ],
              ),
            );
          case StepsState.error:
            return Center(child: Text(vm.errorMessage ?? l10n.t('errorOccurred')));
          case StepsState.ready:
            return Column(
              children: [
                StepsSummaryCard(
                  stepsToday: vm.stepsToday,
                  dailyGoal: vm.dailyGoal,
                ),
              ],
            );
          default:
            return Center(child: Text(l10n.t('initializing')));
        }
      },
    );
  }
}