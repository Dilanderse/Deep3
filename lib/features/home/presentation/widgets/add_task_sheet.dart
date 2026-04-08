import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/motion.dart';
import '../../domain/models/task_model.dart';
import '../providers/task_provider.dart';

class AddTaskRequest {
  final String title;
  final TaskStatus status;
  final int estimatedMinutes;

  const AddTaskRequest({
    required this.title,
    required this.status,
    required this.estimatedMinutes,
  });
}

class AddTaskSheet extends ConsumerStatefulWidget {
  const AddTaskSheet({super.key});

  @override
  ConsumerState<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<AddTaskSheet> {
  final TextEditingController _controller = TextEditingController();
  TaskStatus _selectedStatus = TaskStatus.pending;
  int _selectedMinutes = AppConstants.defaultFocusMinutes;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Describe the priority first.')),
      );
      return;
    }

    if (ref.read(taskProvider).tasks.length >= AppConstants.maxTasksPerDay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can only keep 3 priorities per day.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      AddTaskRequest(
        title: title,
        status: _selectedStatus,
        estimatedMinutes: _selectedMinutes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(taskProvider);
    final taskCount = taskState.tasks.length;
    final isAtLimit = taskCount >= AppConstants.maxTasksPerDay;
    final nextPriorityIndex = (taskCount + 1).clamp(
      1,
      AppConstants.maxTasksPerDay,
    );

    return FractionallySizedBox(
      heightFactor: 0.94,
      child: Container(
        decoration: const BoxDecoration(
          color: AppTheme.homeBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        ),
        child: SafeArea(
          top: false,
          child: AnimatedPadding(
            duration: MotionTokens.medium,
            curve: MotionTokens.easeOut,
            padding: EdgeInsets.fromLTRB(
              24,
              18,
              24,
              MediaQuery.of(context).viewInsets.bottom + 28,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 30),
                    beginOffsetY: 0.02,
                    beginScale: 0.995,
                    child: Row(
                      children: [
                        _HeaderAction(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              DateFormat('MMMM d').format(DateTime.now()),
                              style: GoogleFonts.outfit(
                                color: AppTheme.homePrimaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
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
                            key: ValueKey(taskCount),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.homeSurface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.homeBorder),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '$taskCount',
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
                  ),
                  const SizedBox(height: 26),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 80),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PRIORITY SELECTION',
                          style: GoogleFonts.outfit(
                            color: AppTheme.homeSecondaryText,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'What is your primary focus today?',
                          style: GoogleFonts.outfit(
                            color: AppTheme.homePrimaryText,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _controller,
                          autofocus: true,
                          minLines: 3,
                          maxLines: 4,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          style: GoogleFonts.outfit(
                            color: AppTheme.homePrimaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'Describe the one thing that matters most...',
                            hintStyle: GoogleFonts.outfit(
                              color: AppTheme.homeSecondaryText.withValues(
                                alpha: 0.38,
                              ),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                            filled: true,
                            fillColor: AppTheme.homeSurface,
                            contentPadding: const EdgeInsets.all(18),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide(
                                color: AppTheme.homeBorder,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppTheme.homeAccent,
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Initial Status',
                          style: GoogleFonts.outfit(
                            color: AppTheme.homePrimaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _StatusOption(
                          title: 'Waiting',
                          icon: Icons.hourglass_bottom_rounded,
                          isSelected: _selectedStatus == TaskStatus.pending,
                          onTap: () => setState(
                            () => _selectedStatus = TaskStatus.pending,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _StatusOption(
                          title: 'In Progress',
                          icon: Icons.bolt_rounded,
                          isSelected: _selectedStatus == TaskStatus.active,
                          onTap: () => setState(
                            () => _selectedStatus = TaskStatus.active,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Deep Work',
                          style: GoogleFonts.outfit(
                            color: AppTheme.homePrimaryText,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final preset
                                in AppConstants.focusMinutePresets)
                              _MinuteChip(
                                minutes: preset,
                                isSelected: _selectedMinutes == preset,
                                onTap: () =>
                                    setState(() => _selectedMinutes = preset),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 220),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.homeSurface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppTheme.homeBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: AppTheme.homeAccent,
                            size: 18,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Deep3 Wisdom',
                            style: GoogleFonts.outfit(
                              color: AppTheme.homePrimaryText,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Defining a single priority reduces cognitive load. Be specific, be bold, and start now.',
                            style: GoogleFonts.outfit(
                              color: AppTheme.homeSecondaryText,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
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
                              key: ValueKey(_selectedMinutes),
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 16,
                                  color: AppTheme.homeSecondaryText,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Estimated Deep Work: $_selectedMinutes min',
                                  style: GoogleFonts.outfit(
                                    color: AppTheme.homeSecondaryText,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 260),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: PressScale(
                            pressedScale: isAtLimit ? 1 : 0.985,
                            child: FilledButton(
                              onPressed: isAtLimit ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.homeAccent,
                                disabledBackgroundColor: AppTheme
                                    .homeSecondaryText
                                    .withValues(alpha: 0.28),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: Text(
                                isAtLimit
                                    ? 'Daily Limit Reached'
                                    : 'Set Priority $nextPriorityIndex',
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isAtLimit
                              ? 'Remove or finish a priority before adding another one.'
                              : 'You can adjust this priority until the daily lock-in.',
                          style: GoogleFonts.outfit(
                            color: AppTheme.homeSecondaryText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: Material(
        color: AppTheme.homeSurface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 18, color: AppTheme.homePrimaryText),
          ),
        ),
      ),
    );
  }
}

class _StatusOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusOption({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: MotionTokens.medium,
            curve: MotionTokens.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.homeAccentSoft
                  : AppTheme.homeSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppTheme.homeAccent : AppTheme.homeBorder,
              ),
            ),
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: MotionTokens.quick,
                  transitionBuilder: (child, animation) {
                    return buildFadeSlideTransition(
                      child: child,
                      animation: animation,
                      beginOffsetY: 0.02,
                      beginScale: 0.95,
                    );
                  },
                  child: Icon(
                    key: ValueKey(isSelected),
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected
                        ? AppTheme.homeAccent
                        : AppTheme.homeSecondaryText,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.outfit(
                      color: AppTheme.homePrimaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  icon,
                  color: isSelected
                      ? AppTheme.homeAccent
                      : AppTheme.homeSecondaryText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MinuteChip extends StatelessWidget {
  final int minutes;
  final bool isSelected;
  final VoidCallback onTap;

  const _MinuteChip({
    required this.minutes,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: MotionTokens.medium,
            curve: MotionTokens.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.homeAccentSoft
                  : AppTheme.homeSurface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isSelected ? AppTheme.homeAccent : AppTheme.homeBorder,
              ),
            ),
            child: Text(
              '$minutes min',
              style: GoogleFonts.outfit(
                color: isSelected
                    ? AppTheme.homeAccent
                    : AppTheme.homePrimaryText,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
