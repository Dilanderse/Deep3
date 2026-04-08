import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../domain/models/task_model.dart';
import '../providers/task_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/motion.dart';

class TaskCard extends ConsumerWidget {
  final TaskModel task;
  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presentation = _TaskCardPresentation.fromStatus(task.status);

    return PressScale(
      child: GestureDetector(
        onTap: () {
          TaskStatus nextStatus;
          if (task.status == TaskStatus.pending) {
            nextStatus = TaskStatus.active;
          } else if (task.status == TaskStatus.active) {
            nextStatus = TaskStatus.completed;
          } else {
            nextStatus = TaskStatus.pending;
          }
          HapticFeedback.selectionClick();
          ref.read(taskProvider.notifier).updateTaskStatus(task.id, nextStatus);
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          ref.read(taskProvider.notifier).removeTask(task.id);
        },
        child: AnimatedContainer(
          duration: MotionTokens.medium,
          curve: MotionTokens.easeOut,
          height: 186,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.homeSurface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: presentation.borderColor),
            boxShadow: [
              BoxShadow(
                color: presentation.shadowColor,
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
              const BoxShadow(
                color: Color(0x0D1A2238),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AnimatedSwitcher(
                        duration: MotionTokens.medium,
                        transitionBuilder: (child, animation) {
                          return buildFadeSlideTransition(
                            child: child,
                            animation: animation,
                            beginOffsetY: 0.03,
                            beginScale: 0.97,
                          );
                        },
                        child: _StatusChip(
                          key: ValueKey(task.status),
                          label: presentation.statusLabel,
                          backgroundColor: presentation.badgeBackgroundColor,
                          foregroundColor: presentation.badgeForegroundColor,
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
                            beginScale: 0.94,
                          );
                        },
                        child: Icon(
                          key: ValueKey(task.status),
                          presentation.trailingIcon,
                          color: presentation.trailingIconColor,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  AnimatedDefaultTextStyle(
                    duration: MotionTokens.medium,
                    curve: MotionTokens.easeOut,
                    style: GoogleFonts.outfit(
                      color: presentation.titleColor,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      height: 1.24,
                    ),
                    child: Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: MotionTokens.medium,
                    transitionBuilder: (child, animation) {
                      return buildFadeSlideTransition(
                        child: child,
                        animation: animation,
                        beginOffsetY: 0.03,
                        beginScale: 0.985,
                      );
                    },
                    child: Text(
                      _supportingCopy,
                      key: ValueKey(task.status),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        color: AppTheme.homeSecondaryText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSwitcher(
                duration: MotionTokens.medium,
                transitionBuilder: (child, animation) {
                  return buildFadeSlideTransition(
                    child: child,
                    animation: animation,
                    beginOffsetY: 0.03,
                    beginScale: 0.985,
                  );
                },
                child: Row(
                  key: ValueKey(task.status),
                  children: [
                    AnimatedContainer(
                      duration: MotionTokens.medium,
                      curve: MotionTokens.easeOut,
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: presentation.metaDotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        presentation.metaLabel(task),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          color: presentation.metaTextColor,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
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
  }

  String get _supportingCopy {
    switch (task.status) {
      case TaskStatus.pending:
        return 'Queued as one of the few moves that matter today.';
      case TaskStatus.active:
        return 'Stay with it until the meaningful part is done.';
      case TaskStatus.completed:
        return 'Closed cleanly and counted in today\'s score.';
    }
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _StatusChip({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: MotionTokens.medium,
      curve: MotionTokens.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          color: foregroundColor,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

class _TaskCardPresentation {
  final String statusLabel;
  final Color badgeBackgroundColor;
  final Color badgeForegroundColor;
  final Color borderColor;
  final Color shadowColor;
  final Color trailingIconColor;
  final IconData trailingIcon;
  final Color titleColor;
  final Color metaDotColor;
  final Color metaTextColor;
  final String Function(TaskModel task) metaLabel;

  const _TaskCardPresentation({
    required this.statusLabel,
    required this.badgeBackgroundColor,
    required this.badgeForegroundColor,
    required this.borderColor,
    required this.shadowColor,
    required this.trailingIconColor,
    required this.trailingIcon,
    required this.titleColor,
    required this.metaDotColor,
    required this.metaTextColor,
    required this.metaLabel,
  });

  factory _TaskCardPresentation.fromStatus(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return _TaskCardPresentation(
          statusLabel: 'WAITING',
          badgeBackgroundColor: AppTheme.homeWaitingSoft,
          badgeForegroundColor: AppTheme.homeSecondaryText,
          borderColor: AppTheme.homeBorder,
          shadowColor: const Color(0x081A2238),
          trailingIconColor: AppTheme.homeSecondaryText,
          trailingIcon: Icons.more_horiz_rounded,
          titleColor: AppTheme.homePrimaryText,
          metaDotColor: AppTheme.homeSecondaryText,
          metaTextColor: AppTheme.homeSecondaryText,
          metaLabel: (task) => '${task.estimatedMinutes} min planned focus',
        );
      case TaskStatus.active:
        return _TaskCardPresentation(
          statusLabel: 'IN PROGRESS',
          badgeBackgroundColor: AppTheme.homeAccentSoft,
          badgeForegroundColor: AppTheme.homeAccent,
          borderColor: AppTheme.homeAccent.withValues(alpha: 0.22),
          shadowColor: AppTheme.homeAccent.withValues(alpha: 0.16),
          trailingIconColor: AppTheme.homeAccent,
          trailingIcon: Icons.auto_awesome_rounded,
          titleColor: AppTheme.homePrimaryText,
          metaDotColor: AppTheme.homeAccent,
          metaTextColor: AppTheme.homeAccent,
          metaLabel: (task) => 'Focused session • ${task.estimatedMinutes} min',
        );
      case TaskStatus.completed:
        return _TaskCardPresentation(
          statusLabel: 'COMPLETED',
          badgeBackgroundColor: AppTheme.homeCompletedSoft,
          badgeForegroundColor: const Color(0xFF8782A6),
          borderColor: AppTheme.homeBorder,
          shadowColor: const Color(0x081A2238),
          trailingIconColor: const Color(0xFF8D93A6),
          trailingIcon: Icons.check_circle_rounded,
          titleColor: const Color(0xFF7B8091),
          metaDotColor: const Color(0xFFB6BCD0),
          metaTextColor: const Color(0xFF9EA4B6),
          metaLabel: (task) =>
              'Completed ${DateFormat('hh:mm a').format(task.createdAt)}',
        );
    }
  }
}
