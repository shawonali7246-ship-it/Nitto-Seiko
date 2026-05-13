import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:lottie/lottie.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:nittoseiko_health_care/core/values/app_color.dart';
import '../../../../core/values/app_style.dart';
import '../../../../l10n/app_localizations.dart';

class StepsSummaryCard extends StatefulWidget {
  const StepsSummaryCard({
    super.key,
    required this.stepsToday,
    required this.dailyGoal,
    this.celebrateOnGoalReached = true,
  });

  final int stepsToday;
  final int dailyGoal;
  final bool celebrateOnGoalReached;

  @override
  State<StepsSummaryCard> createState() => _StepsSummaryCardState();
}

class _StepsSummaryCardState extends State<StepsSummaryCard> {
  int? _shownForGoalThisSession;
  int _lastSteps = 0;
  bool _showCelebration = false;
  Timer? _celebrationTimer;

  @override
  void initState() {
    super.initState();
    _lastSteps = widget.stepsToday;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeTriggerOnMount();
    });
  }

  @override
  void didUpdateWidget(covariant StepsSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.dailyGoal != widget.dailyGoal) {
      _shownForGoalThisSession = null;
      _maybeTriggerNow();
    } else {
      final goal = widget.dailyGoal <= 0 ? 1 : widget.dailyGoal;
      final crossed = (_lastSteps < goal) && (widget.stepsToday >= goal);
      if (crossed) _maybeTriggerNow();
    }

    _lastSteps = widget.stepsToday;
  }

  @override
  void dispose() {
    _celebrationTimer?.cancel();
    super.dispose();
  }

  double get _currentPercent {
    final goal = widget.dailyGoal <= 0 ? 1 : widget.dailyGoal;
    final raw = widget.stepsToday / goal;
    return raw.isFinite ? raw.clamp(0.0, 1.0) : 0.0;
  }

  bool get _goalReachedNow =>
      widget.stepsToday >= (widget.dailyGoal <= 0 ? 1 : widget.dailyGoal);

  void _maybeTriggerOnMount() {
    if (!widget.celebrateOnGoalReached) return;
    if (_goalReachedNow && _shownForGoalThisSession != widget.dailyGoal) {
      _triggerCelebrationOnce();
    }
  }

  void _maybeTriggerNow() {
    if (!widget.celebrateOnGoalReached) return;
    if (_goalReachedNow && _shownForGoalThisSession != widget.dailyGoal) {
      _triggerCelebrationOnce();
    }
  }

  void _triggerCelebrationOnce() {
    _shownForGoalThisSession = widget.dailyGoal;
    setState(() => _showCelebration = true);
    _celebrationTimer?.cancel();
    _celebrationTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      setState(() => _showCelebration = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 20, left: 16, right: 15),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.colorShadow),
        borderRadius: BorderRadius.circular(12),
        color: AppColors.pageBackgroundWhite,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularPercentIndicator(
                  key: ValueKey('${widget.dailyGoal}-${widget.stepsToday}'),
                  radius: 80,
                  lineWidth: 13,
                  animation: true,
                  animateFromLastPercent: true,
                  animationDuration: 600,
                  percent: _currentPercent,
                  circularStrokeCap: CircularStrokeCap.round,
                  progressColor: AppColors.colorPrimary,
                  backgroundColor: AppColors.colorBorderGray,
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: _showCelebration
                      ? const _GoalCenter(key: ValueKey('goal'))
                      : _StepsCenter(
                    key: const ValueKey('count'),
                    stepsToday: widget.stepsToday,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Icon(Icons.directions_walk, size: 48, color: AppColors.colorTextBlack),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.t('todayGoal'), style: subTitleTextStyleGray),
                  Row(
                    children: [
                      Text('${widget.dailyGoal}', style: subTitleTextStyleBlack),
                      Text(' ${l10n.t('steps')}', style: subTitleTextStyleGray),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepsCenter extends StatelessWidget {
  const _StepsCenter({super.key, required this.stepsToday});
  final int stepsToday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: key,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.t('today'), style: subTitleTextStyleGray),
        const SizedBox(height: 5),
        Text(
          '$stepsToday',
          style: TextStyle(
            fontSize: 28,
            color: AppColors.colorPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(l10n.t('steps'), style: subTitleTextStyleGray),
      ],
    );
  }
}

class _GoalCenter extends StatelessWidget {
  const _GoalCenter({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 110,
      child: Lottie.asset(
        'asset/lottie/Trophy.json',
        repeat: false,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// Live goal wrapper
class StepsSummaryCardLiveGoal extends StatefulWidget {
  const StepsSummaryCardLiveGoal({
    super.key,
    required this.stepsToday,
    this.defaultGoal = 10000,
    this.celebrateOnGoalReached = true,
  });

  final int stepsToday;
  final int defaultGoal;
  final bool celebrateOnGoalReached;

  @override
  State<StepsSummaryCardLiveGoal> createState() => _StepsSummaryCardLiveGoalState();
}

class _StepsSummaryCardLiveGoalState extends State<StepsSummaryCardLiveGoal> {
  int _asInt(dynamic v, {int fallback = 10000}) {
    if (v == null) return fallback;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(height: 180, child: Center(child: CircularProgressIndicator()));
        }

        final goal = _asInt(snap.data!.data()?['stepGoal'], fallback: widget.defaultGoal);

        return StepsSummaryCard(
          stepsToday: widget.stepsToday,
          dailyGoal: goal,
          celebrateOnGoalReached: widget.celebrateOnGoalReached,
        );
      },
    );
  }
}