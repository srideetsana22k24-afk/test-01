import 'package:flutter/material.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import 'calm_widgets.dart';

enum _ScheduleViewMode { day, week }

const _dailyCapOptions = [30, 60, 90, 120, 150, 180];

class CountdownPlannerView extends StatefulWidget {
  const CountdownPlannerView({super.key});

  @override
  State<CountdownPlannerView> createState() => _CountdownPlannerViewState();
}

class _CountdownPlannerViewState extends State<CountdownPlannerView> {
  _ScheduleViewMode _viewMode = _ScheduleViewMode.day;
  String? _selectedDayIso;

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  List<DateTime> _availableDaysFor(UpcomingExam exam) {
    final today = _today();
    final examDateRaw = exam.resolvedDate;
    final examDate = DateTime(examDateRaw.year, examDateRaw.month, examDateRaw.day);
    final diff = examDate.difference(today).inDays;
    final count = diff <= 0 ? 1 : diff;
    return List.generate(count, (i) => today.add(Duration(days: i)));
  }

  static String _shortWeekday(DateTime d) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[d.weekday - 1];
  }

  static String _shortDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}';
  }

  static String _dayHeading(DateTime d, DateTime today) {
    final diff = d.difference(today).inDays;
    if (diff == 0) return 'Today · ${_shortDate(d)}';
    if (diff == 1) return 'Tomorrow · ${_shortDate(d)}';
    return '${_shortWeekday(d)} · ${_shortDate(d)}';
  }

  Future<void> _openMoveSheet(
    BuildContext context, {
    required UpcomingExam exam,
    required CountdownPlan plan,
    required CountdownPlanTask task,
  }) async {
    final state = ExamCalmScope.of(context);
    final today = _today();
    final days = _availableDaysFor(exam);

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
                      child: Text(
                        'Move task to another day',
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Text(
                  '${task.title} (${task.durationMinutes}m) — choose a day with breathing room.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final d = days[idx];
                      final key = CountdownPlanTask.dateKey(d);
                      final isCurrent = key == task.dateIso;
                      final usedOther = plan.tasks
                          .where((t) => t.dateIso == key && t.id != task.id)
                          .fold<int>(0, (sum, t) => sum + t.durationMinutes);
                      final fits = usedOther + task.durationMinutes <= plan.dailyLimitMinutes;

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: isCurrent
                            ? null
                            : () {
                                final ok = state.moveCountdownTaskToDate(
                                  exam.id,
                                  task.id,
                                  d,
                                );
                                setState(() => _selectedDayIso = key);
                                Navigator.of(ctx).pop();
                                showCalmSnack(
                                  context,
                                  ok
                                      ? 'Moved gently to ${_dayHeading(d, today)}.'
                                      : 'Moved to ${_dayHeading(d, today)} (slightly over your ${plan.dailyLimitMinutes}m cap — consider adjusting if tired).',
                                );
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: isCurrent ? p.lavenderTint : p.elevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isCurrent ? p.lavender : p.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _dayHeading(d, today),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: isCurrent ? p.lavender : p.inkPrimary,
                                      ),
                                    ),
                                    Text(
                                      isCurrent
                                          ? 'Currently scheduled here'
                                          : fits
                                              ? '$usedOther / ${plan.dailyLimitMinutes}m used · fits comfortably'
                                              : '$usedOther / ${plan.dailyLimitMinutes}m used · snug fit',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: fits ? p.inkMuted : p.sand,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isCurrent)
                                Icon(Icons.check_rounded, size: 18, color: p.lavender)
                              else
                                Icon(Icons.chevron_right_rounded, color: p.inkMuted),
                            ],
                          ),
                        ),
                      );
                    },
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
    final p = context.calm;

    if (state.exams.isEmpty) {
      return CalmCard(
        color: p.blueTint,
        borderColor: p.blueTintStrong,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('No exam ready for a countdown plan',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Add an exam date and a few topics first, and ExamCalm will spread them gently across your days.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => state.setPlannerTab(PlannerTab.exams),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add an exam'),
            ),
          ],
        ),
      );
    }

    final exam = state.selectedCountdownExam!;
    final plan = state.countdownPlanFor(exam.id);
    final isStale = state.isCountdownPlanStale(exam);
    final today = _today();
    final todayKey = CountdownPlanTask.dateKey(today);
    final days = _availableDaysFor(exam);

    final activeDayIso = (_selectedDayIso != null &&
            days.any((d) => CountdownPlanTask.dateKey(d) == _selectedDayIso))
        ? _selectedDayIso!
        : todayKey;

    final nextTodayTask = plan?.tasks
        .where((t) => t.dateIso == todayKey && !t.completed)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Exam + Daily Study Limit Controls
        CalmCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select exam',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: state.exams.map((e) {
                  final selected = e.id == exam.id;
                  return ChoiceChip(
                    label: Text(
                      state.settings.hideDayCounts
                          ? e.subject
                          : '${e.subject} · ${e.daysAway}d',
                    ),
                    selected: selected,
                    onSelected: (_) {
                      state.selectCountdownExam(e.id);
                      setState(() => _selectedDayIso = todayKey);
                    },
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
              Text('Daily comfort limit',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _dailyCapOptions.map((mins) {
                  final selected = state.settings.dailyStudyMinutes == mins;
                  final label = mins >= 60
                      ? (mins % 60 == 0 ? '${mins ~/ 60}h' : '${mins ~/ 60}h 30m')
                      : '${mins}m';
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) {
                      state.updateSettings(
                        state.settings.copyWith(dailyStudyMinutes: mins),
                      );
                      if (plan != null) {
                        state.generateCountdownPlan(
                          exam.id,
                          dailyLimitMinutes: mins,
                        );
                        showCalmSnack(
                          context,
                          'Updated countdown plan to $label/day.',
                        );
                      }
                    },
                    selectedColor: p.blueTint,
                    side: BorderSide(color: selected ? p.blue : p.border),
                    labelStyle: TextStyle(
                      color: selected ? p.blue : p.inkSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      final generated = state.generateCountdownPlan(
                        exam.id,
                        dailyLimitMinutes: state.settings.dailyStudyMinutes,
                      );
                      setState(() => _selectedDayIso = todayKey);
                      if (generated != null) {
                        showCalmSnack(
                          context,
                          generated.isTight
                              ? 'Plan created — check the gentle adjustment tip.'
                              : 'Calm countdown plan ready for ${exam.subject}.',
                        );
                      }
                    },
                    icon: Icon(
                      plan == null ? Icons.auto_awesome_rounded : Icons.refresh_rounded,
                      size: 17,
                    ),
                    label: Text(plan == null ? 'Generate countdown plan' : 'Regenerate plan'),
                  ),
                  TextButton.icon(
                    onPressed: () => state.setPlannerTab(PlannerTab.exams),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit exam & topics'),
                  ),
                ],
              ),
            ],
          ),
        ),

        if (plan == null) ...[
          const SizedBox(height: 16),
          CalmCard(
            color: p.lavenderTint,
            borderColor: p.lavenderTintStrong,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ready to map out ${exam.subject}?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'We’ll spread ${exam.topics.where((t) => !t.completed).length} remaining ${exam.topics.where((t) => !t.completed).length == 1 ? 'topic' : 'topics'} across ${days.length} ${days.length == 1 ? 'day' : 'days'} '
                  'within ${state.settings.dailyStudyMinutes}m/day — including calm review time before ${exam.dateLabel}.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 16),

          // 2. Out-of-sync gentle banner when exam details changed
          if (isStale) ...[
            CalmCard(
              color: p.sandTint,
              borderColor: p.sandTintStrong,
              padding: const EdgeInsets.all(14),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.info_outline_rounded, size: 19, color: p.sand),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${exam.subject} details changed since this plan was created.',
                          style: TextStyle(fontSize: 13.5, color: p.inkPrimary),
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: p.sand),
                    onPressed: () {
                      state.generateCountdownPlan(
                        exam.id,
                        dailyLimitMinutes: state.settings.dailyStudyMinutes,
                      );
                      showCalmSnack(context, 'Refreshed plan for ${exam.subject}.');
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Update plan'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 3. Kind Tight-Time Explanation & Realistic Adjusted Plan Offer
          if (plan.isTight) ...[
            CalmCard(
              color: plan.isAdjustedPlan ? p.sageTint : p.sandTint,
              borderColor: plan.isAdjustedPlan ? p.sageTintStrong : p.sandTintStrong,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconBadge(
                        icon: plan.isAdjustedPlan
                            ? Icons.eco_outlined
                            : Icons.favorite_border_rounded,
                        tone: plan.isAdjustedPlan ? 'sage' : 'sand',
                        size: 36,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          plan.isAdjustedPlan
                              ? 'Realistic adjusted plan applied'
                              : 'A little snug — let’s adjust kindly',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan.adjustmentNote,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (!plan.isAdjustedPlan) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: p.sage),
                          onPressed: () {
                            state.generateCountdownPlan(
                              exam.id,
                              dailyLimitMinutes: plan.dailyLimitMinutes,
                              adjustedForTightTime: true,
                            );
                            showCalmSnack(
                              context,
                              'Adjusted ${exam.subject} gently to core essentials.',
                            );
                          },
                          icon: const Icon(Icons.tune_rounded, size: 17),
                          label: const Text('Use realistic adjusted plan'),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            final bumped = (plan.dailyLimitMinutes + 30).clamp(30, 180);
                            state.generateCountdownPlan(
                              exam.id,
                              dailyLimitMinutes: bumped,
                            );
                            showCalmSnack(
                              context,
                              'Expanded comfort limit to ${bumped}m/day.',
                            );
                          },
                          child: const Text('Try +30m/day'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 4. Plan Overview Summary
          CalmCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Text(
                      '${plan.examSubject} countdown',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TonePill(
                      label: state.settings.hideDayCounts
                          ? exam.dateLabel
                          : '${days.length} ${days.length == 1 ? 'day' : 'days'} · cap ${plan.dailyLimitMinutes}m/day',
                      tone: exam.tone,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    NeutralPill(label: '${plan.completedTasksCount}/${plan.tasks.length} tasks done'),
                    NeutralPill(label: '${plan.totalScheduledMinutes}m scheduled'),
                    NeutralPill(label: '${plan.totalReviewMinutes}m review included'),
                  ],
                ),
                const SizedBox(height: 10),
                SoftProgressBar(value: plan.completionRatio, tone: exam.tone, height: 8),
                if (!plan.isTight) ...[
                  const SizedBox(height: 8),
                  Text(plan.adjustmentNote, style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 5. Today's Next Task Spotlight
          if (nextTodayTask != null) ...[
            CalmCard(
              color: p.lavenderTint,
              borderColor: p.lavenderTintStrong,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionEyebrow(
                    icon: Icons.wb_sunny_outlined,
                    label: 'Today’s next task',
                    tone: 'lavender',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    nextTodayTask.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nextTodayTask.note,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      TonePill(label: nextTodayTask.subject, tone: nextTodayTask.tone),
                      NeutralPill(label: '${nextTodayTask.durationMinutes} min'),
                      TonePill(
                        label: nextTodayTask.kind == 'review' ? 'Review' : 'Study',
                        tone: nextTodayTask.kind == 'review' ? 'sage' : 'blue',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: p.sage),
                        onPressed: () {
                          state.toggleCountdownTaskCompleted(exam.id, nextTodayTask.id);
                          showCalmSnack(
                            context,
                            'Nice step — “${nextTodayTask.title}” marked done.',
                          );
                        },
                        icon: const Icon(Icons.check_rounded, size: 17),
                        label: const Text('Mark done'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          state.selectTimerTask(
                            taskId: nextTodayTask.id,
                            examId: nextTodayTask.examId,
                            source: 'countdown',
                            subject: nextTodayTask.subject,
                            title: nextTodayTask.title,
                            tone: nextTodayTask.tone,
                            durationMinutes: nextTodayTask.durationMinutes,
                          );
                          state.openCalmTool(CalmToolTab.timer);
                        },
                        icon: const Icon(Icons.timer_outlined, size: 17),
                        label: const Text('Start timer'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 6. Day | Week View Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Schedule', style: Theme.of(context).textTheme.titleLarge),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.soft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ViewToggleChip(
                      label: 'Day',
                      selected: _viewMode == _ScheduleViewMode.day,
                      onTap: () => setState(() => _viewMode = _ScheduleViewMode.day),
                    ),
                    _ViewToggleChip(
                      label: 'Week',
                      selected: _viewMode == _ScheduleViewMode.week,
                      onTap: () => setState(() => _viewMode = _ScheduleViewMode.week),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_viewMode == _ScheduleViewMode.day)
            _buildDayView(context, exam, plan, days, activeDayIso, today)
          else
            _buildWeekView(context, exam, plan, days, today),
        ],
      ],
    );
  }

  Widget _buildDayView(
    BuildContext context,
    UpcomingExam exam,
    CountdownPlan plan,
    List<DateTime> days,
    String activeDayIso,
    DateTime today,
  ) {
    final p = context.calm;
    final activeDate = DateTime.tryParse(activeDayIso) ?? today;
    final dayTasks = plan.tasks.where((t) => t.dateIso == activeDayIso).toList();
    final dayMinutes = plan.minutesScheduledForDate(activeDayIso);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Scrollable horizontal day strip
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final d = days[idx];
              final key = CountdownPlanTask.dateKey(d);
              final selected = key == activeDayIso;
              final count = plan.tasks.where((t) => t.dateIso == key).length;
              final mins = plan.minutesScheduledForDate(key);
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _selectedDayIso = key),
                child: Container(
                  width: 72,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                  decoration: BoxDecoration(
                    color: selected ? p.lavender : p.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? p.lavender : p.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        idx == 0 ? 'Today' : _shortWeekday(d),
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          color: selected ? p.onAccent : p.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${d.day}',
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: selected ? p.onAccent : p.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        count == 0 ? 'Rest' : '${mins}m',
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.15,
                          color: selected
                              ? p.onAccent.withValues(alpha: 0.9)
                              : p.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    _dayHeading(activeDate, today),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  NeutralPill(
                    label: '$dayMinutes / ${plan.dailyLimitMinutes} min',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SoftProgressBar(
                value: plan.dailyLimitMinutes == 0
                    ? 0
                    : (dayMinutes / plan.dailyLimitMinutes).clamp(0.0, 1.0),
                tone: dayMinutes > plan.dailyLimitMinutes ? 'sand' : exam.tone,
                height: 7,
              ),
              const SizedBox(height: 14),
              if (dayTasks.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.sageTint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.sageTintStrong),
                  ),
                  child: Text(
                    'A gentle rest day — nothing scheduled here. Move a task over anytime if it feels lighter.',
                    style: TextStyle(fontSize: 13.5, color: p.inkSecondary),
                  ),
                )
              else
                ...dayTasks.map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PlanTaskTile(
                      task: task,
                      onToggle: () {
                        final done = ExamCalmScope.of(context)
                            .toggleCountdownTaskCompleted(exam.id, task.id);
                        showCalmSnack(
                          context,
                          done
                              ? 'Completed “${task.title}”.'
                              : 'Moved “${task.title}” back to active.',
                        );
                      },
                      onMove: () => _openMoveSheet(
                        context,
                        exam: exam,
                        plan: plan,
                        task: task,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeekView(
    BuildContext context,
    UpcomingExam exam,
    CountdownPlan plan,
    List<DateTime> days,
    DateTime today,
  ) {
    final p = context.calm;
    final weeks = <List<DateTime>>[];
    for (var i = 0; i < days.length; i += 7) {
      final end = (i + 7 > days.length) ? days.length : i + 7;
      weeks.add(days.sublist(i, end));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var w = 0; w < weeks.length; w++) ...[
          CalmCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Week ${w + 1} · ${_shortDate(weeks[w].first)} – ${_shortDate(weeks[w].last)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ...weeks[w].map((d) {
                  final key = CountdownPlanTask.dateKey(d);
                  final dayTasks = plan.tasks.where((t) => t.dateIso == key).toList();
                  final used = plan.minutesScheduledForDate(key);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.elevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              _dayHeading(d, today),
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                            ),
                            Text(
                              used == 0
                                  ? 'Rest day'
                                  : '$used / ${plan.dailyLimitMinutes}m',
                              style: TextStyle(
                                fontSize: 12,
                                color: used > plan.dailyLimitMinutes ? p.sand : p.inkMuted,
                              ),
                            ),
                          ],
                        ),
                        if (dayTasks.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...dayTasks.map(
                            (task) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: _PlanTaskTile(
                                compact: true,
                                task: task,
                                onToggle: () {
                                  ExamCalmScope.of(context)
                                      .toggleCountdownTaskCompleted(exam.id, task.id);
                                },
                                onMove: () => _openMoveSheet(
                                  context,
                                  exam: exam,
                                  plan: plan,
                                  task: task,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ViewToggleChip extends StatelessWidget {
  const _ViewToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Material(
      color: selected ? p.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? p.lavender : p.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanTaskTile extends StatelessWidget {
  const _PlanTaskTile({
    required this.task,
    required this.onToggle,
    required this.onMove,
    this.compact = false,
  });

  final CountdownPlanTask task;
  final VoidCallback onToggle;
  final VoidCallback onMove;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Container(
      padding: EdgeInsets.all(compact ? 10 : 13),
      decoration: BoxDecoration(
        color: task.completed ? p.sageTint : p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: task.completed ? p.sageTintStrong : p.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            checked: task.completed,
            label: task.completed
                ? 'Mark ${task.title} as incomplete'
                : 'Mark ${task.title} as complete',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onToggle,
              child: Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(top: 1),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: task.completed ? p.sage : p.surface,
                  border: Border.all(
                    color: task.completed ? p.sage : p.borderStrong,
                    width: 2,
                  ),
                ),
                child: task.completed
                    ? Icon(Icons.check_rounded, size: 15, color: p.onAccent)
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: compact ? 13.5 : 14.5,
                    fontWeight: FontWeight.w600,
                    color: task.completed ? p.sage : p.inkPrimary,
                    decoration: task.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (!compact && task.note.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(task.note, style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TonePill(
                      label: task.kind == 'review' ? 'Review' : 'Study',
                      tone: task.kind == 'review' ? 'sage' : 'blue',
                    ),
                    NeutralPill(label: '${task.durationMinutes} min'),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: onMove,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Text(
                          'Move day',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: p.lavender,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
