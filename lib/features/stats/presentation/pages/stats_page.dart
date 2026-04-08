import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../home/domain/models/focus_day_record.dart';
import '../../../home/domain/models/focus_insights.dart';
import '../../../home/presentation/providers/task_provider.dart';
import '../../../../core/theme/app_theme.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskProvider);
    final insights = ref.watch(focusInsightsProvider);

    if (!taskState.loaded) {
      return const ColoredBox(
        color: AppTheme.homeBackground,
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.homeAccent),
        ),
      );
    }

    final monthlyRate = _monthlyCompletionRate(taskState.history);
    final weeklyHours = insights.weeklyFocusMinutes / 60;

    return ColoredBox(
      color: AppTheme.homeBackground,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            _TopBar(streak: insights.currentStreak),
            const SizedBox(height: 22),
            Text(
              'CURRENT MOMENTUM',
              style: GoogleFonts.outfit(
                color: AppTheme.homeSecondaryText,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${insights.currentStreak}',
                    style: GoogleFonts.outfit(
                      color: AppTheme.homePrimaryText,
                      fontSize: 46,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  TextSpan(
                    text: '.\ndays in a row',
                    style: GoogleFonts.outfit(
                      color: AppTheme.homePrimaryText,
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                      height: 1.05,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _CompletionRingCard(rate: monthlyRate),
            const SizedBox(height: 16),
            _ConsistencyCard(points: insights.weeklyPoints),
            const SizedBox(height: 16),
            _VelocityCard(insights: insights),
            const SizedBox(height: 16),
            _FocusHoursCard(hours: weeklyHours),
            const SizedBox(height: 16),
            _AchievementCard(insights: insights),
          ],
        ),
      ),
    );
  }

  double _monthlyCompletionRate(List<FocusDayRecord> history) {
    if (history.isEmpty) {
      return 0;
    }

    final now = DateTime.now();
    final recent = history.where((record) {
      final date = record.date;
      return now.difference(date).inDays <= 30;
    }).toList();

    if (recent.isEmpty) {
      return 0;
    }

    final totalTasks =
        recent.fold<int>(0, (sum, record) => sum + record.totalCount);
    final totalCompleted =
        recent.fold<int>(0, (sum, record) => sum + record.completedCount);
    if (totalTasks == 0) {
      return 0;
    }
    return totalCompleted / totalTasks;
  }
}

class _TopBar extends StatelessWidget {
  final int streak;

  const _TopBar({required this.streak});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Deep3',
          style: GoogleFonts.outfit(
            color: AppTheme.homePrimaryText,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.homeSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.homeBorder),
          ),
          child: Row(
            children: [
              Text(
                '$streak',
                style: GoogleFonts.outfit(
                  color: AppTheme.homePrimaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.local_fire_department_rounded,
                color: Color(0xFFFF8A3D),
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompletionRingCard extends StatelessWidget {
  final double rate;

  const _CompletionRingCard({required this.rate});

  @override
  Widget build(BuildContext context) {
    final percentage = (rate * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.homeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MONTHLY RATE',
            style: GoogleFonts.outfit(
              color: AppTheme.homeSecondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 190,
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: rate.clamp(0.0, 1.0),
                      strokeWidth: 10,
                      backgroundColor: AppTheme.homeBorder,
                      color: AppTheme.homeAccent,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percentage%',
                        style: GoogleFonts.outfit(
                          color: AppTheme.homePrimaryText,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'MONTHLY RATE',
                        style: GoogleFonts.outfit(
                          color: AppTheme.homeSecondaryText,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  final List<FocusWeekPoint> points;

  const _ConsistencyCard({required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.homeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Consistency Profile',
            style: GoogleFonts.outfit(
              color: AppTheme.homePrimaryText,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your focus over the last 7 days.',
            style: GoogleFonts.outfit(
              color: AppTheme.homeSecondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 126,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final point in points)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            height: 28 + (point.completionRatio * 64),
                            decoration: BoxDecoration(
                              color: point.completedCount == 0
                                  ? AppTheme.homeBorder
                                  : AppTheme.homeAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            point.label.substring(0, 3),
                            style: GoogleFonts.outfit(
                              color: AppTheme.homeSecondaryText,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VelocityCard extends StatelessWidget {
  final FocusInsights insights;

  const _VelocityCard({required this.insights});

  @override
  Widget build(BuildContext context) {
    final delta = (insights.velocityChange * 100).round();
    final isPositive = delta >= 0;
    final averagePerDay = insights.weeklyPoints.fold<double>(
          0,
          (sum, point) => sum + point.completedCount,
        ) /
        7;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.homeAccent,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.homeAccent.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.bolt_rounded,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(height: 14),
          Text(
            isPositive ? 'Velocity is up $delta%' : 'Velocity is down ${delta.abs()}%',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'You are completing tasks faster than your recent baseline.',
            style: GoogleFonts.outfit(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${averagePerDay.toStringAsFixed(1)} avg tasks / day',
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusHoursCard extends StatelessWidget {
  final double hours;

  const _FocusHoursCard({required this.hours});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.homeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Focus Hours',
            style: GoogleFonts.outfit(
              color: AppTheme.homePrimaryText,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            hours.toStringAsFixed(1),
            style: GoogleFonts.outfit(
              color: AppTheme.homePrimaryText,
              fontSize: 38,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'hours logged this week',
            style: GoogleFonts.outfit(
              color: AppTheme.homeSecondaryText,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.homeBorder,
              borderRadius: BorderRadius.circular(999),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (hours / 10).clamp(0.0, 1.0),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.homeAccent,
                  borderRadius: BorderRadius.all(Radius.circular(999)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final FocusInsights insights;

  const _AchievementCard({required this.insights});

  @override
  Widget build(BuildContext context) {
    final rate = insights.completionRate;
    final title = rate >= 0.8
        ? 'Deep Diver Rank'
        : insights.currentStreak >= 3
            ? 'Momentum Builder'
            : 'Getting Started';
    final subtitle = rate >= 0.8
        ? 'You consistently close the loop on what matters.'
        : insights.currentStreak >= 3
            ? 'Your rhythm is building. Keep the chain alive.'
            : 'Define priorities daily and the data will start compounding.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.homeBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.homeCompletedSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: AppTheme.homeAccent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.outfit(
                    color: AppTheme.homePrimaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: GoogleFonts.outfit(
                    color: AppTheme.homeSecondaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
