import 'package:flutter/material.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import 'calm_widgets.dart';

const _studyPresets = [15, 25, 35, 45];
const _breakPresets = [5, 10, 15];

class StudyTimerPanel extends StatelessWidget {
  const StudyTimerPanel({super.key});

  static String formatClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final mm = (safe ~/ 60).toString().padLeft(2, '0');
    final ss = (safe % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  Future<void> _openTaskPickerSheet(BuildContext context) async {
    final state = ExamCalmScope.of(context);
    final countdownTasks = state.todaysCountdownTasks.where((t) => !t.completed).toList();
    final routineTasks = state.sessions.where((s) => !s.completed).toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.calm.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        final p = ctx.calm;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text('Link a revision task',
                          style: Theme.of(ctx).textTheme.titleLarge),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Text(
                  'Choose a planned task so finishing your session updates your progress automatically.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      // Freeform calm focus option
                      _PickerTile(
                        title: 'Flexible calm study',
                        subtitle:
                            'No specific task · ${state.settings.preferredSessionMinutes}m',
                        tone: 'lavender',
                        badge: 'Open',
                        onTap: () {
                          state.selectTimerTask(
                            subject: 'Calm Focus',
                            title: 'Flexible study block',
                            tone: 'lavender',
                            durationMinutes: state.settings.preferredSessionMinutes,
                          );
                          Navigator.of(ctx).pop();
                        },
                      ),
                      if (countdownTasks.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text('From today’s countdown plan',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.inkMuted)),
                        const SizedBox(height: 6),
                        ...countdownTasks.map(
                          (t) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _PickerTile(
                              title: t.title,
                              subtitle: '${t.subject} · ${t.durationMinutes}m',
                              tone: t.tone,
                              badge: t.kind == 'review' ? 'Review' : 'Countdown',
                              onTap: () {
                                state.selectTimerTask(
                                  taskId: t.id,
                                  examId: t.examId,
                                  source: 'countdown',
                                  subject: t.subject,
                                  title: t.title,
                                  tone: t.tone,
                                  durationMinutes: t.durationMinutes,
                                );
                                Navigator.of(ctx).pop();
                              },
                            ),
                          ),
                        ),
                      ],
                      if (routineTasks.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text('From your Planner routine',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.inkMuted)),
                        const SizedBox(height: 6),
                        ...routineTasks.map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _PickerTile(
                              title: s.title,
                              subtitle: '${s.subject} · ${s.day} · ${s.durationMinutes}m',
                              tone: s.tone,
                              badge: s.energy,
                              onTap: () {
                                state.selectTimerTask(
                                  taskId: s.id,
                                  source: 'routine',
                                  subject: s.subject,
                                  title: s.title,
                                  tone: s.tone,
                                  durationMinutes: s.durationMinutes,
                                );
                                Navigator.of(ctx).pop();
                              },
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final timer = state.studyTimer;
    final p = context.calm;
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final reduceMotion =
        state.settings.reduceMotion || MediaQuery.disableAnimationsOf(context);

    final (statusLabel, statusTone) = switch (timer.phase) {
      StudyTimerPhase.idle => ('Ready to begin', 'blue'),
      StudyTimerPhase.studying => ('Focusing gently', 'lavender'),
      StudyTimerPhase.pausedStudy => ('Paused · take a breath', 'sand'),
      StudyTimerPhase.breakReminder => ('Break reminder', 'sage'),
      StudyTimerPhase.onBreak => ('Resting softly', 'sage'),
      StudyTimerPhase.pausedBreak => ('Break paused', 'sand'),
    };

    final progress = timer.totalSeconds <= 0
        ? 0.0
        : ((timer.totalSeconds - timer.remainingSeconds) / timer.totalSeconds)
            .clamp(0.0, 1.0);

    final mainCard = CalmCard(
      color: timer.phase == StudyTimerPhase.breakReminder
          ? p.sageTint
          : timer.phase == StudyTimerPhase.onBreak
              ? p.sageTint.withValues(alpha: 0.7)
              : p.surface,
      borderColor: timer.phase == StudyTimerPhase.breakReminder ||
              timer.phase == StudyTimerPhase.onBreak
          ? p.sageTintStrong
          : p.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Study & Break Timer',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    'Stays active even if you switch screens or refresh.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              TonePill(label: statusLabel, tone: statusTone),
            ],
          ),
          const SizedBox(height: 16),

          // Linked task card
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconBadge(
                      icon: Icons.menu_book_rounded,
                      tone: timer.linkedTone,
                      size: 36,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            timer.linkedSubject,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: p.accentFor(timer.linkedTone),
                            ),
                          ),
                          Text(
                            timer.linkedTitle,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (timer.phase == StudyTimerPhase.idle)
                  TextButton.icon(
                    onPressed: () => _openTaskPickerSheet(context),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                    label: const Text('Change task'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Visible Break Reminder View
          if (timer.phase == StudyTimerPhase.breakReminder) ...[
            Center(
              child: Icon(Icons.coffee_outlined, size: 42, color: p.sage),
            ),
            const SizedBox(height: 10),
            Text(
              'Lovely work — time for a gentle break.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.sageTintStrong),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.eco_outlined, size: 19, color: p.sage),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      state.currentBreakSuggestion,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Adjust break length',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: _breakPresets.map((b) {
                final selected = timer.breakMinutes == b;
                return ChoiceChip(
                  label: Text('${b}m break'),
                  selected: selected,
                  onSelected: (_) => state.adjustBreakMinutes(b),
                  selectedColor: p.surface,
                  side: BorderSide(color: selected ? p.sage : p.border),
                  labelStyle: TextStyle(
                    color: selected ? p.sage : p.inkSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  shape: const StadiumBorder(),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: p.sage),
                  onPressed: () {
                    state.startBreakTimer(minutes: timer.breakMinutes);
                    showCalmSnack(
                      context,
                      'Break timer started (${timer.breakMinutes}m). Rest softly.',
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text('Start ${timer.breakMinutes}m break'),
                ),
                OutlinedButton(
                  onPressed: () {
                    state.skipBreak();
                    showCalmSnack(context, 'Break skipped — ready when you are.');
                  },
                  child: const Text('Skip break'),
                ),
                TextButton.icon(
                  onPressed: () {
                    state.startStudyTimer(
                      minutes: state.settings.preferredSessionMinutes,
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: const Text('Start next session'),
                ),
              ],
            ),
          ] else ...[
            // Live Clock Display
            Center(
              child: Semantics(
                liveRegion: timer.phase == StudyTimerPhase.studying ||
                    timer.phase == StudyTimerPhase.onBreak
                    ? false
                    : true,
                label:
                    '$statusLabel, ${formatClock(timer.remainingSeconds)} remaining',
                child: Text(
                  formatClock(timer.remainingSeconds),
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.5,
                    color: timer.phase == StudyTimerPhase.onBreak
                        ? p.sage
                        : p.inkPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 10,
                    color: p.soft,
                    alignment: Alignment.centerLeft,
                    child: AnimatedFractionallySizedBox(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 350),
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: timer.phase == StudyTimerPhase.onBreak
                              ? p.sage
                              : p.blue,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              timer.phase == StudyTimerPhase.onBreak
                  ? state.currentBreakSuggestion
                  : timer.phase == StudyTimerPhase.pausedStudy
                      ? 'Paused gently. Take your time and resume when ready.'
                      : 'Planned break after session: ${timer.breakMinutes}m rest',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),

            // Controls
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (timer.phase == StudyTimerPhase.idle)
                  FilledButton.icon(
                    onPressed: () {
                      state.startStudyTimer();
                      showCalmSnack(
                        context,
                        'Study session started. No rush — steady steps.',
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 19),
                    label: const Text('Start session'),
                  )
                else if (timer.isRunning)
                  FilledButton.icon(
                    onPressed: state.pauseStudyTimer,
                    icon: const Icon(Icons.pause_rounded, size: 19),
                    label: const Text('Pause'),
                  )
                else if (timer.isPaused)
                  FilledButton.icon(
                    onPressed: state.resumeStudyTimer,
                    icon: const Icon(Icons.play_arrow_rounded, size: 19),
                    label: const Text('Resume'),
                  ),
                if (timer.phase == StudyTimerPhase.studying ||
                    timer.phase == StudyTimerPhase.pausedStudy) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      state.endStudyTimer(markTaskComplete: false);
                      showCalmSnack(context, 'Session logged — time for a soft break.');
                    },
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    label: const Text('End session'),
                  ),
                  if (timer.linkedTaskId != null)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: p.sage),
                      onPressed: () {
                        state.endStudyTimer(markTaskComplete: true);
                        showCalmSnack(
                          context,
                          'Completed session & marked “${timer.linkedSubject}” task done.',
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Finish & mark done'),
                    ),
                ],
                if (timer.phase == StudyTimerPhase.onBreak ||
                    timer.phase == StudyTimerPhase.pausedBreak)
                  OutlinedButton(
                    onPressed: () {
                      state.skipBreak();
                      showCalmSnack(context, 'Break ended — ready for your next block.');
                    },
                    child: const Text('End break'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    final sideCard = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Session preferences',
                  style: Theme.of(context).textTheme.titleLarge),
              Text('Default values come from your onboarding setup.',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              Text('Study length',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: p.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _studyPresets.map((mins) {
                  final selected = (timer.totalSeconds ~/ 60) == mins &&
                      timer.phase != StudyTimerPhase.onBreak;
                  return ChoiceChip(
                    label: Text('${mins}m'),
                    selected: selected,
                    onSelected: timer.phase == StudyTimerPhase.idle
                        ? (_) {
                            state.adjustStudyDuration(mins);
                            state.updateSettings(
                              state.settings.copyWith(preferredSessionMinutes: mins),
                            );
                          }
                        : null,
                    selectedColor: p.lavenderTint,
                    side: BorderSide(color: selected ? p.lavender : p.border),
                    labelStyle: TextStyle(
                      color: selected ? p.lavender : p.inkSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text('Break reminder length',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: p.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _breakPresets.map((b) {
                  final selected = timer.breakMinutes == b;
                  return ChoiceChip(
                    label: Text('${b}m'),
                    selected: selected,
                    onSelected: (_) {
                      state.adjustBreakMinutes(b);
                      state.updateSettings(
                        state.settings.copyWith(preferredBreakMinutes: b),
                      );
                    },
                    selectedColor: p.sageTint,
                    side: BorderSide(color: selected ? p.sage : p.border),
                    labelStyle: TextStyle(
                      color: selected ? p.sage : p.inkSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Completed sessions',
                  style: Theme.of(context).textTheme.titleLarge),
              Text('Synced with your Progress page.',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              if (state.studySessionLogs.isEmpty)
                Text(
                  'Your completed study blocks will appear here softly.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                ...state.studySessionLogs.take(4).map(
                      (log) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: p.elevated,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            IconBadge(
                              icon: Icons.check_circle_outline_rounded,
                              tone: log.tone,
                              size: 32,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${log.subject} · ${log.dateLabel}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            NeutralPill(label: '${log.durationMinutes}m'),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ],
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 15, child: mainCard),
          const SizedBox(width: 18),
          Expanded(flex: 10, child: sideCard),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [mainCard, const SizedBox(height: 16), sideCard],
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.badge,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String tone;
  final String badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.elevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TonePill(label: badge, tone: tone),
          ],
        ),
      ),
    );
  }
}
