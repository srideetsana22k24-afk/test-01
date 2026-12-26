import 'package:flutter/material.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import '../widgets/calm_widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    final totalStudy =
        state.weeklyRhythm.fold<int>(0, (sum, d) => sum + d.studyMinutes);
    final totalCalm =
        state.weeklyRhythm.fold<int>(0, (sum, d) => sum + d.calmMinutes);
    final completedRoutineTasks =
        state.sessions.where((s) => s.completed).length;
    final completedTopics =
        state.exams.fold<int>(0, (sum, e) => sum + e.completedTopicsCount);
    final totalTasksDone = completedRoutineTasks + completedTopics;
    final sortedExams = List<UpcomingExam>.of(state.exams)
      ..sort((a, b) => a.daysAway.compareTo(b.daysAway));

    final summarySentence = totalStudy == 0 && totalCalm == 0
        ? 'No activity recorded yet — whenever you take a small step, it will show up kindly here.'
        : 'This week you spent $totalStudy minutes in gentle study and $totalCalm minutes in calm resets across Monday to Sunday.';

    final metrics = [
      _MetricCard(
        icon: Icons.check_circle_outline_rounded,
        tone: 'sage',
        value: '$totalTasksDone',
        label: 'Tasks completed',
        hint: '$completedRoutineTasks blocks · $completedTopics topics',
      ),
      _MetricCard(
        icon: Icons.timer_outlined,
        tone: 'lavender',
        value: '${state.studySessionLogs.length}',
        label: 'Study sessions',
        hint: 'From your focus timer',
      ),
      _MetricCard(
        icon: Icons.menu_book_rounded,
        tone: 'blue',
        value: '${(totalStudy / 60).toStringAsFixed(1)}h',
        label: 'Gentle study time',
        hint: 'Rest days always count',
      ),
      _MetricCard(
        icon: Icons.air_rounded,
        tone: 'sand',
        value: '${totalCalm}m',
        label: 'Calm resets taken',
        hint: '${state.completedGroundingCount} grounding walks',
      ),
    ];

    final chartCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly study & calm rhythm',
              style: Theme.of(context).textTheme.titleLarge),
          Text('Balance between revision blocks and quiet resets — never scored or punished.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Semantics(
              label:
                  'Grouped bar chart showing weekly study minutes and calm reset minutes. $summarySentence',
              child: CustomPaint(
                painter: _RhythmChartPainter(
                  points: state.weeklyRhythm,
                  studyColor: p.lavender,
                  calmColor: p.sage,
                  gridColor: p.border,
                  labelColor: p.inkMuted,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _LegendDot(color: p.lavender, label: 'Study minutes ($totalStudy m)'),
              _LegendDot(color: p.sage, label: 'Calm resets ($totalCalm m)'),
            ],
          ),
          const SizedBox(height: 10),
          // Accessible text alternative summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: p.soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              summarySentence,
              style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
            ),
          ),
        ],
      ),
    );

    final examsCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Upcoming exams', style: Theme.of(context).textTheme.titleLarge),
                  Text('Growing familiarity one topic at a time.',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              TextButton(
                onPressed: () => state.openPlannerTab(PlannerTab.exams),
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (sortedExams.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.blueTint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.blueTintStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No upcoming exams yet',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Add an exam in your Planner to watch your gentle progress grow here.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => state.openPlannerTab(PlannerTab.exams),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('Add an exam'),
                  ),
                ],
              ),
            )
          else
            ...sortedExams.map(
              (exam) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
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
                        Text(
                          '${exam.effectiveComfortPercent}%',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      label:
                          '${exam.subject}: ${exam.effectiveComfortPercent}% comfort, ${exam.effectiveComfortLabel}',
                      child: SoftProgressBar(
                        value: exam.topicCompletionRatio,
                        tone: exam.tone,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exam.topics.isNotEmpty
                          ? '${exam.completedTopicsCount} of ${exam.totalTopicsCount} topics · ${exam.effectiveComfortLabel}'
                          : exam.effectiveComfortLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    final checkInsCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Calm check-in history',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text('Optional reflections on how revision feels.',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              TextButton(
                onPressed: () => state.navigate(NavSection.home),
                child: const Text('Check in'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (state.moodLogs.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.lavenderTint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.lavenderTintStrong),
              ),
              child: Text(
                'No check-ins recorded yet. Check in from Home or after a breathing exercise whenever you feel like noticing.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            ...state.moodLogs.take(5).map(
                  (m) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(13),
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
                            TonePill(label: m.label, tone: 'lavender'),
                            Text(m.dateLabel, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(m.note, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );

    final calmLogCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent study & calm logs',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text('Every focused block and breather counts.',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              TextButton(
                onPressed: () => state.openCalmTool(CalmToolTab.timer),
                child: const Text('Start timer'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (state.studySessionLogs.isEmpty && state.calmLogs.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.sageTint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.sageTintStrong),
              ),
              child: Text(
                'No study or calm sessions logged yet. Start a gentle timer or breathing exercise whenever you are ready.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else ...[
            ...state.studySessionLogs.take(4).map(
                  (sl) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.elevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        IconBadge(icon: Icons.timer_outlined, tone: sl.tone, size: 34),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sl.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.8,
                                ),
                              ),
                              Text('${sl.subject} · ${sl.dateLabel}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        TonePill(label: '${sl.durationMinutes} min', tone: 'blue'),
                      ],
                    ),
                  ),
                ),
            ...state.calmLogs.take(3).map(
                  (log) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.elevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        IconBadge(icon: Icons.air_rounded, tone: log.tone, size: 34),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(log.toolName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.8,
                                  )),
                              Text(log.dateLabel,
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        TonePill(label: '${log.durationMinutes} min', tone: 'sage'),
                      ],
                    ),
                  ),
                ),
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionEyebrow(icon: Icons.insights_rounded, label: 'Kind reflection'),
            const SizedBox(height: 10),
            Text('Your Calm Progress', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Every small step counts — paused days are part of sustainable learning, never failure.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 18),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: width >= 900 ? 4 : 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: width >= 900 ? 1.3 : (width < 420 ? 1.05 : 1.35),
          children: metrics,
        ),
        const SizedBox(height: 18),
        if (isWide) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 15, child: chartCard),
              const SizedBox(width: 18),
              Expanded(flex: 10, child: examsCard),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: checkInsCard),
              const SizedBox(width: 18),
              Expanded(child: calmLogCard),
            ],
          ),
        ] else ...[
          chartCard,
          const SizedBox(height: 16),
          examsCard,
          const SizedBox(height: 16),
          checkInsCard,
          const SizedBox(height: 16),
          calmLogCard,
        ],
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.tone,
    required this.value,
    required this.label,
    required this.hint,
  });

  final IconData icon;
  final String tone;
  final String value;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return CalmCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconBadge(icon: icon, tone: tone, size: 36),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: context.calm.inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
              Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _RhythmChartPainter extends CustomPainter {
  _RhythmChartPainter({
    required this.points,
    required this.studyColor,
    required this.calmColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<WeeklyRhythmPoint> points;
  final Color studyColor;
  final Color calmColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const bottomPad = 28.0;
    final chartH = size.height - bottomPad;
    final maxStudy =
        points.fold<int>(60, (m, p) => p.studyMinutes > m ? p.studyMinutes : m);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final step in [0.0, 0.5, 1.0]) {
      final y = chartH - step * (chartH - 16) - 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final colW = size.width / points.length;
    final studyPaint = Paint()..color = studyColor;
    final calmPaint = Paint()..color = calmColor;

    for (var i = 0; i < points.length; i++) {
      final pt = points[i];
      final cx = i * colW + colW / 2;
      final barW = (colW * 0.24).clamp(8.0, 16.0);
      final studyH =
          (pt.studyMinutes / maxStudy * (chartH - 22)).clamp(4.0, chartH - 10);
      final calmH =
          (pt.calmMinutes / 30 * (chartH - 68)).clamp(4.0, chartH - 16);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - barW - 2, chartH - 4 - studyH, barW, studyH),
          const Radius.circular(6),
        ),
        studyPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx + 2, chartH - 4 - calmH, barW, calmH),
          const Radius.circular(6),
        ),
        calmPaint,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: pt.day,
          style: TextStyle(color: labelColor, fontSize: 11.5),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, chartH + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _RhythmChartPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.studyColor != studyColor;
}
