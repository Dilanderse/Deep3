import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../domain/models/task_model.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/add_task_sheet.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/motion.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskProvider);
    final tasks = taskState.tasks;
    final completedCount = tasks
        .where((task) => task.status == TaskStatus.completed)
        .length;
    final progress = completedCount / AppConstants.maxTasksPerDay;

    return ColoredBox(
      color: AppTheme.homeBackground,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 128),
              children: [
                _HomeHeader(
                  dateLabel: _getFormattedDate(),
                  momentum: tasks.length,
                ),
                const SizedBox(height: 24),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 90),
                  beginOffsetY: 0.03,
                  child: _DailyProgress(
                    completedCount: completedCount,
                    progress: progress,
                  ),
                ),
                const SizedBox(height: 26),
                for (
                  var index = 0;
                  index < AppConstants.maxTasksPerDay;
                  index++
                )
                  FadeSlideIn(
                    delay: Duration(milliseconds: 130 + (index * 55)),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: AnimatedSwitcher(
                        duration: MotionTokens.slow,
                        switchInCurve: MotionTokens.emphasized,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              ...previousChildren,
                              ...?maybeElement(currentChild),
                            ],
                          );
                        },
                        transitionBuilder: (child, animation) {
                          return buildFadeSlideTransition(
                            child: child,
                            animation: animation,
                            beginOffsetY: 0.08,
                            beginScale: 0.97,
                          );
                        },
                        child: index < tasks.length
                            ? TaskCard(
                                key: ValueKey(tasks[index].id),
                                task: tasks[index],
                              )
                            : KeyedSubtree(
                                key: ValueKey('empty-$index'),
                                child: _EmptyTaskSlot(
                                  index: index,
                                  onTap: () => _showAddTaskSheet(context, ref),
                                ),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 240),
                beginOffsetY: 0.1,
                child: _AddPriorityButton(
                  onPressed: () => _showAddTaskSheet(context, ref),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getFormattedDate() {
    return DateFormat('MMMM d').format(DateTime.now());
  }

  Future<void> _showAddTaskSheet(BuildContext context, WidgetRef ref) async {
    final request = await showModalBottomSheet<AddTaskRequest>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddTaskSheet(),
    );

    if (request == null || !context.mounted) {
      return;
    }

    final added = ref
        .read(taskProvider.notifier)
        .addTask(
          request.title,
          status: request.status,
          estimatedMinutes: request.estimatedMinutes,
        );

    if (!added) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can only keep 3 priorities per day.'),
        ),
      );
    }
  }
}

class _HomeHeader extends StatelessWidget {
  final String dateLabel;
  final int momentum;

  const _HomeHeader({required this.dateLabel, required this.momentum});

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 30),
      beginOffsetY: 0.02,
      beginScale: 0.995,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.homeSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.homeBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppTheme.homeAccent,
                ),
                const SizedBox(width: 8),
                Text(
                  dateLabel,
                  style: GoogleFonts.outfit(
                    color: AppTheme.homePrimaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          AnimatedSwitcher(
            duration: MotionTokens.medium,
            transitionBuilder: (child, animation) {
              return buildFadeSlideTransition(
                child: child,
                animation: animation,
                beginOffsetY: 0.03,
                beginScale: 0.98,
              );
            },
            child: Container(
              key: ValueKey(momentum),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.homeSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.homeBorder),
              ),
              child: Row(
                children: [
                  Text(
                    '$momentum',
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
          ),
        ],
      ),
    );
  }
}

class _DailyProgress extends StatelessWidget {
  final int completedCount;
  final double progress;

  const _DailyProgress({required this.completedCount, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CURRENT PROGRESS',
            style: GoogleFonts.outfit(
              color: AppTheme.homeSecondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: MotionTokens.medium,
            transitionBuilder: (child, animation) {
              return buildFadeSlideTransition(
                child: child,
                animation: animation,
                beginOffsetY: 0.04,
                beginScale: 0.985,
              );
            },
            child: RichText(
              key: ValueKey(completedCount),
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$completedCount/${AppConstants.maxTasksPerDay} ',
                    style: GoogleFonts.outfit(
                      color: AppTheme.homePrimaryText,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  TextSpan(
                    text: 'completed',
                    style: GoogleFonts.outfit(
                      color: AppTheme.homePrimaryText,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 4,
              color: AppTheme.homeBorder,
              child: TweenAnimationBuilder<double>(
                duration: MotionTokens.slow,
                curve: MotionTokens.emphasized,
                tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
                builder: (context, animatedProgress, child) {
                  return FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: animatedProgress,
                    child: child,
                  );
                },
                child: Container(
                  decoration: const BoxDecoration(color: AppTheme.homeAccent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTaskSlot extends StatelessWidget {
  final int index;
  final VoidCallback onTap;

  const _EmptyTaskSlot({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Ink(
            height: 178,
            decoration: BoxDecoration(
              color: AppTheme.homeSurface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppTheme.homeBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D1A2238),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.homeWaitingSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'OPEN SLOT',
                          style: GoogleFonts.outfit(
                            color: AppTheme.homeSecondaryText,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.add_circle_outline_rounded,
                        size: 20,
                        color: AppTheme.homeAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Add priority ${index + 1}',
                    style: GoogleFonts.outfit(
                      color: AppTheme.homePrimaryText,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Keep the list tight. One sharp outcome is enough.',
                    style: GoogleFonts.outfit(
                      color: AppTheme.homeSecondaryText,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Tap to define your next focus',
                    style: GoogleFonts.outfit(
                      color: AppTheme.homeAccent,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddPriorityButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddPriorityButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      pressedScale: 0.96,
      child: Material(
        color: AppTheme.homeAccent,
        elevation: 10,
        shadowColor: AppTheme.homeAccent.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: const SizedBox(
            width: 58,
            height: 58,
            child: Icon(Icons.add_rounded, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
