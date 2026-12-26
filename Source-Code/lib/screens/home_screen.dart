import 'package:flutter/material.dart';
import '../data/seed_data.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import '../widgets/calm_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _openCheckInSheet(BuildContext context) async {
    final state = ExamCalmScope.of(context);
    String selectedMood = state.todayMood;
    final noteCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.calm.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final p = ctx.calm;
          final activeMeta = SeedData.moodOptions.firstWhere(
            (m) => m.id == selectedMood,
            orElse: () => SeedData.moodOptions[1],
          );
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(ctx).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Gentle Check-In',
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close check-in',
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    'No right or wrong answer — noticing how you feel helps you pace gently.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: SeedData.moodOptions.map((option) {
                      final selected = option.id == selectedMood;
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: selected,
                        onSelected: (_) => setSheetState(() => selectedMood = option.id),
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
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.sageTint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.sageTintStrong),
                    ),
                    child: Text(
                      activeMeta.supportText,
                      style: TextStyle(fontSize: 13.2, color: p.inkSecondary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Short note to yourself (optional)',
                      hintText: 'e.g., Ready for one calm block after tea.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Later'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: p.sage),
                        onPressed: () {
                          state.setTodayMood(selectedMood, note: noteCtrl.text);
                          Navigator.of(ctx).pop();
                          showCalmSnack(
                            context,
                            'Check-in saved (${activeMeta.label}). Thank you for pausing.',
                          );
                        },
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Save check-in'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openAddExamSheet(BuildContext context) async {
    final state = ExamCalmScope.of(context);
    final subjectCtrl = TextEditingController();
    final topicsCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now().add(const Duration(days: 14));
    String? errorMsg;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.calm.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final p = ctx.calm;
          final dateText =
              '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(ctx).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Add an exam', style: Theme.of(ctx).textTheme.titleLarge),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    'Just the essentials — we’ll keep the pacing light.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: subjectCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Subject *',
                      hintText: 'e.g., Physics',
                      errorText: errorMsg,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: pickedDate,
                        firstDate: DateTime(now.year, now.month, now.day),
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setSheetState(() => pickedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.borderStrong.withValues(alpha: 0.7)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 17, color: p.lavender),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Exam date: $dateText')),
                          Text('Change',
                              style: TextStyle(color: p.lavender, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: topicsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Key topics (comma-separated)',
                      hintText: 'e.g., Waves, Optics, Circuits',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: p.sage),
                        onPressed: () {
                          final sub = subjectCtrl.text.trim();
                          if (sub.isEmpty) {
                            setSheetState(
                              () => errorMsg = 'Please enter a subject name.',
                            );
                            return;
                          }
                          final topics = topicsCtrl.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList();
                          state.addExam(
                            subject: sub,
                            examDate: pickedDate,
                            topics: topics,
                          );
                          Navigator.of(ctx).pop();
                          showCalmSnack(context, 'Added $sub to your dashboard.');
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add exam'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _adaptiveDailyMessage(
    ExamCalmState state,
    UpcomingExam? nextExam,
    int completedToday,
    int totalToday,
  ) {
    final overrideIdx = state.reassuranceIndex;
    if (overrideIdx > 0) {
      return SeedData.dailyReassurances[overrideIdx];
    }
    if (state.todayMood == 'anxious') {
      return 'Tight thoughts do not mean you are unprepared. Slow your exhale first — clarity follows calm.';
    }
    if (state.todayMood == 'tired') {
      return 'Low-energy days still count. One light review and an early rest beat pushing through exhaustion.';
    }
    if (totalToday > 0 && completedToday == totalToday) {
      return 'You finished today’s gentle flow. Close your notes knowing rest is helping memory settle.';
    }
    if (nextExam != null && nextExam.daysAway <= 2) {
      return '${nextExam.subject} is close — keep things light, trust what you already practiced, and protect your sleep.';
    }
    if (nextExam != null && completedToday > 0) {
      return 'Nice steady step toward ${nextExam.subject}. Keep breaks unhurried and celebrate small progress.';
    }
    return SeedData.dailyReassurances[0];
  }

  String _daysRemainingLabel(UpcomingExam exam) {
    if (exam.daysAway <= 0) return 'Exam day — breathe softly';
    if (exam.daysAway == 1) return '1 day away · keep it light';
    return '${exam.daysAway} days remaining';
  }

  String _breakSuggestion(ExamCalmState state, int completedToday, int totalToday) {
    final breakMin = state.settings.preferredBreakMinutes;
    final studyMin = state.settings.preferredSessionMinutes;
    if (completedToday > 0 && completedToday < totalToday) {
      return 'Take a $breakMin min water & shoulder stretch before your next block.';
    }
    if (totalToday > 0 && completedToday == totalToday) {
      return 'Take a full evening unwind — you earned restorative rest today.';
    }
    return 'After a $studyMin min focus block, pause for a $breakMin min eye & breath rest.';
  }

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    final nextExam = state.nextExam;
    final otherExams = state.exams
        .where((e) => e.id != nextExam?.id)
        .toList()
      ..sort((a, b) => a.daysAway.compareTo(b.daysAway));
    final todaySessions = state.sessions.where((s) => s.day == 'Today').toList();
    final completedToday = todaySessions.where((s) => s.completed).length;
    final totalToday = todaySessions.length;
    final completionRatio = totalToday == 0 ? 0.0 : completedToday / totalToday;

    final activeMood = SeedData.moodOptions.firstWhere(
      (m) => m.id == state.todayMood,
      orElse: () => SeedData.moodOptions[1],
    );

    final dailyMessage = _adaptiveDailyMessage(
      state,
      nextExam,
      completedToday,
      totalToday,
    );

    final studentName =
        state.settings.name.trim().isEmpty ? 'friend' : state.settings.name.trim();

    // --- Hero Banner + Primary Actions ---
    final hero = Container(
      padding: EdgeInsets.all(width < 600 ? 18 : 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.elevated, p.blueTint, p.lavenderTint],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              const SectionEyebrow(
                icon: Icons.wb_sunny_outlined,
                label: 'Your calm study space',
              ),
              NeutralPill(
                label:
                    '${state.settings.preferredSessionMinutes}m focus · ${state.settings.preferredBreakMinutes}m break',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Take a soft breath, $studentName.',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 6),
          Text(
            state.settings.greetingNote.isEmpty
                ? 'One gentle focus block moves you forward today.'
                : state.settings.greetingNote,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.inkSecondary),
          ),
          const SizedBox(height: 18),
          // 4 Clear Working Primary Actions
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () {
                  final nextTask = state.todaysNextCountdownTask;
                  if (nextTask != null) {
                    state.selectTimerTask(
                      taskId: nextTask.id,
                      examId: nextTask.examId,
                      source: 'countdown',
                      subject: nextTask.subject,
                      title: nextTask.title,
                      tone: nextTask.tone,
                      durationMinutes: nextTask.durationMinutes,
                    );
                  } else {
                    final nextSession = todaySessions.where((s) => !s.completed).firstOrNull;
                    if (nextSession != null) {
                      state.selectTimerTask(
                        taskId: nextSession.id,
                        source: 'routine',
                        subject: nextSession.subject,
                        title: nextSession.title,
                        tone: nextSession.tone,
                        durationMinutes: nextSession.durationMinutes,
                      );
                    }
                  }
                  state.openCalmTool(CalmToolTab.timer);
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 19),
                label: const Text('Start studying'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: p.sage,
                  foregroundColor: p.onAccent,
                ),
                onPressed: () => state.openCalmTool(CalmToolTab.breathing),
                icon: const Icon(Icons.air_rounded, size: 18),
                label: const Text('I’m feeling anxious'),
              ),
              OutlinedButton.icon(
                onPressed: () => state.navigate(NavSection.planner),
                icon: const Icon(Icons.event_note_rounded, size: 17),
                label: const Text('View my plan'),
              ),
              OutlinedButton.icon(
                onPressed: () => _openCheckInSheet(context),
                icon: const Icon(Icons.favorite_border_rounded, size: 17),
                label: const Text('Check in'),
              ),
            ],
          ),
        ],
      ),
    );

    // --- Next Exam Spotlight OR Helpful Empty State ---
    final nextExamCard = nextExam == null
        ? CalmCard(
            color: p.blueTint,
            borderColor: p.blueTintStrong,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconBadge(icon: Icons.calendar_today_rounded, tone: 'blue'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No exam added yet',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            'Start gently whenever you are ready.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Add one upcoming exam to see your calm countdown, topic completion, and tailored starter sessions right here.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _openAddExamSheet(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add your first exam'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => state.openCalmTool(CalmToolTab.breathing),
                      icon: const Icon(Icons.air_rounded, size: 17),
                      label: const Text('Try calm breathing'),
                    ),
                  ],
                ),
              ],
            ),
          )
        : CalmCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    const SectionEyebrow(
                      icon: Icons.flag_outlined,
                      label: 'Next exam',
                      tone: 'lavender',
                    ),
                    if (!state.settings.hideDayCounts)
                      TonePill(
                        label: _daysRemainingLabel(nextExam),
                        tone: nextExam.tone,
                      )
                    else
                      TonePill(label: nextExam.dateLabel, tone: nextExam.tone),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  nextExam.subject,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  nextExam.topicSummary,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Scheduled for ${nextExam.dateLabel}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(
                      nextExam.topics.isNotEmpty
                          ? 'Exam topic completion'
                          : 'Topic completion (today’s flow)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.inkPrimary,
                      ),
                    ),
                    Text(
                      nextExam.topics.isNotEmpty
                          ? '${nextExam.completedTopicsCount} of ${nextExam.totalTopicsCount} · ${nextExam.effectiveComfortPercent}%'
                          : '$completedToday of $totalToday · ${(completionRatio * 100).round()}%',
                      style: TextStyle(fontSize: 12.5, color: p.inkMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SoftProgressBar(
                  value: nextExam.topics.isNotEmpty
                      ? nextExam.topicCompletionRatio
                      : completionRatio,
                  tone: nextExam.tone,
                  height: 10,
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Subject comfort: ${nextExam.effectiveComfortPercent}% · ${nextExam.effectiveComfortLabel}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: () => state.openPlannerTab(PlannerTab.exams),
                      child: const Text('Manage exams'),
                    ),
                  ],
                ),
              ],
            ),
          );

    // --- Next Suggested Break ---
    final suggestedBreakCard = CalmCard(
      color: p.sageTint,
      borderColor: p.sageTintStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(icon: Icons.coffee_outlined, tone: 'sage'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next suggested break',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      'Rest helps your memory settle.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _breakSuggestion(state, completedToday, totalToday),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: p.sage),
                onPressed: () => state.openCalmTool(CalmToolTab.breathing),
                icon: const Icon(Icons.air_rounded, size: 17),
                label: Text('Take ${state.settings.preferredBreakMinutes}m calm break'),
              ),
              OutlinedButton.icon(
                onPressed: () => state.openCalmTool(CalmToolTab.grounding),
                icon: const Icon(Icons.eco_outlined, size: 17),
                label: const Text('Quick grounding'),
              ),
            ],
          ),
        ],
      ),
    );

    // --- Today's Revision Tasks ---
    final tasksCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(icon: Icons.menu_book_rounded, tone: 'blue'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today’s revision tasks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '$completedToday of $totalToday complete · tap circles gently.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => state.navigate(NavSection.planner),
                child: const Text('View my plan'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (todaySessions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: p.elevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your day looks wonderfully open.',
                    style: TextStyle(fontWeight: FontWeight.w600, color: p.inkPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add a light revision block whenever you feel ready.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => state.navigate(NavSection.planner),
                    child: const Text('Open Planner'),
                  ),
                ],
              ),
            )
          else
            ...todaySessions.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SessionPreviewCard(
                  session: s,
                  onToggle: () {
                    final done = state.toggleSession(s.id);
                    showCalmSnack(
                      context,
                      done
                          ? 'Lovely — “${s.subject}” block marked complete.'
                          : 'No rush — “${s.subject}” moved back to active.',
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );

    // --- Reassuring Daily Message + Current Check-in Snapshot ---
    final reassuranceCard = CalmCard(
      color: p.lavenderTint,
      borderColor: p.lavenderTintStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_outlined, size: 18, color: p.lavender),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'A reassuring daily note',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: p.lavender,
                  ),
                ),
              ),
              TonePill(label: activeMood.label, tone: activeMood.tone),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '“$dailyMessage”',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: state.nextReassurance,
                child: const Text('Read another note'),
              ),
              TextButton(
                onPressed: () => _openCheckInSheet(context),
                child: const Text('Update check-in'),
              ),
            ],
          ),
        ],
      ),
    );

    // --- Quick Calm Shortcuts ---
    final calmToolsCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(icon: Icons.spa_outlined, tone: 'sage'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quick calm tools',
                        style: Theme.of(context).textTheme.titleLarge),
                    Text('Step away for a quiet minute anytime.',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _QuickToolTile(
            icon: Icons.air_rounded,
            tone: 'blue',
            title: 'Guided Breathing',
            subtitle: 'Box breathing & 4–7–8 unwind',
            onTap: () => state.openCalmTool(CalmToolTab.breathing),
          ),
          const SizedBox(height: 8),
          _QuickToolTile(
            icon: Icons.eco_outlined,
            tone: 'sage',
            title: '5–4–3–2–1 Grounding',
            subtitle: 'Come back to the present desk',
            onTap: () => state.openCalmTool(CalmToolTab.grounding),
          ),
          const SizedBox(height: 8),
          _QuickToolTile(
            icon: Icons.timer_outlined,
            tone: 'lavender',
            title: 'Soft Focus Timer',
            subtitle: 'Starts at your ${state.settings.preferredSessionMinutes}m rhythm',
            onTap: () => state.openCalmTool(CalmToolTab.timer),
          ),
        ],
      ),
    );

    // --- Other Upcoming Exams ---
    final upcomingListCard = otherExams.isEmpty
        ? const SizedBox.shrink()
        : CalmCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Upcoming horizon',
                              style: Theme.of(context).textTheme.titleLarge),
                          Text('Other exams on your calm schedule.',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => state.openPlannerTab(PlannerTab.exams),
                      child: const Text('Manage'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...otherExams.map(
                  (exam) => Container(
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
                            TonePill(label: exam.subject, tone: exam.tone),
                            Text(
                              state.settings.hideDayCounts
                                  ? exam.dateLabel
                                  : '${exam.dateLabel} · in ${exam.daysAway}d',
                              style: TextStyle(fontSize: 12, color: p.inkMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(exam.topicSummary,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.8)),
                        const SizedBox(height: 6),
                        SoftProgressBar(
                            value: exam.topicCompletionRatio, tone: exam.tone, height: 7),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );

    final nextCountdownTask = state.todaysNextCountdownTask;
    final nextSessionFallback = nextCountdownTask == null
        ? todaySessions.where((s) => !s.completed).firstOrNull
        : null;

    final Widget? nextTaskCard = (nextCountdownTask == null && nextSessionFallback == null)
        ? null
        : CalmCard(
            color: p.elevated,
            borderColor: p.lavenderTintStrong,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    const SectionEyebrow(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Today’s next task',
                      tone: 'lavender',
                    ),
                    if (nextCountdownTask != null)
                      TonePill(
                        label: nextCountdownTask.kind == 'review'
                            ? 'Countdown · Review'
                            : 'Countdown · Study',
                        tone: nextCountdownTask.kind == 'review' ? 'sage' : 'blue',
                      )
                    else
                      NeutralPill(label: nextSessionFallback!.timeSlot),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  nextCountdownTask?.title ?? nextSessionFallback!.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  nextCountdownTask?.note ?? nextSessionFallback!.note,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TonePill(
                      label: nextCountdownTask?.subject ?? nextSessionFallback!.subject,
                      tone: nextCountdownTask?.tone ?? nextSessionFallback!.tone,
                    ),
                    NeutralPill(
                      label:
                          '${nextCountdownTask?.durationMinutes ?? nextSessionFallback!.durationMinutes} min',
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
                        if (nextCountdownTask != null) {
                          state.toggleCountdownTaskCompleted(
                            nextCountdownTask.examId,
                            nextCountdownTask.id,
                          );
                          showCalmSnack(
                            context,
                            'Nice step — “${nextCountdownTask.title}” marked complete.',
                          );
                        } else if (nextSessionFallback != null) {
                          state.toggleSession(nextSessionFallback.id);
                          showCalmSnack(
                            context,
                            'Lovely — “${nextSessionFallback.subject}” marked complete.',
                          );
                        }
                      },
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('Mark done'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => state.openPlannerTab(PlannerTab.countdown),
                      icon: const Icon(Icons.calendar_today_rounded, size: 16),
                      label: const Text('Countdown plan'),
                    ),
                  ],
                ),
              ],
            ),
          );

    final mainCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        nextExamCard,
        if (nextTaskCard != null) ...[
          const SizedBox(height: 18),
          nextTaskCard,
        ],
        const SizedBox(height: 18),
        tasksCard,
        if (otherExams.isNotEmpty) ...[
          const SizedBox(height: 18),
          upcomingListCard,
        ],
      ],
    );

    final sideCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        suggestedBreakCard,
        const SizedBox(height: 18),
        reassuranceCard,
        const SizedBox(height: 18),
        calmToolsCard,
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        hero,
        const SizedBox(height: 20),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 15, child: mainCol),
              const SizedBox(width: 20),
              Expanded(flex: 10, child: sideCol),
            ],
          )
        else ...[
          nextExamCard,
          if (nextTaskCard != null) ...[
            const SizedBox(height: 16),
            nextTaskCard,
          ],
          const SizedBox(height: 16),
          suggestedBreakCard,
          const SizedBox(height: 16),
          tasksCard,
          const SizedBox(height: 16),
          reassuranceCard,
          if (otherExams.isNotEmpty) ...[
            const SizedBox(height: 16),
            upcomingListCard,
          ],
          const SizedBox(height: 16),
          calmToolsCard,
        ],
      ],
    );
  }
}

class _SessionPreviewCard extends StatelessWidget {
  const _SessionPreviewCard({
    required this.session,
    required this.onToggle,
  });

  final RevisionSession session;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: session.completed ? p.sageTint : p.elevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: session.completed ? p.sageTintStrong : p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            checked: session.completed,
            label: session.title,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onToggle,
              child: Container(
                width: 26,
                height: 26,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: session.completed ? p.sage : p.surface,
                  border: Border.all(
                    color: session.completed ? p.sage : p.borderStrong,
                    width: 2,
                  ),
                ),
                child: session.completed
                    ? Icon(Icons.check_rounded, size: 16, color: p.onAccent)
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: session.completed ? p.sage : p.inkPrimary,
                    decoration: session.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(session.note, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TonePill(label: session.subject, tone: session.tone),
                    NeutralPill(label: session.energy),
                    Text(
                      '${session.timeSlot} · ${session.durationMinutes} min',
                      style: TextStyle(fontSize: 11.5, color: p.inkMuted),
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

class _QuickToolTile extends StatelessWidget {
  const _QuickToolTile({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String tone;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Material(
      color: p.elevated,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              IconBadge(icon: icon, tone: tone, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(subtitle,
                        style: TextStyle(fontSize: 12, color: p.inkMuted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
