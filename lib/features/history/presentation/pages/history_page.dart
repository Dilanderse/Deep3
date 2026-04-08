import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../home/domain/models/focus_day_record.dart';
import '../../../home/presentation/providers/task_provider.dart';
import '../../../../core/theme/app_theme.dart';

const int _minimumContributionWeeks = 12;
const double _heatCellSize = 11;
const double _heatCellSpacing = 4;
const double _weekSpacing = 4;
const double _monthLabelHeight = 14;
const double _monthLabelMinGap = 10;

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskProvider);
    final insights = ref.watch(focusInsightsProvider);
    final history = taskState.history;

    if (!taskState.loaded) {
      return const ColoredBox(
        color: AppTheme.homeBackground,
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.homeAccent),
        ),
      );
    }

    return ColoredBox(
      color: AppTheme.homeBackground,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            _TopBar(currentStreak: insights.currentStreak),
            const SizedBox(height: 22),
            _StreakCard(
              currentStreak: insights.currentStreak,
              bestStreak: insights.bestStreak,
            ),
            const SizedBox(height: 18),
            _ContributionGalleryCard(history: history),
            const SizedBox(height: 28),
            Text(
              'RECENT ACTIVITY',
              style: GoogleFonts.outfit(
                color: AppTheme.homeSecondaryText,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 14),
            if (history.isEmpty)
              const _EmptyHistoryState()
            else
              for (final record in history.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HistoryRecordTile(record: record),
                ),
            const SizedBox(height: 18),
            const _QuoteCard(),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final int currentStreak;

  const _TopBar({required this.currentStreak});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Row(
          children: [
            const Icon(
              Icons.history_rounded,
              color: AppTheme.homeAccent,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'History',
              style: GoogleFonts.outfit(
                color: AppTheme.homePrimaryText,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const Spacer(),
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
                '$currentStreak',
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

class _StreakCard extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;

  const _StreakCard({required this.currentStreak, required this.bestStreak});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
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
          Text(
            'CURRENT STREAK',
            style: GoogleFonts.outfit(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$currentStreak',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                TextSpan(
                  text: ' Days',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Personal record: $bestStreak days',
            style: GoogleFonts.outfit(
              color: Colors.white.withValues(alpha: 0.84),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContributionGalleryCard extends StatefulWidget {
  final List<FocusDayRecord> history;

  const _ContributionGalleryCard({required this.history});

  @override
  State<_ContributionGalleryCard> createState() =>
      _ContributionGalleryCardState();
}

class _ContributionGalleryCardState extends State<_ContributionGalleryCard> {
  final ScrollController _scrollController = ScrollController();
  bool _didAlignToLatest = false;
  int _lastRenderedWeekCount = 0;

  @override
  void didUpdateWidget(covariant _ContributionGalleryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.history.length != widget.history.length) {
      _didAlignToLatest = false;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _alignToLatest(int weekCount) {
    if (_didAlignToLatest && _lastRenderedWeekCount == weekCount) {
      return;
    }

    _lastRenderedWeekCount = weekCount;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      _didAlignToLatest = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final timeline = _ContributionTimeline.fromHistory(widget.history);
    _alignToLatest(timeline.weeks.length);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.homeBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1A2238),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Contribution\nGallery',
                  style: GoogleFonts.outfit(
                    color: AppTheme.homePrimaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ),
              const _Legend(),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final viewportWidth = constraints.maxWidth;
              final contentWidth = timeline.contentWidth;
              final centeredInset = contentWidth < viewportWidth
                  ? (viewportWidth - contentWidth) / 2
                  : 0.0;
              final displayedMarkers = _visibleMonthMarkers(
                timeline.monthMarkers,
                centeredInset: centeredInset,
              );

              return Scrollbar(
                controller: _scrollController,
                thumbVisibility: timeline.canScroll,
                radius: const Radius.circular(999),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: contentWidth < viewportWidth
                        ? viewportWidth
                        : contentWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: _monthLabelHeight,
                          child: Stack(
                            children: [
                              for (final marker in displayedMarkers)
                                Positioned(
                                  left: marker.leftOffset + centeredInset,
                                  child: Text(
                                    marker.label,
                                    style: GoogleFonts.outfit(
                                      color: AppTheme.homeSecondaryText,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: EdgeInsets.only(left: centeredInset),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (
                                var index = 0;
                                index < timeline.weeks.length;
                                index++
                              )
                                Padding(
                                  padding: EdgeInsets.only(
                                    right: index == timeline.weeks.length - 1
                                        ? 0
                                        : _weekSpacing,
                                  ),
                                  child: Column(
                                    children: [
                                      for (final date in timeline.weeks[index])
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: _heatCellSpacing,
                                          ),
                                          child: _HeatCell(
                                            ratio:
                                                timeline
                                                    .historyByDate[_dateKey(
                                                      date,
                                                    )]
                                                    ?.completionRatio ??
                                                0,
                                            isToday:
                                                _dateKey(date) ==
                                                _dateKey(timeline.today),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                timeline.canScroll
                    ? 'Swipe left to explore earlier months'
                    : 'Your recent focus is shown here',
                style: GoogleFonts.outfit(
                  color: AppTheme.homeSecondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<_MonthMarker> _visibleMonthMarkers(
    List<_MonthMarker> markers, {
    required double centeredInset,
  }) {
    final visible = <_MonthMarker>[];
    var lastMarkerRight = double.negativeInfinity;

    for (final marker in markers) {
      final left = marker.leftOffset + centeredInset;
      final estimatedWidth = (marker.label.length * 7.2) + 2;
      if (left - lastMarkerRight < _monthLabelMinGap) {
        continue;
      }
      visible.add(marker);
      lastMarkerRight = left + estimatedWidth;
    }

    return visible;
  }

  String _dateKey(DateTime date) {
    final value = DateTime(date.year, date.month, date.day);
    return value.toIso8601String().split('T').first;
  }
}

class _ContributionTimeline {
  final DateTime today;
  final Map<String, FocusDayRecord> historyByDate;
  final List<List<DateTime>> weeks;
  final List<_MonthMarker> monthMarkers;

  const _ContributionTimeline({
    required this.today,
    required this.historyByDate,
    required this.weeks,
    required this.monthMarkers,
  });

  double get contentWidth =>
      (weeks.length * (_heatCellSize + _weekSpacing)) - _weekSpacing;

  bool get canScroll => weeks.length > _minimumContributionWeeks;

  factory _ContributionTimeline.fromHistory(List<FocusDayRecord> history) {
    final historyByDate = {
      for (final record in history) record.dateKey: record,
    };
    final today = _startOfDay(DateTime.now());
    final minimumStart = today.subtract(
      const Duration(days: (_minimumContributionWeeks * 7) - 1),
    );
    final earliestRecordDate = history.isEmpty
        ? minimumStart
        : history
              .map((record) => _startOfDay(record.date))
              .reduce((left, right) => left.isBefore(right) ? left : right);
    final visibleStart = earliestRecordDate.isBefore(minimumStart)
        ? earliestRecordDate
        : minimumStart;
    final alignedStart = visibleStart.subtract(
      Duration(days: visibleStart.weekday - 1),
    );
    final alignedEnd = today.add(
      Duration(days: DateTime.daysPerWeek - today.weekday),
    );
    final totalDays = alignedEnd.difference(alignedStart).inDays + 1;
    final totalWeeks = (totalDays / DateTime.daysPerWeek).ceil();
    final weeks = [
      for (var weekIndex = 0; weekIndex < totalWeeks; weekIndex++)
        [
          for (var dayIndex = 0; dayIndex < DateTime.daysPerWeek; dayIndex++)
            alignedStart.add(Duration(days: (weekIndex * 7) + dayIndex)),
        ],
    ];

    final monthMarkers = <_MonthMarker>[];
    final seenMonths = <String>{};
    void addMarker(int weekIndex, DateTime date) {
      final monthKey = DateFormat('yyyy-MM').format(date);
      if (!seenMonths.add(monthKey)) {
        return;
      }
      monthMarkers.add(
        _MonthMarker(
          label: DateFormat('MMM').format(date).toUpperCase(),
          leftOffset: weekIndex * (_heatCellSize + _weekSpacing),
        ),
      );
    }

    addMarker(0, visibleStart);
    for (var weekIndex = 0; weekIndex < weeks.length; weekIndex++) {
      for (final date in weeks[weekIndex]) {
        if (date.isBefore(visibleStart) || date.isAfter(today)) {
          continue;
        }
        if (date.day == 1) {
          addMarker(weekIndex, date);
        }
      }
    }

    return _ContributionTimeline(
      today: today,
      historyByDate: historyByDate,
      weeks: weeks,
      monthMarkers: monthMarkers,
    );
  }
}

class _MonthMarker {
  final String label;
  final double leftOffset;

  const _MonthMarker({required this.label, required this.leftOffset});
}

DateTime _startOfDay(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'LESS',
          style: GoogleFonts.outfit(
            color: AppTheme.homeSecondaryText,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 8),
        for (final color in const [
          Color(0xFFE8ECF5),
          Color(0xFFD7E2FF),
          Color(0xFF94B5FF),
          AppTheme.homeAccent,
        ])
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 4),
        Text(
          'MORE',
          style: GoogleFonts.outfit(
            color: AppTheme.homeSecondaryText,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HeatCell extends StatelessWidget {
  final double ratio;
  final bool isToday;

  const _HeatCell({required this.ratio, required this.isToday});

  @override
  Widget build(BuildContext context) {
    Color fillColor;
    if (ratio >= 1) {
      fillColor = AppTheme.homeAccent;
    } else if (ratio >= 0.67) {
      fillColor = const Color(0xFF7BA4FF);
    } else if (ratio > 0) {
      fillColor = const Color(0xFFD6E2FF);
    } else {
      fillColor = const Color(0xFFE9ECF4);
    }

    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(3),
        border: isToday
            ? Border.all(
                color: AppTheme.homePrimaryText.withValues(alpha: 0.25),
              )
            : null,
      ),
    );
  }
}

class _HistoryRecordTile extends StatelessWidget {
  final FocusDayRecord record;

  const _HistoryRecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final weekday = DateFormat('EEE').format(record.date).toUpperCase();
    final dayNumber = DateFormat('d').format(record.date);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.homeBorder),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weekday,
                  style: GoogleFonts.outfit(
                    color: AppTheme.homeSecondaryText,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  dayNumber,
                  style: GoogleFonts.outfit(
                    color: AppTheme.homePrimaryText,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titleForRecord(record),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                    color: AppTheme.homePrimaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var index = 0; index < 3; index++)
                      Expanded(
                        child: Container(
                          height: 5,
                          margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
                          decoration: BoxDecoration(
                            color: index < record.completedCount
                                ? AppTheme.homeAccent
                                : AppTheme.homeBorder,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            record.completedCount > 0
                ? Icons.check_circle_rounded
                : Icons.chevron_right_rounded,
            color: record.completedCount > 0
                ? AppTheme.homeAccent
                : AppTheme.homeSecondaryText,
          ),
        ],
      ),
    );
  }

  String _titleForRecord(FocusDayRecord record) {
    if (record.isPerfectDay) {
      return 'All Tasks Resolved';
    }
    if (record.completedCount == 0) {
      return 'Focus Planned';
    }
    if (record.completedCount == 1 && record.tasks.isNotEmpty) {
      return record.tasks.first.title;
    }
    return '${record.completedCount} priorities completed';
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6F7FB), Color(0xFFEDEFF6)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.homeBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFB9BCC6), Color(0xFF4D515F)],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '"Consistency is the playground of masters."',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              color: AppTheme.homeSecondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.homeBorder),
      ),
      child: Text(
        'Your history will appear as soon as you start completing priorities across days.',
        style: GoogleFonts.outfit(
          color: AppTheme.homeSecondaryText,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.45,
        ),
      ),
    );
  }
}
