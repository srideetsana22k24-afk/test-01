import 'package:flutter/material.dart';
import '../data/seed_data.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import 'calm_widgets.dart';

class ExamsManagerView extends StatelessWidget {
  const ExamsManagerView({super.key});

  static String _formatDate(DateTime d) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  Future<void> _openExamSheet(BuildContext context, {UpcomingExam? existing}) async {
    final state = ExamCalmScope.of(context);
    final subjectCtrl = TextEditingController(text: existing?.subject ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final topicsCtrl = TextEditingController();
    DateTime selectedDate =
        existing?.resolvedDate ?? DateTime.now().add(const Duration(days: 14));
    String? subjectError;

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
                          existing == null ? 'Add an exam' : 'Edit exam details',
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close form',
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    existing == null
                        ? 'Keep it simple — you can add or reorder topics anytime.'
                        : 'Changes sync across your Home dashboard and Planner.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: subjectCtrl,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) {
                      if (subjectError != null) {
                        setSheetState(() => subjectError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Subject name *',
                      hintText: 'e.g., Physics',
                      errorText: subjectError,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: SeedData.subjectTones.keys.map((sub) {
                      final active =
                          subjectCtrl.text.trim().toLowerCase() == sub.toLowerCase();
                      return ChoiceChip(
                        label: Text(sub),
                        selected: active,
                        onSelected: (_) => setSheetState(() {
                          subjectCtrl.text = sub;
                          subjectError = null;
                        }),
                        selectedColor: p.lavenderTint,
                        side: BorderSide(color: active ? p.lavender : p.border),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: active ? p.lavender : p.inkSecondary,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        ),
                        shape: const StadiumBorder(),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Exam date *',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: p.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      final init = selectedDate.isBefore(today) ? today : selectedDate;
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: init,
                        firstDate: today,
                        lastDate: today.add(const Duration(days: 365)),
                        helpText: 'Select exam date',
                      );
                      if (picked != null) {
                        setSheetState(() => selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: p.borderStrong.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 17, color: p.lavender),
                          const SizedBox(width: 10),
                          Expanded(child: Text(_formatDate(selectedDate))),
                          Text(
                            'Change',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: p.lavender,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'e.g., Formula sheet allowed, focus on diagrams first.',
                    ),
                  ),
                  if (existing == null) ...[
                    const SizedBox(height: 14),
                    TextField(
                      controller: topicsCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Starting topics (optional, comma-separated)',
                        hintText: 'e.g., Optics, Waves, Circuits',
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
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
                              () => subjectError =
                                  'Please enter a subject name to continue.',
                            );
                            return;
                          }
                          if (existing == null) {
                            final topics = topicsCtrl.text
                                .split(',')
                                .map((t) => t.trim())
                                .where((t) => t.isNotEmpty)
                                .toList();
                            state.addExam(
                              subject: sub,
                              examDate: selectedDate,
                              notes: notesCtrl.text,
                              topics: topics,
                            );
                            Navigator.of(ctx).pop();
                            showCalmSnack(context, 'Added $sub to your exams.');
                          } else {
                            state.updateExam(
                              id: existing.id,
                              subject: sub,
                              examDate: selectedDate,
                              notes: notesCtrl.text,
                            );
                            Navigator.of(ctx).pop();
                            showCalmSnack(context, 'Updated $sub details.');
                          }
                        },
                        icon: Icon(
                          existing == null ? Icons.add_rounded : Icons.check_rounded,
                          size: 18,
                        ),
                        label: Text(existing == null ? 'Add exam' : 'Save changes'),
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

  Future<void> _openTopicSheet(
    BuildContext context, {
    required UpcomingExam exam,
    ExamTopic? existing,
  }) async {
    final state = ExamCalmScope.of(context);
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    String effortLabel = existing?.effortLabel ?? 'Steady';
    int effortMinutes = existing?.effortMinutes ?? 25;
    bool completed = existing?.completed ?? false;
    String? titleError;

    const effortPresets = [
      ('Light', 20),
      ('Steady', 30),
      ('Deep', 45),
    ];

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
                          existing == null
                              ? 'Add topic · ${exam.subject}'
                              : 'Edit topic · ${exam.subject}',
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close topic form',
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) {
                      if (titleError != null) {
                        setSheetState(() => titleError = null);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Topic title *',
                      hintText: 'e.g., Cell division summary',
                      errorText: titleError,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Estimated effort',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: p.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: effortPresets.map((preset) {
                      final (label, mins) = preset;
                      final selected = effortLabel == label;
                      return ChoiceChip(
                        label: Text('$label · ${mins}m'),
                        selected: selected,
                        onSelected: (_) => setSheetState(() {
                          effortLabel = label;
                          effortMinutes = mins;
                        }),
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
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: const [15, 20, 25, 30, 35, 45, 60].contains(effortMinutes)
                        ? effortMinutes
                        : 25,
                    decoration: const InputDecoration(labelText: 'Minutes'),
                    items: const [15, 20, 25, 30, 35, 45, 60]
                        .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => effortMinutes = v);
                    },
                  ),
                  if (existing != null) ...[
                    const SizedBox(height: 8),
                    Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Completed',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                        subtitle: const Text('Updates your subject comfort across Home & Progress.'),
                        value: completed,
                        onChanged: (v) => setSheetState(() => completed = v),
                      ),
                    ),
                  ],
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
                          final title = titleCtrl.text.trim();
                          if (title.isEmpty) {
                            setSheetState(
                              () => titleError = 'Please enter a short topic title.',
                            );
                            return;
                          }
                          if (existing == null) {
                            state.addTopicToExam(
                              exam.id,
                              title: title,
                              effortMinutes: effortMinutes,
                              effortLabel: effortLabel,
                            );
                            Navigator.of(ctx).pop();
                            showCalmSnack(context, 'Added topic “$title”.');
                          } else {
                            state.updateTopicInExam(
                              exam.id,
                              topicId: existing.id,
                              title: title,
                              effortMinutes: effortMinutes,
                              effortLabel: effortLabel,
                              completed: completed,
                            );
                            Navigator.of(ctx).pop();
                            showCalmSnack(context, 'Updated topic “$title”.');
                          }
                        },
                        icon: Icon(
                          existing == null ? Icons.add_rounded : Icons.check_rounded,
                          size: 18,
                        ),
                        label: Text(existing == null ? 'Add topic' : 'Save topic'),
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

  Future<void> _confirmDeleteExam(BuildContext context, UpcomingExam exam) async {
    final state = ExamCalmScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${exam.subject}?'),
        content: const Text(
          'This removes the exam, its topics, and any linked revision blocks in your Planner. You can always add it again later.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep exam'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.calm.sand,
              foregroundColor: ctx.calm.onAccent,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      state.deleteExam(exam.id);
      showCalmSnack(context, 'Removed ${exam.subject}.');
    }
  }

  Future<void> _confirmDeleteTopic(
    BuildContext context,
    UpcomingExam exam,
    ExamTopic topic,
  ) async {
    final state = ExamCalmScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove this topic?'),
        content: Text(
          'Remove “${topic.title}” from ${exam.subject}? Keeping lists light is always okay.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep topic'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.calm.sand,
              foregroundColor: ctx.calm.onAccent,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      state.deleteTopicFromExam(exam.id, topic.id);
      showCalmSnack(context, 'Removed topic “${topic.title}”.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;

    final sortedExams = List<UpcomingExam>.of(state.exams)
      ..sort((a, b) => a.daysAway.compareTo(b.daysAway));

    final totalTopics =
        sortedExams.fold<int>(0, (sum, e) => sum + e.totalTopicsCount);
    final doneTopics =
        sortedExams.fold<int>(0, (sum, e) => sum + e.completedTopicsCount);
    final remainingMinutes =
        sortedExams.fold<int>(0, (sum, e) => sum + e.remainingEffortMinutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Exams & Revision Topics',
                    style: Theme.of(context).textTheme.titleLarge),
                Text(
                  'Organize subjects, calm notes, and manageable topics — synced everywhere.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () => _openExamSheet(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add exam'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Summary cards
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 600;
            final items = [
              CalmCard(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Exams tracked', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text('${sortedExams.length}',
                        style: Theme.of(context).textTheme.headlineMedium),
                  ],
                ),
              ),
              CalmCard(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Topics completed', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text('$doneTopics / $totalTopics',
                        style: Theme.of(context).textTheme.headlineMedium),
                  ],
                ),
              ),
              CalmCard(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Remaining effort', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      remainingMinutes >= 60
                          ? '${(remainingMinutes / 60).toStringAsFixed(1)}h'
                          : '${remainingMinutes}m',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ];
            if (compact) {
              return Column(
                children: [
                  Row(children: [Expanded(child: items[0]), const SizedBox(width: 10), Expanded(child: items[1])]),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: items[2]),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: items[0]),
                const SizedBox(width: 12),
                Expanded(child: items[1]),
                const SizedBox(width: 12),
                Expanded(child: items[2]),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        if (sortedExams.isEmpty)
          CalmCard(
            color: p.blueTint,
            borderColor: p.blueTintStrong,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No exams added yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Add your first subject, exam date, and a couple of light topics to get started calmly.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _openExamSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add your first exam'),
                ),
              ],
            ),
          )
        else
          ...sortedExams.map(
            (exam) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: CalmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Exam Header
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            TonePill(label: exam.subject, tone: exam.tone),
                            Text(
                              state.settings.hideDayCounts
                                  ? exam.dateLabel
                                  : '${exam.dateLabel} · in ${exam.daysAway}d',
                              style: TextStyle(fontSize: 12.5, color: p.inkMuted, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              tooltip: 'Edit ${exam.subject}',
                              onPressed: () => _openExamSheet(context, existing: exam),
                              icon: Icon(Icons.edit_outlined, size: 19, color: p.inkSecondary),
                            ),
                            IconButton(
                              tooltip: 'Remove ${exam.subject}',
                              onPressed: () => _confirmDeleteExam(context, exam),
                              icon: Icon(Icons.delete_outline_rounded, size: 19, color: p.inkMuted),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (exam.notes.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: p.soft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          exam.notes,
                          style: TextStyle(fontSize: 13, color: p.inkSecondary),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(
                          '${exam.completedTopicsCount} of ${exam.totalTopicsCount} topics complete',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: p.inkPrimary,
                          ),
                        ),
                        Text(
                          exam.effectiveComfortLabel,
                          style: TextStyle(fontSize: 12, color: p.inkMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    SoftProgressBar(value: exam.topicCompletionRatio, tone: exam.tone, height: 8),
                    const SizedBox(height: 14),
                    // Topics section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Topics',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: p.inkPrimary,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _openTopicSheet(context, exam: exam),
                          icon: const Icon(Icons.add_rounded, size: 17),
                          label: const Text('Add topic'),
                        ),
                      ],
                    ),
                    if (exam.topics.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.elevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          'No topics yet. Add one small topic so revision feels clear and doable.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      )
                    else
                      ...exam.topics.map(
                        (topic) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: topic.completed ? p.sageTint : p.elevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: topic.completed ? p.sageTintStrong : p.border,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                button: true,
                                checked: topic.completed,
                                label: topic.completed
                                    ? 'Mark ${topic.title} as incomplete'
                                    : 'Mark ${topic.title} as complete',
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    final done =
                                        state.toggleTopicCompleted(exam.id, topic.id);
                                    showCalmSnack(
                                      context,
                                      done
                                          ? 'Topic “${topic.title}” marked complete.'
                                          : 'Topic moved back to active.',
                                    );
                                  },
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    margin: const EdgeInsets.only(top: 2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: topic.completed ? p.sage : p.surface,
                                      border: Border.all(
                                        color: topic.completed ? p.sage : p.borderStrong,
                                        width: 2,
                                      ),
                                    ),
                                    child: topic.completed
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
                                      topic.title,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: topic.completed ? p.sage : p.inkPrimary,
                                        decoration: topic.completed
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        NeutralPill(
                                          label: '${topic.effortLabel} · ${topic.effortMinutes}m',
                                        ),
                                        InkWell(
                                          borderRadius: BorderRadius.circular(999),
                                          onTap: () {
                                            state.scheduleTopicInPlanner(exam, topic);
                                            showCalmSnack(
                                              context,
                                              'Added “${topic.title}” to Today’s Planner.',
                                            );
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            child: Text(
                                              '+ Plan today',
                                              style: TextStyle(
                                                fontSize: 11.5,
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
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Edit ${topic.title}',
                                    onPressed: () => _openTopicSheet(
                                      context,
                                      exam: exam,
                                      existing: topic,
                                    ),
                                    icon: Icon(Icons.edit_outlined,
                                        size: 17, color: p.inkSecondary),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Remove ${topic.title}',
                                    onPressed: () =>
                                        _confirmDeleteTopic(context, exam, topic),
                                    icon: Icon(Icons.delete_outline_rounded,
                                        size: 17, color: p.inkMuted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
