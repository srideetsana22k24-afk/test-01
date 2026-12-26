import 'package:flutter/material.dart';
import '../models/exam_calm_models.dart';
import '../screens/calm_tools_screen.dart';
import '../screens/home_screen.dart';
import '../screens/planner_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/settings_screen.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import 'exam_calm_logo.dart';
import 'study_timer_panel.dart';

IconData iconForSection(NavSection section, {bool filled = false}) {
  switch (section) {
    case NavSection.home:
      return filled ? Icons.home_rounded : Icons.home_outlined;
    case NavSection.planner:
      return filled ? Icons.event_note_rounded : Icons.event_note_outlined;
    case NavSection.calmTools:
      return filled ? Icons.spa_rounded : Icons.spa_outlined;
    case NavSection.progress:
      return filled ? Icons.insights_rounded : Icons.insights_outlined;
    case NavSection.settings:
      return filled ? Icons.settings_rounded : Icons.settings_outlined;
  }
}

class ExamCalmAppShell extends StatelessWidget {
  const ExamCalmAppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1024;
    final isMobile = width < 720;

    final Widget activeView = switch (state.activeSection) {
      NavSection.home => const HomeScreen(key: ValueKey('home')),
      NavSection.planner => const PlannerScreen(key: ValueKey('planner')),
      NavSection.calmTools => const CalmToolsScreen(key: ValueKey('calm-tools')),
      NavSection.progress => const ProgressScreen(key: ValueKey('progress')),
      NavSection.settings => const SettingsScreen(key: ValueKey('settings')),
    };

    final initials = (state.settings.name.trim().isNotEmpty
            ? state.settings.name.trim()[0]
            : 'S')
        .toUpperCase();

    return Scaffold(
      drawer: isDesktop ? null : const _MobileDrawer(),
      appBar: AppBar(
        toolbarHeight: 70,
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: p.border, height: 1),
        ),
        titleSpacing: isMobile ? 12 : 24,
        title: Row(
          children: [
            if (!isDesktop)
              Builder(
                builder: (ctx) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: IconButton(
                    tooltip: 'Open navigation menu',
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                    icon: Icon(Icons.menu_rounded, color: p.inkPrimary),
                  ),
                ),
              ),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => state.navigate(NavSection.home),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: ExamCalmLogo(showTagline: width >= 440),
              ),
            ),
            if (isDesktop) ...[
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: NavSection.values.map((section) {
                      final selected = state.activeSection == section;
                      return Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: _DesktopNavPill(
                          section: section,
                          selected: selected,
                          onTap: () => state.navigate(section),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ] else
              const Spacer(),
            // Quick Breathe shortcut
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => state.navigate(NavSection.calmTools),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width < 400 ? 10 : 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: p.sageTint,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.sageTintStrong),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.air_rounded, size: 17, color: p.sage),
                    if (width >= 400) ...[
                      const SizedBox(width: 6),
                      Text(
                        'Breathe',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.sage,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 10),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => state.navigate(NavSection.settings),
                child: Container(
                  padding: EdgeInsets.fromLTRB(5, 5, width >= 1180 ? 12 : 5, 5),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: p.lavenderTintStrong,
                        child: Text(
                          initials,
                          style: TextStyle(
                            color: p.lavender,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      if (width >= 1180) ...[
                        const SizedBox(width: 8),
                        Text(
                          state.settings.name.isEmpty ? 'Student' : state.settings.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: p.inkPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              p.canvas,
              p.lavenderTint.withValues(alpha: 0.35),
              p.blueTint.withValues(alpha: 0.3),
              p.canvas,
            ],
          ),
        ),
        child: Row(
          children: [
            if (!isMobile && !isDesktop)
              NavigationRail(
                backgroundColor: p.surface.withValues(alpha: 0.9),
                selectedIndex: state.activeSection.index,
                onDestinationSelected: (idx) => state.navigate(NavSection.values[idx]),
                labelType: NavigationRailLabelType.all,
                indicatorColor: p.lavenderTint,
                selectedIconTheme: IconThemeData(color: p.lavender),
                selectedLabelTextStyle: TextStyle(
                  color: p.lavender,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                unselectedIconTheme: IconThemeData(color: p.inkSecondary),
                unselectedLabelTextStyle: TextStyle(
                  color: p.inkSecondary,
                  fontSize: 12,
                ),
                destinations: NavSection.values
                    .map(
                      (s) => NavigationRailDestination(
                        icon: Icon(iconForSection(s)),
                        selectedIcon: Icon(iconForSection(s, filled: true)),
                        label: Text(s == NavSection.calmTools ? 'Calm' : s.label),
                      ),
                    )
                    .toList(),
              ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: AnimatedSwitcher(
                      duration: state.settings.reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: SingleChildScrollView(
                        key: ValueKey(state.activeSection),
                        padding: EdgeInsets.fromLTRB(
                          isMobile ? 16 : 28,
                          isMobile ? 18 : 26,
                          isMobile ? 16 : 28,
                          36,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.storageNotice != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.sandTint,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: p.sandTintStrong),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.info_outline_rounded,
                                          size: 18, color: p.sand),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          state.storageNotice!,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: p.inkPrimary,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Dismiss notice',
                                        onPressed: state.dismissStorageNotice,
                                        icon: const Icon(Icons.close_rounded, size: 18),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (state.studyTimer.isActiveOrReminder &&
                                !(state.activeSection == NavSection.calmTools &&
                                    state.activeCalmTab == CalmToolTab.timer))
                              const Padding(
                                padding: EdgeInsets.only(bottom: 14),
                                child: _PersistentTimerBanner(),
                              ),
                            activeView,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isMobile
          ? DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: NavigationBar(
                selectedIndex: state.activeSection.index,
                onDestinationSelected: (idx) => state.navigate(NavSection.values[idx]),
                destinations: NavSection.values
                    .map(
                      (s) => NavigationDestination(
                        icon: Icon(iconForSection(s)),
                        selectedIcon: Icon(iconForSection(s, filled: true)),
                        label: s == NavSection.calmTools ? 'Calm' : s.label,
                      ),
                    )
                    .toList(),
              ),
            )
          : null,
    );
  }
}

class _DesktopNavPill extends StatelessWidget {
  const _DesktopNavPill({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final NavSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Material(
      color: selected ? p.lavenderTint : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? p.lavenderTintStrong : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                iconForSection(section, filled: selected),
                size: 15,
                color: selected ? p.lavender : p.inkSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                section.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? p.lavender : p.inkSecondary,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: p.lavender,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PersistentTimerBanner extends StatelessWidget {
  const _PersistentTimerBanner();

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final timer = state.studyTimer;
    final p = context.calm;
    final isBreakReminder = timer.phase == StudyTimerPhase.breakReminder;
    final isBreak =
        timer.phase == StudyTimerPhase.onBreak || timer.phase == StudyTimerPhase.pausedBreak;

    final bg = isBreakReminder || isBreak ? p.sageTint : p.lavenderTint;
    final border = isBreakReminder || isBreak ? p.sageTintStrong : p.lavenderTintStrong;
    final accent = isBreakReminder || isBreak ? p.sage : p.lavender;

    final label = isBreakReminder
        ? 'Time for a gentle ${timer.breakMinutes}m break — ${state.currentBreakSuggestion}'
        : isBreak
            ? 'Break · ${StudyTimerPanel.formatClock(timer.remainingSeconds)} left'
            : '${timer.linkedSubject} · ${StudyTimerPanel.formatClock(timer.remainingSeconds)} left';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isBreakReminder
                    ? Icons.coffee_outlined
                    : isBreak
                        ? Icons.eco_outlined
                        : Icons.timer_outlined,
                size: 18,
                color: accent,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.inkPrimary,
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (timer.isRunning)
                TextButton(
                  onPressed: state.pauseStudyTimer,
                  child: const Text('Pause'),
                )
              else if (timer.isPaused)
                TextButton(
                  onPressed: state.resumeStudyTimer,
                  child: const Text('Resume'),
                )
              else if (isBreakReminder)
                TextButton(
                  onPressed: state.skipBreak,
                  child: const Text('Skip'),
                ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                onPressed: () => state.openCalmTool(CalmToolTab.timer),
                child: Text(isBreakReminder ? 'View break' : 'Open timer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer();

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;

    return Drawer(
      backgroundColor: p.canvas,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const ExamCalmLogo(showTagline: false, size: 34),
                  IconButton(
                    tooltip: 'Close menu',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: p.inkPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: p.border),
              const SizedBox(height: 12),
              ...NavSection.values.map((section) {
                final selected = state.activeSection == section;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: selected ? p.lavenderTint : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        state.navigate(section);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected ? p.lavenderTintStrong : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: selected ? p.lavender : p.surface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected ? Colors.transparent : p.border,
                                ),
                              ),
                              child: Icon(
                                iconForSection(section, filled: selected),
                                size: 19,
                                color: selected ? p.onAccent : p.inkSecondary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    section.label,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: selected ? p.lavender : p.inkPrimary,
                                    ),
                                  ),
                                  Text(
                                    section.hint,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.inkMuted,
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
                );
              }),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.sageTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.sageTintStrong),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No rush today, ${state.settings.name.isEmpty ? 'friend' : state.settings.name}.',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: p.sage,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rest and gentle resets are part of a healthy exam routine.',
                      style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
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
}
