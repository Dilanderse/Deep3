import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import 'motion.dart';
import 'navigation_provider.dart';

class CustomBottomNav extends ConsumerWidget {
  const CustomBottomNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);

    return Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 18),
      decoration: BoxDecoration(
        color: AppTheme.homeSurface,
        border: Border(top: BorderSide(color: AppTheme.homeBorder)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1A2238),
            blurRadius: 18,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(
            icon: LucideIcons.layoutGrid,
            label: 'Home',
            isActive: currentIndex == 0,
            onTap: () => ref.read(navigationProvider.notifier).state = 0,
          ),
          _NavBarItem(
            icon: LucideIcons.history,
            label: 'History',
            isActive: currentIndex == 1,
            onTap: () => ref.read(navigationProvider.notifier).state = 1,
          ),
          _NavBarItem(
            icon: LucideIcons.barChart2,
            label: 'Stats',
            isActive: currentIndex == 2,
            onTap: () => ref.read(navigationProvider.notifier).state = 2,
          ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppTheme.homeAccent;
    final inactiveColor = AppTheme.homeSecondaryText;

    return PressScale(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: MotionTokens.medium,
            curve: MotionTokens.easeOut,
            width: 92,
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
            decoration: BoxDecoration(
              color: isActive
                  ? AppTheme.homeAccent.withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  duration: MotionTokens.medium,
                  curve: MotionTokens.easeOut,
                  scale: isActive ? 1 : 0.92,
                  child: Icon(
                    icon,
                    color: isActive ? activeColor : inactiveColor,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: MotionTokens.medium,
                  curve: MotionTokens.easeOut,
                  style: GoogleFonts.outfit(
                    color: isActive ? activeColor : inactiveColor,
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
