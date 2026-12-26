import '../models/exam_calm_models.dart';

class SeedData {
  SeedData._();

  static const Map<String, String> subjectTones = {
    'Biology': 'sage',
    'Calculus': 'blue',
    'Modern History': 'lavender',
    'Literature': 'sand',
    'Chemistry': 'blue',
    'Psychology': 'lavender',
  };

  static const List<MoodOption> moodOptions = [
    MoodOption(
      id: 'calm',
      label: 'Calm',
      description: 'Settled & clear',
      supportText: 'Lovely place to start. Keep your pace gentle and protect your breaks.',
      tone: 'sage',
    ),
    MoodOption(
      id: 'steady',
      label: 'Steady',
      description: 'Ready for a little',
      supportText: 'Steady progress adds up quietly. One short block at a time is plenty.',
      tone: 'blue',
    ),
    MoodOption(
      id: 'hopeful',
      label: 'Hopeful',
      description: 'Light & motivated',
      supportText: 'Enjoy this clarity without rushing. Save a little energy for tomorrow.',
      tone: 'lavender',
    ),
    MoodOption(
      id: 'tired',
      label: 'Low Energy',
      description: 'Running a bit soft',
      supportText: 'Rest counts as preparation. Consider choosing one light review block today.',
      tone: 'sand',
    ),
    MoodOption(
      id: 'anxious',
      label: 'Tense',
      description: 'Thoughts feel busy',
      supportText: 'You do not have to solve everything this hour. Try a 2-minute breath reset first.',
      tone: 'lavender',
    ),
  ];

  static const List<String> dailyReassurances = [
    'Progress is not measured by how tightly you pack the day. Calm repetition lasts longer.',
    'You are allowed to take breaks before you feel completely exhausted.',
    'A gentle 20-minute review still moves your understanding forward.',
    'Rest helps your memory settle. Stepping away is part of studying well.',
    'One clear page understood calmly beats ten pages rushed in worry.',
  ];

  static const List<BreathingPattern> breathingPatterns = [
    BreathingPattern(
      id: 'box',
      name: 'Box Breathing',
      subtitle: 'Steady & centering',
      description: 'Four equal counts to gently settle racing thoughts before a study block.',
      tone: 'blue',
      phases: [
        BreathingPhase(label: 'Breathe in', seconds: 4, cue: 'Softly fill your chest and shoulders'),
        BreathingPhase(label: 'Hold gently', seconds: 4, cue: 'Rest lightly without straining'),
        BreathingPhase(label: 'Breathe out', seconds: 4, cue: 'Release tension from your jaw'),
        BreathingPhase(label: 'Pause', seconds: 4, cue: 'Notice the quiet stillness'),
      ],
    ),
    BreathingPattern(
      id: 'unwind',
      name: '4–7–8 Unwind',
      subtitle: 'Deep evening calm',
      description: 'A longer exhale that helps soften exam tension before sleep or after a full day.',
      tone: 'lavender',
      phases: [
        BreathingPhase(label: 'Breathe in', seconds: 4, cue: 'Slowly through your nose'),
        BreathingPhase(label: 'Hold softly', seconds: 7, cue: 'Keep your belly relaxed'),
        BreathingPhase(label: 'Exhale slowly', seconds: 8, cue: 'Let the breath drift all the way out'),
      ],
    ),
    BreathingPattern(
      id: 'sigh',
      name: 'Gentle 4–6 Sigh',
      subtitle: 'Quick reset',
      description: 'Simple, unhurried rhythm when you want a light breather between topics.',
      tone: 'sage',
      phases: [
        BreathingPhase(label: 'Breathe in', seconds: 4, cue: 'Quiet breath in through the nose'),
        BreathingPhase(label: 'Long exhale', seconds: 6, cue: 'Unclench your hands as you exhale'),
      ],
    ),
  ];

  static const List<GroundingStep> groundingSteps = [
    GroundingStep(
      count: 5,
      sense: 'See',
      prompt: 'Notice five calm, ordinary things around your study space.',
      example: 'A pen, sunlight on the wall, your water bottle, a book spine, a mug.',
      tone: 'lavender',
    ),
    GroundingStep(
      count: 4,
      sense: 'Feel',
      prompt: 'Pay attention to four physical textures you can gently touch.',
      example: 'The cool desk, soft sleeve fabric, your feet resting flat on the floor.',
      tone: 'blue',
    ),
    GroundingStep(
      count: 3,
      sense: 'Hear',
      prompt: 'Pause and listen for three soft sounds near or far.',
      example: 'A quiet fan, distant birds, your own slow exhale.',
      tone: 'sage',
    ),
    GroundingStep(
      count: 2,
      sense: 'Smell',
      prompt: 'Notice two subtle scents in the air around you.',
      example: 'Fresh notebook paper, tea, soap, or open-window breeze.',
      tone: 'sand',
    ),
    GroundingStep(
      count: 1,
      sense: 'Anchor',
      prompt: 'Name one kind thing you appreciate about showing up today.',
      example: '“I opened my notes and gave myself a fair, calm try.”',
      tone: 'sage',
    ),
  ];

  static const List<ThoughtReframe> thoughtReframes = [
    ThoughtReframe(
      id: 'tr-1',
      worry: '“There is way too much syllabus left. I’ll never remember all of it.”',
      reframe: 'I don’t need to hold the entire syllabus in my head at once — I only need to revisit one small piece right now.',
      tinyAction: 'Pick a single heading and summarize two key ideas in your own words.',
    ),
    ThoughtReframe(
      id: 'tr-2',
      worry: '“Everyone else seems way more prepared than I am.”',
      reframe: 'I am only seeing other people’s highlights, not their pauses. My own steady routine is enough.',
      tinyAction: 'Put your phone face-down for 15 minutes and focus purely on your own page.',
    ),
    ThoughtReframe(
      id: 'tr-3',
      worry: '“If I take a break right now, I’ll fall behind.”',
      reframe: 'Tired minds re-read the same line without keeping it. A short pause actually makes my next block lighter.',
      tinyAction: 'Stand up, roll your shoulders twice, and drink a slow glass of water.',
    ),
    ThoughtReframe(
      id: 'tr-4',
      worry: '“I forgot a formula I studied yesterday — maybe nothing is sticking.”',
      reframe: 'Forgetting once is how memory discovers what to strengthen next. That’s normal learning, not failure.',
      tinyAction: 'Write that single formula gently on a sticky note and check it again tomorrow.',
    ),
  ];

  static const List<String> selfTalkSituations = [
    'Overwhelmed',
    'Comparison',
    'Before an exam',
    'After a tough day',
  ];

  static const List<SelfTalkScript> defaultSelfTalkScripts = [
    SelfTalkScript(
      id: 'st-1',
      situation: 'Overwhelmed',
      prompt: 'When the syllabus feels too big',
      script: 'I don’t have to finish everything tonight. Taking one small, clear step right now is enough.',
    ),
    SelfTalkScript(
      id: 'st-2',
      situation: 'Overwhelmed',
      prompt: 'When my mind feels crowded',
      script: 'I can pause for two slow breaths. My thoughts can settle before I pick up my notes again.',
    ),
    SelfTalkScript(
      id: 'st-3',
      situation: 'Comparison',
      prompt: 'When classmates seem way ahead',
      script: 'Everyone learns at a different rhythm. My quiet, steady pace still carries me forward.',
    ),
    SelfTalkScript(
      id: 'st-4',
      situation: 'Comparison',
      prompt: 'When I worry I’m falling behind',
      script: 'I am only comparing my messy middle with someone else’s highlight. Focusing on my own page serves me best.',
    ),
    SelfTalkScript(
      id: 'st-5',
      situation: 'Before an exam',
      prompt: 'Right before walking in',
      script: 'I have shown up and practiced what I could. I will read each question calmly and start with the ones I know.',
    ),
    SelfTalkScript(
      id: 'st-6',
      situation: 'Before an exam',
      prompt: 'If my heart beats a little faster',
      script: 'Butterflies just mean I care. I can exhale slowly, unclench my hands, and take it one question at a time.',
    ),
    SelfTalkScript(
      id: 'st-7',
      situation: 'After a tough day',
      prompt: 'When revision didn’t go as planned',
      script: 'One slow day does not undo all my effort. Rest helps my mind reset, and tomorrow is a fresh start.',
    ),
    SelfTalkScript(
      id: 'st-8',
      situation: 'After a tough day',
      prompt: 'When I feel tired and discouraged',
      script: 'My worth is bigger than any single exam score. I deserve kindness even on imperfect study days.',
    ),
  ];

  static const UserSettings defaultSettings = UserSettings(
    name: 'Ananya',
    greetingNote: 'Warm tea, clear desk, one gentle step at a time.',
    studyPace: StudyPace.balanced,
    themeMode: AppThemeMode.light,
    hideDayCounts: false,
    gentleReminders: true,
    reduceMotion: false,
    softChimes: false,
  );

  static List<RevisionSession> initialSessions() => const [
        RevisionSession(
          id: 's-1',
          title: 'Cell respiration diagram walkthrough',
          subject: 'Biology',
          tone: 'sage',
          day: 'Today',
          timeSlot: '09:30 AM',
          durationMinutes: 25,
          energy: 'Light',
          completed: true,
          note: 'Sketch the three stages loosely without memorizing every label yet.',
        ),
        RevisionSession(
          id: 's-2',
          title: 'Integration by substitution — 4 gentle problems',
          subject: 'Calculus',
          tone: 'blue',
          day: 'Today',
          timeSlot: '11:00 AM',
          durationMinutes: 35,
          energy: 'Steady',
          completed: false,
          note: 'Stop after four problems and check the steps calmly with water beside you.',
        ),
        RevisionSession(
          id: 's-3',
          title: 'Key themes in Chapter 4: Post-war diplomacy',
          subject: 'Modern History',
          tone: 'lavender',
          day: 'Today',
          timeSlot: '03:00 PM',
          durationMinutes: 25,
          energy: 'Light',
          completed: false,
          note: 'Write a 3-bullet summary in your own voice instead of copying paragraphs.',
        ),
        RevisionSession(
          id: 's-4',
          title: 'Short essay outline & comforting tea break',
          subject: 'Literature',
          tone: 'sand',
          day: 'Today',
          timeSlot: '05:15 PM',
          durationMinutes: 20,
          energy: 'Light',
          completed: false,
          note: 'Only map the intro claim and two quotes today. Editing waits for tomorrow.',
        ),
        RevisionSession(
          id: 's-5',
          title: 'Genetics vocabulary flashcards (slow pace)',
          subject: 'Biology',
          tone: 'sage',
          day: 'Tomorrow',
          timeSlot: '10:00 AM',
          durationMinutes: 25,
          energy: 'Light',
          completed: false,
          note: 'Review cards you already feel comfortable with first to build confidence.',
        ),
        RevisionSession(
          id: 's-6',
          title: 'Past paper Section A — untimed reading',
          subject: 'Calculus',
          tone: 'blue',
          day: 'Tomorrow',
          timeSlot: '02:00 PM',
          durationMinutes: 40,
          energy: 'Deep Focus',
          completed: false,
          note: 'Read every question slowly with no stopwatch today. Focus on patterns.',
        ),
        RevisionSession(
          id: 's-7',
          title: 'Poetry annotation — imagery & tone',
          subject: 'Literature',
          tone: 'sand',
          day: 'This Week',
          timeSlot: 'Thu · 04:00 PM',
          durationMinutes: 30,
          energy: 'Steady',
          completed: false,
          note: 'Highlight just two favorite lines per stanza and note what they evoke.',
        ),
        RevisionSession(
          id: 's-8',
          title: 'Timeline recap with quiet ambient music',
          subject: 'Modern History',
          tone: 'lavender',
          day: 'This Week',
          timeSlot: 'Fri · 11:00 AM',
          durationMinutes: 25,
          energy: 'Light',
          completed: false,
          note: 'Keep the timeline to the 8 main turning points — clarity over clutter.',
        ),
      ];

  static const List<UpcomingExam> initialExams = [
    UpcomingExam(
      id: 'ex-1',
      subject: 'Biology',
      topic: 'Cell Systems & Genetics',
      dateLabel: 'Tue, Jan 6',
      daysAway: 12,
      tone: 'sage',
      comfortPercent: 74,
      comfortLabel: 'Growing comfortable',
      notes: 'Focus on clean sketches for cell respiration before memorizing labels.',
      topics: [
        ExamTopic(id: 'ex-1-t1', title: 'Cell respiration stages', effortMinutes: 25, effortLabel: 'Light', completed: true),
        ExamTopic(id: 'ex-1-t2', title: 'Mitosis vs meiosis', effortMinutes: 30, effortLabel: 'Steady', completed: true),
        ExamTopic(id: 'ex-1-t3', title: 'Mendelian genetics ratios', effortMinutes: 35, effortLabel: 'Steady', completed: false),
      ],
    ),
    UpcomingExam(
      id: 'ex-2',
      subject: 'Calculus',
      topic: 'Integrals & Applications',
      dateLabel: 'Fri, Jan 9',
      daysAway: 15,
      tone: 'blue',
      comfortPercent: 58,
      comfortLabel: 'Building steadily',
      notes: 'Do 3–4 practice problems untimed first so patterns click calmly.',
      topics: [
        ExamTopic(id: 'ex-2-t1', title: 'Integration by substitution', effortMinutes: 35, effortLabel: 'Steady', completed: true),
        ExamTopic(id: 'ex-2-t2', title: 'Area between curves', effortMinutes: 45, effortLabel: 'Deep', completed: false),
        ExamTopic(id: 'ex-2-t3', title: 'Definite integral properties', effortMinutes: 25, effortLabel: 'Light', completed: false),
      ],
    ),
    UpcomingExam(
      id: 'ex-3',
      subject: 'Modern History',
      topic: '20th Century Turning Points',
      dateLabel: 'Mon, Jan 12',
      daysAway: 18,
      tone: 'lavender',
      comfortPercent: 66,
      comfortLabel: 'Taking shape nicely',
      notes: 'Stick to the 8 key turning points instead of re-reading every page.',
      topics: [
        ExamTopic(id: 'ex-3-t1', title: 'Post-war diplomacy themes', effortMinutes: 25, effortLabel: 'Light', completed: true),
        ExamTopic(id: 'ex-3-t2', title: 'Economic recovery timeline', effortMinutes: 30, effortLabel: 'Steady', completed: true),
        ExamTopic(id: 'ex-3-t3', title: 'Primary source analysis tips', effortMinutes: 20, effortLabel: 'Light', completed: false),
      ],
    ),
    UpcomingExam(
      id: 'ex-4',
      subject: 'Literature',
      topic: 'Modernist Prose & Poetry',
      dateLabel: 'Thu, Jan 15',
      daysAway: 21,
      tone: 'sand',
      comfortPercent: 79,
      comfortLabel: 'Feeling grounded',
      notes: 'Collect two short favorite quotes per poem for easy recall.',
      topics: [
        ExamTopic(id: 'ex-4-t1', title: 'Imagery & tone annotations', effortMinutes: 25, effortLabel: 'Light', completed: true),
        ExamTopic(id: 'ex-4-t2', title: 'Comparative essay outline', effortMinutes: 35, effortLabel: 'Steady', completed: true),
      ],
    ),
  ];

  static List<MoodCheckIn> initialMoodLogs() => const [
        MoodCheckIn(
          id: 'm-1',
          moodId: 'steady',
          label: 'Steady',
          dateLabel: 'Today · Morning',
          note: 'Had breakfast before opening notes. Brain feels clearer than yesterday.',
        ),
        MoodCheckIn(
          id: 'm-2',
          moodId: 'anxious',
          label: 'Tense',
          dateLabel: 'Yesterday · Evening',
          note: 'Felt worried about Calculus proofs, then did 4-7-8 breathing and stopped on time.',
        ),
        MoodCheckIn(
          id: 'm-3',
          moodId: 'calm',
          label: 'Calm',
          dateLabel: '2 days ago',
          note: 'Short outdoor walk between Biology and History made a real difference.',
        ),
        MoodCheckIn(
          id: 'm-4',
          moodId: 'hopeful',
          label: 'Hopeful',
          dateLabel: '3 days ago',
          note: 'Finished my essay mind-map cleanly without rushing.',
        ),
      ];

  static List<CalmActivityLog> initialCalmLogs() => const [
        CalmActivityLog(
          id: 'c-1',
          toolName: 'Box Breathing',
          durationMinutes: 4,
          dateLabel: 'Today',
          tone: 'blue',
        ),
        CalmActivityLog(
          id: 'c-2',
          toolName: '4–7–8 Unwind',
          durationMinutes: 6,
          dateLabel: 'Yesterday',
          tone: 'lavender',
        ),
        CalmActivityLog(
          id: 'c-3',
          toolName: '5–4–3–2–1 Grounding',
          durationMinutes: 5,
          dateLabel: '2 days ago',
          tone: 'sage',
        ),
      ];

  static List<WeeklyRhythmPoint> initialWeeklyRhythm() => const [
        WeeklyRhythmPoint(day: 'Mon', studyMinutes: 75, calmMinutes: 12),
        WeeklyRhythmPoint(day: 'Tue', studyMinutes: 90, calmMinutes: 15),
        WeeklyRhythmPoint(day: 'Wed', studyMinutes: 60, calmMinutes: 18),
        WeeklyRhythmPoint(day: 'Thu', studyMinutes: 105, calmMinutes: 14),
        WeeklyRhythmPoint(day: 'Fri', studyMinutes: 80, calmMinutes: 16),
        WeeklyRhythmPoint(day: 'Sat', studyMinutes: 45, calmMinutes: 20),
        WeeklyRhythmPoint(day: 'Sun', studyMinutes: 25, calmMinutes: 10),
      ];
}
