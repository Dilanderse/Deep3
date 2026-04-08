import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/stats/presentation/pages/stats_page.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/motion.dart';
import '../widgets/navigation_provider.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationProvider);

    final pages = [const HomePage(), const HistoryPage(), const StatsPage()];

    return Scaffold(
      backgroundColor: AppTheme.homeBackground,
      body: AnimatedSwitcher(
        duration: MotionTokens.slow,
        switchInCurve: MotionTokens.emphasized,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            fit: StackFit.expand,
            children: [...previousChildren, ...?maybeElement(currentChild)],
          );
        },
        transitionBuilder: (child, animation) {
          return buildFadeSlideTransition(
            child: child,
            animation: animation,
            beginOffsetY: 0.02,
            beginScale: 0.995,
          );
        },
        child: KeyedSubtree(
          key: ValueKey(currentIndex),
          child: pages[currentIndex],
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(),
    );
  }
}
