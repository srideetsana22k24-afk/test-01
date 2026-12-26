import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import '../widgets/calm_widgets.dart';
import '../widgets/exam_calm_logo.dart';

class _SessionOption {
  const _SessionOption(this.minutes, this.title, this.desc);
  final int minutes;
  final String title;
  final String desc;
}

const _sessionOptions = [
  _SessionOption(15, '15 min', 'Gentle start'),
  _SessionOption(25, '25 min', 'Classic calm'),
  _SessionOption(35, '35 min', 'Steady flow'),
  _SessionOption(45, '45 min', 'Deep focus'),
];

const _breakOptions = [5, 10, 15];

const _dailyMinutesOptions = [30, 60, 90, 120, 150, 180];

const _suggestedSubjects = [
  'Biology',
  'Calculus',
  'Modern History',
  'Literature',
  'Chemistry',
  'Psychology',
];

const _checkInOptions = [
  ('calm', 'Calm & ready', 'Settled and clear'),
  ('steady', 'Steady', 'Ready for small steps'),
  ('hopeful', 'Hopeful', 'Light and motivated'),
  ('tired', 'Low energy', 'Taking it soft today'),
  ('anxious', 'A little tense', 'Thoughts feel busy'),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalSteps = 4;

  int _step = 0;

  // Step 0: Welcome
  final _nameCtrl = TextEditingController();

  // Step 1: Exam setup
  final _subjectCtrl = TextEditingController();
  final _topicsCtrl = TextEditingController();
  DateTime? _examDate;
  int _dailyMinutes = 90;

  // Kind inline validation errors
  String? _subjectError;
  String? _dateError;
  String? _topicsError;

  // Step 2: Rhythm
  int _sessionMinutes = 25;
  int _breakMinutes = 5;

  // Step 3: Optional anxiety check-in
  String? _selectedMood;
  final _moodNoteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _examDate = DateTime.now().add(const Duration(days: 14));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = ExamCalmScope.of(context);
    if (_nameCtrl.text.isEmpty && state.settings.name.isNotEmpty) {
      _nameCtrl.text = state.settings.name;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subjectCtrl.dispose();
    _topicsCtrl.dispose();
    _moodNoteCtrl.dispose();
    super.dispose();
  }

  List<String> _parseTopics(String raw) => raw
      .split(',')
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  String _formatDate(DateTime d) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  bool _validateExamStep() {
    final subject = _subjectCtrl.text.trim();
    final topics = _parseTopics(_topicsCtrl.text);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    String? subErr;
    String? dateErr;
    String? topicErr;

    if (subject.isEmpty) {
      subErr = 'Please enter a subject name so we can personalize your plan.';
    }
    if (_examDate == null) {
      dateErr = 'Pick an upcoming exam date so we can pace things comfortably.';
    } else {
      final picked = DateTime(_examDate!.year, _examDate!.month, _examDate!.day);
      if (picked.isBefore(today)) {
        dateErr = 'Choose today or an upcoming date so your plan feels realistic.';
      }
    }
    if (topics.isEmpty) {
      topicErr = 'Add at least one topic (comma-separated) for a gentle starting point.';
    }

    setState(() {
      _subjectError = subErr;
      _dateError = dateErr;
      _topicsError = topicErr;
    });

    return subErr == null && dateErr == null && topicErr == null;
  }

  void _handleContinue() {
    if (_step == 1 && !_validateExamStep()) return;
    if (_step < _totalSteps - 1) {
      setState(() => _step += 1);
    } else {
      _finish(skipMood: false);
    }
  }

  void _handleBack() {
    if (_step > 0) {
      setState(() => _step -= 1);
    }
  }

  void _finish({required bool skipMood}) {
    final state = ExamCalmScope.of(context);
    final hasExam = _subjectCtrl.text.trim().isNotEmpty && _examDate != null;
    state.completeOnboarding(
      studentName: _nameCtrl.text.trim(),
      examSubject: hasExam ? _subjectCtrl.text.trim() : null,
      examDate: hasExam ? _examDate : null,
      topics: _parseTopics(_topicsCtrl.text),
      dailyStudyMinutes: _dailyMinutes,
      sessionMinutes: _sessionMinutes,
      breakMinutes: _breakMinutes,
      moodId: skipMood ? null : _selectedMood,
      moodNote: skipMood ? null : _moodNoteCtrl.text.trim(),
    );
  }

  Future<void> _pickExamDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _examDate != null && !_examDate!.isBefore(today)
        ? _examDate!
        : today.add(const Duration(days: 14));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: 'Select your exam date',
    );
    if (picked != null) {
      setState(() {
        _examDate = picked;
        _dateError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 520;
    final progress = (_step + 1) / _totalSteps;

    final stepTitles = const ['Welcome', 'Your exam', 'Your rhythm', 'Check-in'];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              p.canvas,
              p.lavenderTint.withValues(alpha: 0.45),
              p.blueTint.withValues(alpha: 0.4),
              p.sageTint.withValues(alpha: 0.35),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 16 : 24,
                  vertical: isCompact ? 12 : 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top bar with logo + skip
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        const ExamCalmLogo(showTagline: false, size: 32),
                        TextButton(
                          onPressed: state.skipOnboarding,
                          child: const Text('Skip to dashboard'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Step progress bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Step ${_step + 1} of $_totalSteps · ${stepTitles[_step]}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: p.lavender,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(_totalSteps, (idx) {
                            final active = idx == _step;
                            final done = idx < _step;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.only(left: 5),
                              width: active ? 22 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: active
                                    ? p.lavender
                                    : done
                                        ? p.sage
                                        : p.border,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SoftProgressBar(value: progress, tone: 'lavender', height: 7),
                    const SizedBox(height: 16),
                    // Main Scrollable Step Content
                    Expanded(
                      child: SingleChildScrollView(
                        child: CalmCard(
                          padding: EdgeInsets.all(isCompact ? 18 : 26),
                          child: AnimatedSwitcher(
                            duration: state.settings.reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            child: KeyedSubtree(
                              key: ValueKey(_step),
                              child: switch (_step) {
                                0 => _buildWelcomeStep(context),
                                1 => _buildExamStep(context),
                                2 => _buildRhythmStep(context),
                                _ => _buildCheckInStep(context),
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Bottom Navigation Bar
                    _buildBottomActions(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep(BuildContext context) {
    final p = context.calm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionEyebrow(
          icon: Icons.spa_outlined,
          label: 'Welcome to ExamCalm',
          tone: 'sage',
        ),
        const SizedBox(height: 14),
        Text(
          'Prepare for exams without the panic.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'ExamCalm helps you turn big syllabi into soft, manageable revision blocks — with gentle breathing breaks built right in.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.inkSecondary),
        ),
        const SizedBox(height: 18),
        _BenefitRow(
          icon: Icons.event_note_rounded,
          tone: 'blue',
          title: 'Gentle, realistic pacing',
          desc: 'Short blocks matched to your daily energy — rest days are always welcome.',
        ),
        const SizedBox(height: 10),
        _BenefitRow(
          icon: Icons.air_rounded,
          tone: 'sage',
          title: 'Instant calm resets',
          desc: 'Guided breathing, 5–4–3–2–1 grounding, and kind thought reframes anytime.',
        ),
        const SizedBox(height: 10),
        _BenefitRow(
          icon: Icons.favorite_border_rounded,
          tone: 'lavender',
          title: 'Zero judgment, no red warnings',
          desc: 'Nothing flashes overdue. Simply shift plans gently whenever life gets busy.',
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'What should we call you? (optional)',
            hintText: 'e.g., Ananya',
          ),
        ),
      ],
    );
  }

  Widget _buildExamStep(BuildContext context) {
    final p = context.calm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionEyebrow(
          icon: Icons.menu_book_rounded,
          label: 'Personalize your first exam',
          tone: 'blue',
        ),
        const SizedBox(height: 12),
        Text(
          'Add one upcoming exam to start softly.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'You can always add more subjects or change dates later in your Planner.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        // Subject
        TextField(
          controller: _subjectCtrl,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) {
            if (_subjectError != null) setState(() => _subjectError = null);
          },
          decoration: InputDecoration(
            labelText: 'Exam subject *',
            hintText: 'e.g., Biology',
            errorText: _subjectError,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _suggestedSubjects.map((sub) {
            final selected = _subjectCtrl.text.trim().toLowerCase() == sub.toLowerCase();
            return ChoiceChip(
              label: Text(sub),
              selected: selected,
              onSelected: (_) {
                setState(() {
                  _subjectCtrl.text = sub;
                  _subjectError = null;
                });
              },
              selectedColor: p.lavenderTint,
              side: BorderSide(color: selected ? p.lavender : p.border),
              labelStyle: TextStyle(
                fontSize: 12.5,
                color: selected ? p.lavender : p.inkSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
              shape: const StadiumBorder(),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        // Exam date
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
          onTap: _pickExamDate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _dateError != null ? p.sand : p.borderStrong.withValues(alpha: 0.7),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 18, color: p.lavender),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _examDate != null ? _formatDate(_examDate!) : 'Choose your exam date',
                    style: TextStyle(
                      fontSize: 14.5,
                      color: _examDate != null ? p.inkPrimary : p.inkMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  'Change',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: p.lavender,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_dateError != null) ...[
          const SizedBox(height: 6),
          Text(
            _dateError!,
            style: TextStyle(fontSize: 12.5, color: p.sand, fontWeight: FontWeight.w500),
          ),
        ],
        const SizedBox(height: 16),
        // Topics
        TextField(
          controller: _topicsCtrl,
          maxLines: 2,
          onChanged: (_) {
            if (_topicsError != null) setState(() => _topicsError = null);
          },
          decoration: InputDecoration(
            labelText: 'Key topics (comma-separated) *',
            hintText: 'e.g., Cell division, Genetics, Enzymes',
            errorText: _topicsError,
          ),
        ),
        const SizedBox(height: 18),
        // Daily study time
        Text(
          'Estimated calm study time per day',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: p.inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Be kind and realistic — even 30 minutes counts.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _dailyMinutesOptions.map((mins) {
            final selected = _dailyMinutes == mins;
            final label = mins >= 60
                ? (mins % 60 == 0 ? '${mins ~/ 60}h' : '${mins ~/ 60}h 30m')
                : '${mins}m';
            return ChoiceChip(
              label: Text(label),
              selected: selected,
              onSelected: (_) => setState(() => _dailyMinutes = mins),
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
      ],
    );
  }

  Widget _buildRhythmStep(BuildContext context) {
    final p = context.calm;
    final approxBlocks = (_dailyMinutes / (_sessionMinutes + _breakMinutes))
        .floor()
        .clamp(1, 12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionEyebrow(
          icon: Icons.timer_outlined,
          label: 'Your study rhythm',
          tone: 'lavender',
        ),
        const SizedBox(height: 12),
        Text(
          'Choose session and break lengths that feel light.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Frequent short pauses help memory settle and keep shoulders relaxed.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        Text(
          'Preferred study session',
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.inkPrimary),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 420 ? 2 : 1;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: cols,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: cols == 2 ? 2.5 : 4.2,
              children: _sessionOptions.map((opt) {
                final selected = _sessionMinutes == opt.minutes;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _sessionMinutes = opt.minutes),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? p.lavenderTint : p.elevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? p.lavender : p.border,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: selected ? p.lavender : p.inkMuted,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: selected ? p.lavender : p.inkPrimary,
                                ),
                              ),
                              Text(
                                opt.desc,
                                style: TextStyle(fontSize: 12, color: p.inkMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Preferred break length',
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.inkPrimary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _breakOptions.map((b) {
            final selected = _breakMinutes == b;
            return ChoiceChip(
              label: Text('$b min break'),
              selected: selected,
              onSelected: (_) => setState(() => _breakMinutes = b),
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
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.sageTint,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.sageTintStrong),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.eco_outlined, color: p.sage, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your gentle rhythm: $_sessionMinutes min focus + $_breakMinutes min rest. '
                  'Inside $_dailyMinutes min/day, that’s about $approxBlocks calm ${approxBlocks == 1 ? 'block' : 'blocks'} with breathing room.',
                  style: TextStyle(fontSize: 13.5, color: p.inkPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckInStep(BuildContext context) {
    final p = context.calm;
    final subject = _subjectCtrl.text.trim();
    final topics = _parseTopics(_topicsCtrl.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionEyebrow(
          icon: Icons.favorite_border_rounded,
          label: 'Optional check-in',
          tone: 'sage',
        ),
        const SizedBox(height: 12),
        Text(
          'How are exams feeling right now?',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Totally optional. Sharing helps ExamCalm greet you with gentler encouragement.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _checkInOptions.map((opt) {
            final (id, label, desc) = opt;
            final selected = _selectedMood == id;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setState(() => _selectedMood = selected ? null : id),
              child: Container(
                constraints: const BoxConstraints(minWidth: 130),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? p.lavenderTint : p.elevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? p.lavender : p.border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? p.lavender : p.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(desc, style: TextStyle(fontSize: 11.5, color: p.inkMuted)),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _moodNoteCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Anything on your mind? (optional)',
            hintText: 'e.g., Feeling a bit nervous about proofs, starting small today.',
          ),
        ),
        if (subject.isNotEmpty) ...[
          const SizedBox(height: 18),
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
                  'Ready on your Home dashboard',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.blue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subject,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.inkPrimary,
                  ),
                ),
                if (topics.isNotEmpty)
                  Text(
                    topics.join(', '),
                    style: TextStyle(fontSize: 13, color: p.inkSecondary),
                  ),
                const SizedBox(height: 4),
                Text(
                  '${_examDate != null ? _formatDate(_examDate!) : 'Upcoming'} · $_sessionMinutes min study / $_breakMinutes min break',
                  style: TextStyle(fontSize: 12, color: p.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    final isFirst = _step == 0;
    final isLast = _step == _totalSteps - 1;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        if (!isFirst)
          OutlinedButton.icon(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 17),
            label: const Text('Back'),
          )
        else
          const SizedBox.shrink(),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (_step == 1)
              TextButton(
                onPressed: () => setState(() {
                  _subjectError = null;
                  _dateError = null;
                  _topicsError = null;
                  _step += 1;
                }),
                child: const Text('Skip exam'),
              ),
            if (isLast)
              OutlinedButton(
                onPressed: () => _finish(skipMood: true),
                child: const Text('Skip check-in'),
              ),
            FilledButton.icon(
              onPressed: _handleContinue,
              icon: Icon(
                isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                size: 18,
              ),
              label: Text(
                isFirst
                    ? 'Get started'
                    : isLast
                        ? 'Finish & open Home'
                        : 'Continue',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.tone,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final String tone;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon: icon, tone: tone, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                const SizedBox(height: 2),
                Text(desc, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
