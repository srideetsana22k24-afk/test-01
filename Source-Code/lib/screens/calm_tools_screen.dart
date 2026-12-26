import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/seed_data.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import '../widgets/calm_widgets.dart';
import '../widgets/self_talk_view.dart';
import '../widgets/study_timer_panel.dart';
import '../widgets/worry_to_plan_view.dart';

const _postCheckInMoods = [
  ('calm', 'Much calmer', 'Settled & clearer'),
  ('steady', 'A little lighter', 'Ready for one small step'),
  ('anxious', 'Still tense', 'That is completely okay'),
  ('tired', 'Ready to rest', 'Low energy right now'),
];

enum _ExerciseStage { intro, active, paused, completed }

class CalmToolsScreen extends StatefulWidget {
  const CalmToolsScreen({super.key});

  @override
  State<CalmToolsScreen> createState() => _CalmToolsScreenState();
}

class _CalmToolsScreenState extends State<CalmToolsScreen> {
  static const int _targetBreathCycles = 3;

  // Breathing guided flow
  int _patternIdx = 0;
  _ExerciseStage _breathStage = _ExerciseStage.intro;
  int _phaseIdx = 0;
  int _secondsLeft = SeedData.breathingPatterns[0].phases[0].seconds;
  int _cyclesCompleted = 0;
  Timer? _breathTimer;

  // 5-4-3-2-1 Grounding guided flow
  _ExerciseStage _groundStage = _ExerciseStage.intro;
  int _groundStepIdx = 0;
  final Set<int> _completedGroundIndices = {};
  final TextEditingController _groundNoteCtrl = TextEditingController();

  // Shared post-exercise optional check-in
  String? _postMoodId;
  final TextEditingController _postNoteCtrl = TextEditingController();
  bool _postCheckInSaved = false;

  // Thought reframer
  int _reframeIdx = 0;
  bool _showReframe = true;

  @override
  void dispose() {
    _breathTimer?.cancel();
    _groundNoteCtrl.dispose();
    _postNoteCtrl.dispose();
    super.dispose();
  }

  bool _shouldReduceMotion(BuildContext context) {
    final appPref = ExamCalmScope.of(context).settings.reduceMotion;
    final systemPref = MediaQuery.disableAnimationsOf(context);
    return appPref || systemPref;
  }

  // ---------- Breathing Controls ----------

  void _startOrResumeBreathing() {
    _breathTimer?.cancel();
    setState(() {
      _breathStage = _ExerciseStage.active;
      _postCheckInSaved = false;
      _postMoodId = null;
      _postNoteCtrl.clear();
    });
    _breathTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final pattern = SeedData.breathingPatterns[_patternIdx];
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft -= 1);
      } else {
        final next = (_phaseIdx + 1) % pattern.phases.length;
        if (next == 0) {
          final nextCycles = _cyclesCompleted + 1;
          if (nextCycles >= _targetBreathCycles) {
            setState(() => _cyclesCompleted = nextCycles);
            _finishBreathing(loggedAutomatically: true);
            return;
          }
          setState(() {
            _cyclesCompleted = nextCycles;
            _phaseIdx = next;
            _secondsLeft = pattern.phases[next].seconds;
          });
        } else {
          setState(() {
            _phaseIdx = next;
            _secondsLeft = pattern.phases[next].seconds;
          });
        }
      }
    });
  }

  void _pauseBreathing() {
    _breathTimer?.cancel();
    setState(() => _breathStage = _ExerciseStage.paused);
  }

  void _restartBreathing() {
    _breathTimer?.cancel();
    final pattern = SeedData.breathingPatterns[_patternIdx];
    setState(() {
      _breathStage = _ExerciseStage.intro;
      _phaseIdx = 0;
      _secondsLeft = pattern.phases[0].seconds;
      _cyclesCompleted = 0;
      _postCheckInSaved = false;
      _postMoodId = null;
      _postNoteCtrl.clear();
    });
  }

  void _finishBreathing({bool loggedAutomatically = false}) {
    _breathTimer?.cancel();
    final pattern = SeedData.breathingPatterns[_patternIdx];
    final mins = _cyclesCompleted < 2 ? 2 : _cyclesCompleted;
    ExamCalmScope.of(context).logCalmActivity(
      toolName: pattern.name,
      durationMinutes: mins,
      tone: pattern.tone,
    );
    setState(() {
      _breathStage = _ExerciseStage.completed;
      _postCheckInSaved = false;
      _postMoodId = null;
      _postNoteCtrl.clear();
    });
    if (loggedAutomatically && mounted) {
      showCalmSnack(context, 'Completed ${pattern.name} — $mins calm min logged.');
    }
  }

  void _selectPattern(int index) {
    _breathTimer?.cancel();
    final pattern = SeedData.breathingPatterns[index];
    setState(() {
      _patternIdx = index;
      _breathStage = _ExerciseStage.intro;
      _phaseIdx = 0;
      _secondsLeft = pattern.phases[0].seconds;
      _cyclesCompleted = 0;
      _postCheckInSaved = false;
    });
  }

  void _leaveBreathingToHome() {
    _breathTimer?.cancel();
    _restartBreathing();
    ExamCalmScope.of(context).navigate(NavSection.home);
  }

  // ---------- 5-4-3-2-1 Grounding Controls ----------

  void _startOrResumeGrounding() {
    setState(() {
      _groundStage = _ExerciseStage.active;
      _postCheckInSaved = false;
    });
  }

  void _pauseGrounding() {
    setState(() => _groundStage = _ExerciseStage.paused);
  }

  void _restartGrounding() {
    _groundNoteCtrl.clear();
    setState(() {
      _groundStage = _ExerciseStage.intro;
      _groundStepIdx = 0;
      _completedGroundIndices.clear();
      _postCheckInSaved = false;
      _postMoodId = null;
      _postNoteCtrl.clear();
    });
  }

  void _nextGroundingStep() {
    final total = SeedData.groundingSteps.length;
    setState(() {
      _completedGroundIndices.add(_groundStepIdx);
      _groundNoteCtrl.clear();
      if (_groundStepIdx < total - 1) {
        _groundStepIdx += 1;
      } else {
        _finishGrounding();
      }
    });
  }

  void _prevGroundingStep() {
    if (_groundStepIdx > 0) {
      setState(() => _groundStepIdx -= 1);
    }
  }

  void _finishGrounding() {
    final state = ExamCalmScope.of(context);
    state.incrementGroundingCount();
    state.logCalmActivity(
      toolName: '5–4–3–2–1 Grounding',
      durationMinutes: 4,
      tone: 'sage',
    );
    setState(() {
      _completedGroundIndices.add(_groundStepIdx);
      _groundStage = _ExerciseStage.completed;
      _postCheckInSaved = false;
      _postMoodId = null;
      _postNoteCtrl.clear();
    });
  }

  void _leaveGroundingToHome() {
    _restartGrounding();
    ExamCalmScope.of(context).navigate(NavSection.home);
  }

  // ---------- Guided Breathing Exercise ----------

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final state = ExamCalmScope.of(context);
    final activeTab = state.activeCalmTab;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (activeTab == CalmToolTab.breathing &&
              _breathStage != _ExerciseStage.intro) {
            _restartBreathing();
          } else if (activeTab == CalmToolTab.grounding &&
              _groundStage != _ExerciseStage.intro) {
            _restartGrounding();
          }
        },
      },
      child: Focus(
        autofocus: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionEyebrow(
                  icon: Icons.spa_outlined,
                  label: 'Guided calm toolkit',
                  tone: 'sage',
                ),
                const SizedBox(height: 10),
                Text('Calm Tools', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Short, step-by-step exercises to help settle exam nerves. You can pause or leave at any time.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: p.soft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    _TabPill(
                      icon: Icons.air_rounded,
                      label: 'Breathing',
                      selected: activeTab == CalmToolTab.breathing,
                      onTap: () => state.setCalmTab(CalmToolTab.breathing),
                    ),
                    _TabPill(
                      icon: Icons.eco_outlined,
                      label: 'Grounding',
                      selected: activeTab == CalmToolTab.grounding,
                      onTap: () => state.setCalmTab(CalmToolTab.grounding),
                    ),
                    _TabPill(
                      icon: Icons.timer_outlined,
                      label: 'Focus Timer',
                      selected: activeTab == CalmToolTab.timer,
                      onTap: () => state.setCalmTab(CalmToolTab.timer),
                    ),
                    _TabPill(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Self-Talk',
                      selected: activeTab == CalmToolTab.selfTalk,
                      onTap: () => state.setCalmTab(CalmToolTab.selfTalk),
                    ),
                    _TabPill(
                      icon: Icons.transform_rounded,
                      label: 'Worry to Plan',
                      selected: activeTab == CalmToolTab.worryToPlan,
                      onTap: () => state.setCalmTab(CalmToolTab.worryToPlan),
                    ),
                    _TabPill(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Thought Reframer',
                      selected: activeTab == CalmToolTab.reframe,
                      onTap: () => state.setCalmTab(CalmToolTab.reframe),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (activeTab == CalmToolTab.breathing) _buildBreathing(context),
            if (activeTab == CalmToolTab.grounding) _buildGrounding(context),
            if (activeTab == CalmToolTab.timer) _buildTimer(context),
            if (activeTab == CalmToolTab.selfTalk) const SelfTalkView(),
            if (activeTab == CalmToolTab.worryToPlan) const WorryToPlanView(),
            if (activeTab == CalmToolTab.reframe) _buildReframe(context),
          ],
        ),
      ),
    );
  }

  // ---------- Post-Exercise Optional Reflection Card ----------

  Widget _buildPostExerciseCard(
    BuildContext context, {
    required String exerciseName,
    required String summaryText,
    required VoidCallback onRepeat,
  }) {
    final p = context.calm;
    final state = ExamCalmScope.of(context);

    return CalmCard(
      color: p.sageTint,
      borderColor: p.sageTintStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(icon: Icons.check_circle_outline_rounded, tone: 'sage'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Well done for pausing.',
                        style: Theme.of(context).textTheme.titleLarge),
                    Text(summaryText, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How do you feel now? (optional)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Skip this anytime — noticing is always gentler than judging.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _postCheckInMoods.map((entry) {
                    final (id, label, desc) = entry;
                    final selected = _postMoodId == id;
                    return ChoiceChip(
                      label: Text(label),
                      tooltip: desc,
                      selected: selected,
                      onSelected: _postCheckInSaved
                          ? null
                          : (_) => setState(() => _postMoodId = selected ? null : id),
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
                TextField(
                  controller: _postNoteCtrl,
                  enabled: !_postCheckInSaved,
                  onChanged: (_) => setState(() {}),
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'A short word about how your mind feels (optional)',
                    hintText: 'e.g., Shoulders feel softer now.',
                  ),
                ),
                const SizedBox(height: 12),
                if (_postCheckInSaved)
                  Row(
                    children: [
                      Icon(Icons.check_rounded, size: 17, color: p.sage),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Check-in saved to your Progress reflections.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: p.sage,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _postMoodId == null && _postNoteCtrl.text.trim().isEmpty
                        ? null
                        : () {
                            state.setTodayMood(
                              _postMoodId ?? state.todayMood,
                              note: _postNoteCtrl.text.trim().isEmpty
                                  ? 'After $exerciseName'
                                  : _postNoteCtrl.text.trim(),
                            );
                            setState(() => _postCheckInSaved = true);
                            showCalmSnack(context, 'Check-in saved gently.');
                          },
                    icon: const Icon(Icons.favorite_border_rounded, size: 17),
                    label: const Text('Save check-in'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () => state.openPlannerTab(PlannerTab.countdown),
                icon: const Icon(Icons.event_note_rounded, size: 18),
                label: const Text('Return to study plan'),
              ),
              OutlinedButton.icon(
                onPressed: onRepeat,
                icon: const Icon(Icons.replay_rounded, size: 17),
                label: const Text('Practice again'),
              ),
              TextButton(
                onPressed: () => state.navigate(NavSection.home),
                child: const Text('Go to Home'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Guided Breathing Exercise ----------

  Widget _buildBreathing(BuildContext context) {
    final p = context.calm;
    final pattern = SeedData.breathingPatterns[_patternIdx];
    final phase = pattern.phases[_phaseIdx];
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final reduceMotion = _shouldReduceMotion(context);

    if (_breathStage == _ExerciseStage.completed) {
      return _buildPostExerciseCard(
        context,
        exerciseName: pattern.name,
        summaryText:
            'You finished ${pattern.name} (${_cyclesCompleted == 0 ? 1 : _cyclesCompleted} gentle ${_cyclesCompleted == 1 ? 'cycle' : 'cycles'}). Logged in Progress.',
        onRepeat: _restartBreathing,
      );
    }

    final totalPhases = _targetBreathCycles * pattern.phases.length;
    final currentPhaseOverall =
        (_cyclesCompleted * pattern.phases.length + _phaseIdx).clamp(0, totalPhases);
    final progress = _breathStage == _ExerciseStage.intro
        ? 0.0
        : (currentPhaseOverall / totalPhases).clamp(0.0, 1.0);

    final labelLower = phase.label.toLowerCase();
    final double scale = _breathStage != _ExerciseStage.active || reduceMotion
        ? 0.92
        : labelLower.contains('in')
            ? 1.08
            : (labelLower.contains('out') || labelLower.contains('exhale'))
                ? 0.78
                : 1.02;

    final studioCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header + Leave button
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(icon: Icons.air_rounded, tone: 'blue'),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(pattern.name, style: Theme.of(context).textTheme.titleLarge),
                        Text(pattern.subtitle, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: _leaveBreathingToHome,
                icon: const Icon(Icons.close_rounded, size: 17),
                label: const Text('Leave'),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_breathStage == _ExerciseStage.intro) ...[
            // Clear Introduction + Step-by-step instructions
            Text(
              pattern.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.inkSecondary),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.blueTint,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.blueTintStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How this works ($_targetBreathCycles gentle cycles · ~1 min)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: p.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(pattern.phases.length, (i) {
                    final step = pattern.phases[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i + 1}.',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: p.blue,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${step.label} for ${step.seconds}s — ${step.cue}',
                              style: TextStyle(fontSize: 13.5, color: p.inkPrimary),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _startOrResumeBreathing,
                  icon: const Icon(Icons.play_arrow_rounded, size: 19),
                  label: const Text('Start breathing'),
                ),
                OutlinedButton(
                  onPressed: _leaveBreathingToHome,
                  child: const Text('Maybe later'),
                ),
              ],
            ),
          ] else ...[
            // Visible progress
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'Cycle ${(_cyclesCompleted + 1).clamp(1, _targetBreathCycles)} of $_targetBreathCycles',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: p.lavender,
                  ),
                ),
                Text(
                  _breathStage == _ExerciseStage.paused
                      ? 'Paused — take your time'
                      : 'Step ${_phaseIdx + 1} of ${pattern.phases.length}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 6),
            SoftProgressBar(value: progress, tone: pattern.tone, height: 7),
            const SizedBox(height: 20),

            // Gentle Breathing Orb (static when reduced motion is enabled)
            Center(
              child: Semantics(
                liveRegion: true,
                label: _breathStage == _ExerciseStage.paused
                    ? 'Breathing exercise paused'
                    : '${phase.label}, $_secondsLeft seconds. ${phase.cue}',
                child: SizedBox(
                  width: 216,
                  height: 216,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedScale(
                        scale: scale,
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 950),
                        curve: Curves.easeInOut,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                p.lavenderTintStrong.withValues(alpha: 0.95),
                                p.blueTint.withValues(alpha: 0.55),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.surface,
                          border: Border.all(
                            color: p.lavender.withValues(alpha: 0.45),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _breathStage == _ExerciseStage.paused
                                  ? 'Paused'
                                  : phase.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: p.lavender,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$_secondsLeft',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                height: 1.05,
                                color: p.inkPrimary,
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
            const SizedBox(height: 12),
            Text(
              _breathStage == _ExerciseStage.paused
                  ? 'Paused gently. Resume whenever you feel ready.'
                  : phase.cue,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            // Phase indicator pills
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: List.generate(pattern.phases.length, (i) {
                final active = i == _phaseIdx;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: active ? p.lavenderTint : p.soft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: active ? p.lavender : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    '${pattern.phases[i].label} (${pattern.phases[i].seconds}s)',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? p.lavender : p.inkMuted,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            // Full Start/Pause/Restart/Finish controls
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _breathStage == _ExerciseStage.active
                      ? _pauseBreathing
                      : _startOrResumeBreathing,
                  icon: Icon(
                    _breathStage == _ExerciseStage.active
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    _breathStage == _ExerciseStage.active ? 'Pause' : 'Resume',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _restartBreathing,
                  icon: const Icon(Icons.replay_rounded, size: 17),
                  label: const Text('Restart'),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: p.sage),
                  onPressed: _finishBreathing,
                  icon: const Icon(Icons.check_rounded, size: 17),
                  label: const Text('Finish'),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    final patternCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose a rhythm', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Press Esc anytime to step back.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          ...List.generate(SeedData.breathingPatterns.length, (idx) {
            final item = SeedData.breathingPatterns[idx];
            final selected = idx == _patternIdx;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _selectPattern(idx),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected ? p.lavenderTint : p.elevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: selected ? p.lavender : p.border),
                  ),
                  child: Row(
                    children: [
                      IconBadge(icon: Icons.air_rounded, tone: item.tone),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                            Text(
                              '${item.subtitle} · ${item.phases.map((e) => e.seconds).join('–')}s',
                              style: TextStyle(fontSize: 12, color: p.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 15, child: studioCard),
          const SizedBox(width: 18),
          Expanded(flex: 10, child: patternCard),
        ],
      );
    }
    return Column(children: [studioCard, const SizedBox(height: 16), patternCard]);
  }

  // ---------- Guided 5-4-3-2-1 Sensory Grounding ----------

  Widget _buildGrounding(BuildContext context) {
    final p = context.calm;
    final steps = SeedData.groundingSteps;

    if (_groundStage == _ExerciseStage.completed) {
      return _buildPostExerciseCard(
        context,
        exerciseName: '5–4–3–2–1 Grounding',
        summaryText:
            'You moved through your sensory grounding exercise and returned to the present moment. Logged in Progress.',
        onRepeat: _restartGrounding,
      );
    }

    final current = steps[_groundStepIdx];
    final progress = _groundStage == _ExerciseStage.intro
        ? 0.0
        : ((_completedGroundIndices.length) / steps.length).clamp(0.0, 1.0);

    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header + Leave button
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(icon: Icons.eco_outlined, tone: 'sage'),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('5–4–3–2–1 Sensory Grounding',
                            style: Theme.of(context).textTheme.titleLarge),
                        Text('Bring your attention gently back to your room.',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: _leaveGroundingToHome,
                icon: const Icon(Icons.close_rounded, size: 17),
                label: const Text('Leave'),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_groundStage == _ExerciseStage.intro) ...[
            Text(
              'When exam thoughts start racing ahead, this calm 2-minute exercise anchors you in what is right around you — one sense at a time.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.inkSecondary),
            ),
            const SizedBox(height: 14),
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
                    'The 5 gentle steps',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.sage),
                  ),
                  const SizedBox(height: 8),
                  ...steps.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.count}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: p.accentFor(s.tone),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${s.sense} — ${s.prompt}',
                              style: TextStyle(fontSize: 13.5, color: p.inkPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: p.sage),
                  onPressed: _startOrResumeGrounding,
                  icon: const Icon(Icons.play_arrow_rounded, size: 19),
                  label: const Text('Start grounding'),
                ),
                OutlinedButton(
                  onPressed: _leaveGroundingToHome,
                  child: const Text('Maybe later'),
                ),
              ],
            ),
          ] else ...[
            // Progress
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'Step ${_groundStepIdx + 1} of ${steps.length} · ${current.count} to ${current.sense.toLowerCase()}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: p.sage,
                  ),
                ),
                Text(
                  '${_completedGroundIndices.length} of ${steps.length} done',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 6),
            SoftProgressBar(value: progress, tone: 'sage', height: 7),
            const SizedBox(height: 16),

            // Active step spotlight OR paused card
            AnimatedSwitcher(
              duration: _shouldReduceMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: _groundStage == _ExerciseStage.paused
                  ? Container(
                      key: const ValueKey('paused'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: p.elevated,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.border),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.pause_circle_outline_rounded,
                              size: 36, color: p.lavender),
                          const SizedBox(height: 8),
                          Text('Paused gently',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Take all the time you need. Resume whenever you feel comfortable.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    )
                  : Container(
                      key: ValueKey('step-${current.count}'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: p.tintFor(current.tone),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.strongTintFor(current.tone)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: p.surface,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${current.count}',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: p.accentFor(current.tone),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${current.count} things to ${current.sense.toLowerCase()}',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(current.prompt, style: Theme.of(context).textTheme.bodyLarge),
                          const SizedBox(height: 6),
                          Text(
                            'For example: ${current.example}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _groundNoteCtrl,
                            decoration: InputDecoration(
                              fillColor: p.surface,
                              labelText: 'Optional: jot down what you notice',
                              hintText: 'No need to type — simply noticing counts.',
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            // Controls: Start/Pause, Back/Next, Restart, Finish
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_groundStepIdx > 0)
                      OutlinedButton.icon(
                        onPressed: _prevGroundingStep,
                        icon: const Icon(Icons.arrow_back_rounded, size: 17),
                        label: const Text('Back'),
                      ),
                    OutlinedButton.icon(
                      onPressed: _groundStage == _ExerciseStage.active
                          ? _pauseGrounding
                          : _startOrResumeGrounding,
                      icon: Icon(
                        _groundStage == _ExerciseStage.active
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 17,
                      ),
                      label: Text(
                        _groundStage == _ExerciseStage.active ? 'Pause' : 'Resume',
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _restartGrounding,
                      icon: const Icon(Icons.replay_rounded, size: 17),
                      label: const Text('Restart'),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_groundStepIdx < steps.length - 1)
                      OutlinedButton(
                        onPressed: _finishGrounding,
                        child: const Text('Finish'),
                      ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: p.sage),
                      onPressed: _groundStage == _ExerciseStage.paused
                          ? _startOrResumeGrounding
                          : _nextGroundingStep,
                      icon: Icon(
                        _groundStepIdx < steps.length - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.check_rounded,
                        size: 17,
                      ),
                      label: Text(
                        _groundStepIdx < steps.length - 1
                            ? 'Next step'
                            : 'Finish grounding',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Step indicator pills for quick jumping
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(steps.length, (i) {
                final s = steps[i];
                final isCurrent = i == _groundStepIdx;
                final isDone = _completedGroundIndices.contains(i);
                return ChoiceChip(
                  label: Text('${s.count} · ${s.sense}'),
                  selected: isCurrent,
                  avatar: isDone
                      ? Icon(Icons.check_rounded, size: 15, color: p.sage)
                      : null,
                  onSelected: (_) => setState(() {
                    _groundStepIdx = i;
                    _groundStage = _ExerciseStage.active;
                  }),
                  selectedColor: p.sageTint,
                  side: BorderSide(color: isCurrent ? p.sage : p.border),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: isCurrent ? p.sage : p.inkSecondary,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                  ),
                  shape: const StadiumBorder(),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  // ---------- Soft Focus Timer ----------

  Widget _buildTimer(BuildContext context) {
    return const StudyTimerPanel();
  }

  // ---------- Thought Reframer ----------

  Widget _buildReframe(BuildContext context) {
    final p = context.calm;
    final item = SeedData.thoughtReframes[_reframeIdx];
    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Gentle Thought Reframer',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text('Offer yourself a calmer perspective when worry shows up.',
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _reframeIdx = (_reframeIdx + 1) % SeedData.thoughtReframes.length;
                  _showReframe = true;
                }),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Next thought'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TonePill(label: 'Busy thought', tone: 'lavender'),
                const SizedBox(height: 10),
                Text(
                  item.worry,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: p.inkPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => setState(() => _showReframe = !_showReframe),
                  child: Text(
                    _showReframe
                        ? 'Hide balanced perspective'
                        : 'Show balanced perspective',
                  ),
                ),
                if (_showReframe) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: p.sageTint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.sageTintStrong),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TonePill(label: 'Kinder perspective', tone: 'sage'),
                        const SizedBox(height: 8),
                        Text(item.reframe, style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 8),
                        Text(
                          'Tiny next step: ${item.tinyAction}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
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
