import 'package:flutter/material.dart';
import '../data/seed_data.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import '../widgets/calm_widgets.dart';
import '../widgets/countdown_planner_view.dart';
import '../widgets/exams_manager_view.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  String _dayFilter = 'All';
  String _subjectFilter = 'All';

  static const _dayOptions = ['All', 'Today', 'Tomorrow', 'This Week'];

  Future<void> _openAddSheet(BuildContext context) async {
    final state = ExamCalmScope.of(context);
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '04:00 PM');
    final noteCtrl = TextEditingController();
    String subject = 'Biology';
    String day = 'Today';
    int minutes = 25;
    String energy = 'Light';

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
                      Text('Add a gentle revision block',
                          style: Theme.of(ctx).textTheme.titleLarge),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text('Short 20–35 minute sessions keep memory fresh.',
                      style: Theme.of(ctx).textTheme.bodySmall),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'What would you like to revisit?',
                      hintText: 'e.g., Skim Chapter 3 summary notes',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: subject,
                          decoration: const InputDecoration(labelText: 'Subject'),
                          items: SeedData.subjectTones.keys
                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (v) => setSheetState(() => subject = v ?? 'Biology'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: day,
                          decoration: const InputDecoration(labelText: 'Day'),
                          items: const ['Today', 'Tomorrow', 'This Week']
                              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                              .toList(),
                          onChanged: (v) => setSheetState(() => day = v ?? 'Today'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: timeCtrl,
                          decoration: const InputDecoration(labelText: 'Preferred time'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: minutes,
                          decoration: const InputDecoration(labelText: 'Minutes'),
                          items: const [15, 20, 25, 35, 45]
                              .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                              .toList(),
                          onChanged: (v) => setSheetState(() => minutes = v ?? 25),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: energy,
                    decoration: const InputDecoration(labelText: 'Energy level'),
                    items: const ['Light', 'Steady', 'Deep Focus']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setSheetState(() => energy = v ?? 'Light'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Kind note to yourself (optional)',
                      hintText: 'Focus on understanding the main idea, not perfection.',
                    ),
                  ),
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
                          final text = titleCtrl.text.trim();
                          if (text.isEmpty) return;
                          state.addSession(
                            title: text,
                            subject: subject,
                            day: day,
                            timeSlot: timeCtrl.text.trim(),
                            durationMinutes: minutes,
                            energy: energy,
                            note: noteCtrl.text.trim(),
                          );
                          Navigator.of(ctx).pop();
                          showCalmSnack(context, 'Added “$subject” to $day.');
                        },
                        icon: const Icon(Icons.add_task_rounded, size: 18),
                        label: const Text('Save block'),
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

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;

    final subjects = <String>[
      'All',
      ...{
        for (final s in state.sessions) s.subject,
        for (final e in state.exams) e.subject,
      },
    ];

    final filtered = state.sessions.where((s) {
      final matchDay = _dayFilter == 'All' || s.day == _dayFilter;
      final matchSub = _subjectFilter == 'All' || s.subject == _subjectFilter;
      return matchDay && matchSub;
    }).toList();

    final completedCount = filtered.where((s) => s.completed).length;
    final totalMinutes = filtered.fold<int>(0, (sum, s) => sum + s.durationMinutes);
    final activeTab = state.activePlannerTab;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          runSpacing: 12,
          spacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionEyebrow(
                  icon: Icons.event_note_rounded,
                  label: 'Flexible routine planner',
                ),
                const SizedBox(height: 10),
                Text('Calm Revision Planner',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Keep blocks light and realistic. Move any session to tomorrow — no guilt, no red warnings.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            if (activeTab == PlannerTab.routine)
              FilledButton.icon(
                onPressed: () => _openAddSheet(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add calm block'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        // Segmented toggle: Routine | Countdown | Exams
        Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: p.soft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: p.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PlannerModePill(
                    icon: Icons.event_note_rounded,
                    label: 'Routine',
                    selected: activeTab == PlannerTab.routine,
                    onTap: () => state.setPlannerTab(PlannerTab.routine),
                  ),
                  _PlannerModePill(
                    icon: Icons.auto_awesome_rounded,
                    label: 'Countdown',
                    selected: activeTab == PlannerTab.countdown,
                    onTap: () => state.setPlannerTab(PlannerTab.countdown),
                  ),
                  _PlannerModePill(
                    icon: Icons.school_outlined,
                    label: 'Exams',
                    selected: activeTab == PlannerTab.exams,
                    onTap: () => state.setPlannerTab(PlannerTab.exams),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (activeTab == PlannerTab.countdown)
          const CountdownPlannerView()
        else if (activeTab == PlannerTab.exams)
          const ExamsManagerView()
        else ...[
        // Summary strip
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 680;
            final cards = [
              CalmCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Visible blocks', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text('$completedCount / ${filtered.length}',
                        style: Theme.of(context).textTheme.headlineMedium),
                    Text('At your own pace', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              CalmCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Planned time', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text('$totalMinutes min',
                        style: Theme.of(context).textTheme.headlineMedium),
                    Text(
                      'Comfort cap: ~${state.settings.studyPace.targetMinutes} min/day',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              CalmCard(
                color: p.sageTint,
                borderColor: p.sageTintStrong,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gentle reminder', style: TextStyle(fontSize: 12, color: p.sage, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(
                      'Leave breathing room between blocks.',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: p.inkPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text('A 5–10 min stretch keeps focus steady.',
                        style: TextStyle(fontSize: 12, color: p.inkSecondary)),
                  ],
                ),
              ),
            ];

            if (compact) {
              return Column(
                children: [
                  Row(children: [Expanded(child: cards[0]), const SizedBox(width: 10), Expanded(child: cards[1])]),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: cards[2]),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 12),
                Expanded(child: cards[1]),
                const SizedBox(width: 12),
                Expanded(child: cards[2]),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        // Filters
        CalmCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Day', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _dayOptions.map((d) {
                  final selected = _dayFilter == d;
                  return ChoiceChip(
                    label: Text(d),
                    selected: selected,
                    onSelected: (_) => setState(() => _dayFilter = d),
                    selectedColor: p.lavenderTint,
                    labelStyle: TextStyle(
                      color: selected ? p.lavender : p.inkSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    side: BorderSide(color: selected ? p.lavender : p.border),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text('Subject', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.inkMuted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: subjects.map((sub) {
                  final selected = _subjectFilter == sub;
                  return ChoiceChip(
                    label: Text(sub),
                    selected: selected,
                    onSelected: (_) => setState(() => _subjectFilter = sub),
                    selectedColor: p.lavenderTint,
                    labelStyle: TextStyle(
                      color: selected ? p.lavender : p.inkSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    side: BorderSide(color: selected ? p.lavender : p.border),
                    shape: const StadiumBorder(),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // List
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
                    _dayFilter == 'All' ? 'All planned blocks' : '$_dayFilter’s blocks',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text('${filtered.length} blocks', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: p.elevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.border),
                  ),
                  child: const Text(
                    'No blocks match this filter yet. Try choosing another day or adding a light session.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...filtered.map(
                  (s) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: s.completed ? p.sageTint : p.elevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: s.completed ? p.sageTintStrong : p.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () {
                                final done = state.toggleSession(s.id);
                                showCalmSnack(
                                  context,
                                  done
                                      ? 'Completed “${s.subject}”.'
                                      : 'Moved “${s.subject}” back to active.',
                                );
                              },
                              child: Container(
                                width: 26,
                                height: 26,
                                margin: const EdgeInsets.only(top: 2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: s.completed ? p.sage : p.surface,
                                  border: Border.all(
                                    color: s.completed ? p.sage : p.borderStrong,
                                    width: 2,
                                  ),
                                ),
                                child: s.completed
                                    ? Icon(Icons.check_rounded, size: 16, color: p.onAccent)
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.title,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: s.completed ? p.sage : p.inkPrimary,
                                      decoration: s.completed ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(s.note, style: Theme.of(context).textTheme.bodySmall),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      TonePill(label: s.subject, tone: s.tone),
                                      NeutralPill(label: s.day),
                                      TonePill(label: s.energy, tone: 'blue'),
                                      Text(
                                        '${s.timeSlot} · ${s.durationMinutes} min',
                                        style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (s.day == 'Today' && !s.completed)
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                                ),
                                onPressed: () {
                                  state.moveSessionToDay(s.id, 'Tomorrow');
                                  showCalmSnack(context, 'Moved gently to Tomorrow. Rest counts too.');
                                },
                                child: const Text('Move to tomorrow'),
                              )
                            else if (s.day != 'Today')
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                                ),
                                onPressed: () {
                                  state.moveSessionToDay(s.id, 'Today');
                                  showCalmSnack(context, 'Brought gently into Today.');
                                },
                                child: const Text('Bring to today'),
                              ),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: 'Remove block',
                              onPressed: () {
                                state.deleteSession(s.id);
                                showCalmSnack(context, 'Session removed — keeping your plan spacious.');
                              },
                              icon: Icon(Icons.delete_outline_rounded, size: 19, color: p.inkMuted),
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
        ],
      ],
    );
  }
}

class _PlannerModePill extends StatelessWidget {
  const _PlannerModePill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? p.lavender : p.inkSecondary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? p.lavender : p.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
