import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/seed_data.dart';
import '../models/exam_calm_models.dart';
import 'countdown_plan_generator.dart';

class ExamCalmState extends ChangeNotifier {
  static const _storageKey = 'examcalm_flutter_state_v1';

  ExamCalmState({bool onboardingCompleted = false, bool emptyExams = false}) {
    _sessions = emptyExams ? [] : List.of(SeedData.initialSessions());
    _exams = emptyExams ? [] : List.of(SeedData.initialExams);
    _moodLogs = List.of(SeedData.initialMoodLogs());
    _calmLogs = List.of(SeedData.initialCalmLogs());
    _weeklyRhythm = List.of(SeedData.initialWeeklyRhythm());
    if (onboardingCompleted) {
      _settings = _settings.copyWith(hasCompletedOnboarding: true);
    }
  }

  static const List<String> breakSuggestions = [
    'Sip a slow glass of water and relax your jaw.',
    'Look 20 feet away from your screen for 20 quiet seconds.',
    'Roll your shoulders back gently three times and stretch your neck.',
    'Take two slow exhales — let your hands rest open on your lap.',
    'Stand up, step by a window, and notice the light outside.',
  ];

  late List<RevisionSession> _sessions;
  late List<UpcomingExam> _exams;
  late List<MoodCheckIn> _moodLogs;
  late List<CalmActivityLog> _calmLogs;
  late List<WeeklyRhythmPoint> _weeklyRhythm;
  List<StudySessionLog> _studySessionLogs = const [
    StudySessionLog(
      id: 'sl-seed-1',
      title: 'Cell respiration diagram walkthrough',
      subject: 'Biology',
      durationMinutes: 25,
      dateLabel: 'Today · Morning',
      tone: 'sage',
      completedTask: true,
    ),
  ];
  StudyTimerSnapshot _studyTimer = const StudyTimerSnapshot();
  Timer? _studyTicker;
  Map<String, CountdownPlan> _countdownPlans = {};
  String? _selectedCountdownExamId;
  Set<String> _favoriteScriptIds = {'st-1', 'st-5'};
  List<SelfTalkScript> _customScripts = [];
  List<WorryActionCard> _worryActionCards = [];
  String _todayMood = 'steady';
  int _completedGroundingCount = 2;
  UserSettings _settings = SeedData.defaultSettings;
  NavSection _activeSection = NavSection.home;
  CalmToolTab _activeCalmTab = CalmToolTab.breathing;
  PlannerTab _activePlannerTab = PlannerTab.routine;
  int _reassuranceIndex = 0;
  bool _isHydrating = false;
  String? _storageNotice;

  bool get isHydrating => _isHydrating;
  String? get storageNotice => _storageNotice;

  void dismissStorageNotice() {
    _storageNotice = null;
    notifyListeners();
  }

  List<RevisionSession> get sessions => List.unmodifiable(_sessions);
  List<UpcomingExam> get exams => List.unmodifiable(_exams);
  List<MoodCheckIn> get moodLogs => List.unmodifiable(_moodLogs);
  List<CalmActivityLog> get calmLogs => List.unmodifiable(_calmLogs);
  List<StudySessionLog> get studySessionLogs =>
      List.unmodifiable(_studySessionLogs);
  StudyTimerSnapshot get studyTimer => _studyTimer;
  List<WeeklyRhythmPoint> get weeklyRhythm => List.unmodifiable(_weeklyRhythm);

  String get currentBreakSuggestion =>
      breakSuggestions[_studyTimer.breakSuggestionIndex % breakSuggestions.length];

  @override
  void dispose() {
    _studyTicker?.cancel();
    super.dispose();
  }
  Map<String, CountdownPlan> get countdownPlans =>
      Map.unmodifiable(_countdownPlans);
  String? get selectedCountdownExamId => _selectedCountdownExamId;
  Set<String> get favoriteScriptIds => Set.unmodifiable(_favoriteScriptIds);
  List<SelfTalkScript> get customScripts => List.unmodifiable(_customScripts);
  List<SelfTalkScript> get allSelfTalkScripts => [
        ..._customScripts,
        ...SeedData.defaultSelfTalkScripts,
      ];
  List<WorryActionCard> get worryActionCards =>
      List.unmodifiable(_worryActionCards);
  String get todayMood => _todayMood;
  int get completedGroundingCount => _completedGroundingCount;
  UserSettings get settings => _settings;
  NavSection get activeSection => _activeSection;
  CalmToolTab get activeCalmTab => _activeCalmTab;
  PlannerTab get activePlannerTab => _activePlannerTab;
  int get reassuranceIndex => _reassuranceIndex;

  /// Next closest upcoming exam, or null when no exam has been added.
  UpcomingExam? get nextExam {
    if (_exams.isEmpty) return null;
    final sorted = List<UpcomingExam>.of(_exams)
      ..sort((a, b) => a.daysAway.compareTo(b.daysAway));
    return sorted.first;
  }

  /// Active exam shown in the countdown planner (falls back to closest upcoming exam).
  UpcomingExam? get selectedCountdownExam {
    if (_exams.isEmpty) return null;
    if (_selectedCountdownExamId != null) {
      final match =
          _exams.where((e) => e.id == _selectedCountdownExamId).firstOrNull;
      if (match != null) return match;
    }
    return nextExam;
  }

  CountdownPlan? countdownPlanFor(String examId) => _countdownPlans[examId];

  bool isCountdownPlanStale(UpcomingExam exam) {
    final plan = _countdownPlans[exam.id];
    if (plan == null) return false;
    return plan.topicSignature != CountdownPlanGenerator.signatureFor(exam);
  }

  /// Today's next uncompleted task from countdown plans (prioritizing next exam).
  CountdownPlanTask? get todaysNextCountdownTask {
    final todayKey = CountdownPlanTask.dateKey(DateTime.now());
    final preferredExam = nextExam;
    if (preferredExam != null) {
      final preferredPlan = _countdownPlans[preferredExam.id];
      if (preferredPlan != null) {
        final task = preferredPlan.tasks
            .where((t) => t.dateIso == todayKey && !t.completed)
            .firstOrNull;
        if (task != null) return task;
      }
    }
    for (final plan in _countdownPlans.values) {
      final task = plan.tasks
          .where((t) => t.dateIso == todayKey && !t.completed)
          .firstOrNull;
      if (task != null) return task;
    }
    return null;
  }

  /// All countdown plan tasks scheduled for today across all exams.
  List<CountdownPlanTask> get todaysCountdownTasks {
    final todayKey = CountdownPlanTask.dateKey(DateTime.now());
    final list = <CountdownPlanTask>[];
    for (final plan in _countdownPlans.values) {
      list.addAll(plan.tasks.where((t) => t.dateIso == todayKey));
    }
    return list;
  }

  ThemeMode get flutterThemeMode {
    switch (_settings.themeMode) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.evening:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }

  Future<void> loadFromDisk() async {
    _isHydrating = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) {
        _isHydrating = false;
        notifyListeners();
        return;
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;

      if (map['sessions'] is List) {
        _sessions = (map['sessions'] as List)
            .map((e) => RevisionSession.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (map['exams'] is List) {
        _exams = (map['exams'] as List).map((e) {
          final parsed =
              UpcomingExam.fromJson(Map<String, dynamic>.from(e as Map));
          if (parsed.examDateIso != null) {
            final iso = DateTime.tryParse(parsed.examDateIso!);
            if (iso != null) {
              return parsed.copyWith(daysAway: _daysUntil(iso));
            }
          }
          return parsed;
        }).toList();
      }
      if (map['moodLogs'] is List) {
        _moodLogs = (map['moodLogs'] as List)
            .map((e) => MoodCheckIn.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (map['calmLogs'] is List) {
        _calmLogs = (map['calmLogs'] as List)
            .map((e) => CalmActivityLog.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (map['weeklyRhythm'] is List) {
        _weeklyRhythm = (map['weeklyRhythm'] as List)
            .map((e) =>
                WeeklyRhythmPoint.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (map['settings'] is Map) {
        _settings = UserSettings.fromJson(
          Map<String, dynamic>.from(map['settings'] as Map),
        );
      }
      if (map['countdownPlans'] is Map) {
        final rawPlans = Map<String, dynamic>.from(map['countdownPlans'] as Map);
        _countdownPlans = rawPlans.map(
          (k, v) => MapEntry(
            k,
            CountdownPlan.fromJson(Map<String, dynamic>.from(v as Map)),
          ),
        );
      }
      if (map['studySessionLogs'] is List) {
        _studySessionLogs = (map['studySessionLogs'] as List)
            .map((e) => StudySessionLog.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (map['studyTimer'] is Map) {
        _studyTimer = StudyTimerSnapshot.fromJson(
          Map<String, dynamic>.from(map['studyTimer'] as Map),
        );
        _reconcileTimerAfterReload();
      }
      if (map['favoriteScriptIds'] is List) {
        _favoriteScriptIds = (map['favoriteScriptIds'] as List)
            .map((e) => e.toString())
            .toSet();
      }
      if (map['customScripts'] is List) {
        _customScripts = (map['customScripts'] as List)
            .map((e) => SelfTalkScript.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      if (map['worryActionCards'] is List) {
        _worryActionCards = (map['worryActionCards'] as List)
            .map((e) => WorryActionCard.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      _selectedCountdownExamId = map['selectedCountdownExamId'] as String?;
      _todayMood = (map['todayMood'] as String?) ?? 'steady';
      _completedGroundingCount = (map['completedGroundingCount'] as int?) ?? 2;
      _storageNotice = null;
    } catch (_) {
      _storageNotice =
          'We couldn’t read your previous saved notes, so a gentle fresh copy is open for now.';
    } finally {
      _isHydrating = false;
      notifyListeners();
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'sessions': _sessions.map((e) => e.toJson()).toList(),
        'exams': _exams.map((e) => e.toJson()).toList(),
        'moodLogs': _moodLogs.map((e) => e.toJson()).toList(),
        'calmLogs': _calmLogs.map((e) => e.toJson()).toList(),
        'weeklyRhythm': _weeklyRhythm.map((e) => e.toJson()).toList(),
        'studySessionLogs': _studySessionLogs.map((e) => e.toJson()).toList(),
        'studyTimer': _studyTimer.toJson(),
        'settings': _settings.toJson(),
        'countdownPlans': _countdownPlans.map((k, v) => MapEntry(k, v.toJson())),
        'selectedCountdownExamId': _selectedCountdownExamId,
        'favoriteScriptIds': _favoriteScriptIds.toList(),
        'customScripts': _customScripts.map((e) => e.toJson()).toList(),
        'worryActionCards': _worryActionCards.map((e) => e.toJson()).toList(),
        'todayMood': _todayMood,
        'completedGroundingCount': _completedGroundingCount,
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {
      // Gracefully ignore storage failures in sandboxed/test contexts.
    }
  }

  void navigate(NavSection section) {
    if (_activeSection == section) return;
    _activeSection = section;
    notifyListeners();
  }

  void openCalmTool(CalmToolTab tab) {
    _activeCalmTab = tab;
    _activeSection = NavSection.calmTools;
    notifyListeners();
  }

  void setCalmTab(CalmToolTab tab) {
    if (_activeCalmTab == tab) return;
    _activeCalmTab = tab;
    notifyListeners();
  }

  void openPlannerTab(PlannerTab tab) {
    _activePlannerTab = tab;
    _activeSection = NavSection.planner;
    notifyListeners();
  }

  void setPlannerTab(PlannerTab tab) {
    if (_activePlannerTab == tab) return;
    _activePlannerTab = tab;
    notifyListeners();
  }

  int _daysUntil(DateTime examDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(examDate.year, examDate.month, examDate.day);
    return target.difference(today).inDays.clamp(0, 365);
  }

  void addExam({
    required String subject,
    required DateTime examDate,
    List<String> topics = const [],
    String notes = '',
  }) {
    final cleanSubject = subject.trim();
    if (cleanSubject.isEmpty) return;
    final daysAway = _daysUntil(examDate);
    final tone = SeedData.subjectTones[cleanSubject] ?? 'lavender';
    final cleanTopics = topics.map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    final examTopics = [
      for (var i = 0; i < cleanTopics.length; i++)
        ExamTopic(
          id: 't-$nowUs-$i',
          title: cleanTopics[i],
          effortMinutes: _settings.preferredSessionMinutes,
          effortLabel: _effortLabelForMinutes(_settings.preferredSessionMinutes),
        ),
    ];

    final exam = UpcomingExam(
      id: 'ex-$nowUs',
      subject: cleanSubject,
      topic: cleanTopics.isEmpty ? 'Core revision topics' : cleanTopics.join(', '),
      dateLabel: _formatExamDate(examDate),
      daysAway: daysAway,
      tone: tone,
      comfortPercent: 20,
      comfortLabel: 'Just getting started',
      examDateIso: examDate.toIso8601String(),
      notes: notes.trim(),
      topics: examTopics,
    );
    _exams = [
      exam,
      ..._exams.where((e) => e.subject.toLowerCase() != cleanSubject.toLowerCase()),
    ];
    if (examTopics.isNotEmpty) {
      _sessions = [
        RevisionSession(
          id: 's-ex-$nowUs',
          title: '$cleanSubject — ${examTopics.first.title}',
          subject: cleanSubject,
          tone: tone,
          day: 'Today',
          timeSlot: 'Flexible',
          durationMinutes: _settings.preferredSessionMinutes,
          energy: 'Light',
          completed: false,
          note: 'Follow with a ${_settings.preferredBreakMinutes}m calm break.',
        ),
        ..._sessions,
      ];
    }
    notifyListeners();
    _save();
  }

  void updateExam({
    required String id,
    required String subject,
    required DateTime examDate,
    String notes = '',
  }) {
    final cleanSubject = subject.trim();
    if (cleanSubject.isEmpty) return;
    final tone = SeedData.subjectTones[cleanSubject] ?? 'lavender';
    String? previousSubject;

    _exams = _exams.map((exam) {
      if (exam.id != id) return exam;
      previousSubject = exam.subject;
      return exam.copyWith(
        subject: cleanSubject,
        dateLabel: _formatExamDate(examDate),
        daysAway: _daysUntil(examDate),
        tone: tone,
        examDateIso: examDate.toIso8601String(),
        notes: notes.trim(),
      );
    }).toList();

    // Keep linked Planner sessions & idle timer in sync when subject name changes
    if (previousSubject != null && previousSubject != cleanSubject) {
      _sessions = _sessions.map((s) {
        if (s.subject != previousSubject) return s;
        return RevisionSession(
          id: s.id,
          title: s.title.startsWith('$previousSubject — ')
              ? s.title.replaceFirst('$previousSubject — ', '$cleanSubject — ')
              : s.title,
          subject: cleanSubject,
          tone: tone,
          day: s.day,
          timeSlot: s.timeSlot,
          durationMinutes: s.durationMinutes,
          energy: s.energy,
          completed: s.completed,
          note: s.note,
        );
      }).toList();

      if (_studyTimer.linkedExamId == id) {
        _studyTimer = _studyTimer.copyWith(
          linkedSubject: cleanSubject,
          linkedTone: tone,
        );
      }

      // Reflect renamed subject inside any existing countdown plan tasks too
      // (topicSignature remains unchanged so the Update Plan banner still prompts gently)
      final existingPlan = _countdownPlans[id];
      if (existingPlan != null) {
        _countdownPlans = {
          ..._countdownPlans,
          id: CountdownPlan(
            examId: existingPlan.examId,
            examSubject: cleanSubject,
            examDateIso: existingPlan.examDateIso,
            dailyLimitMinutes: existingPlan.dailyLimitMinutes,
            generatedAtIso: existingPlan.generatedAtIso,
            capacityMinutes: existingPlan.capacityMinutes,
            requestedMinutes: existingPlan.requestedMinutes,
            unscheduledMinutes: existingPlan.unscheduledMinutes,
            isTight: existingPlan.isTight,
            isAdjustedPlan: existingPlan.isAdjustedPlan,
            adjustmentNote: existingPlan.adjustmentNote,
            topicSignature: existingPlan.topicSignature,
            tasks: existingPlan.tasks
                .map(
                  (t) => CountdownPlanTask(
                    id: t.id,
                    examId: t.examId,
                    topicId: t.topicId,
                    subject: cleanSubject,
                    title: t.title,
                    tone: tone,
                    dateIso: t.dateIso,
                    durationMinutes: t.durationMinutes,
                    kind: t.kind,
                    completed: t.completed,
                    note: t.note,
                  ),
                )
                .toList(),
          ),
        };
      }
    }

    notifyListeners();
    _save();
  }

  void deleteExam(String id) {
    final target = _exams.where((e) => e.id == id).firstOrNull;
    _exams = _exams.where((e) => e.id != id).toList();
    _countdownPlans = Map.of(_countdownPlans)..remove(id);
    if (_selectedCountdownExamId == id) {
      _selectedCountdownExamId = null;
    }
    if (target != null) {
      _sessions = _sessions.where((s) => s.subject != target.subject).toList();
    }
    notifyListeners();
    _save();
  }

  void selectCountdownExam(String examId) {
    if (_selectedCountdownExamId == examId) return;
    _selectedCountdownExamId = examId;
    notifyListeners();
    _save();
  }

  CountdownPlan? generateCountdownPlan(
    String examId, {
    int? dailyLimitMinutes,
    bool adjustedForTightTime = false,
  }) {
    final exam = _exams.where((e) => e.id == examId).firstOrNull;
    if (exam == null) return null;
    final limit = dailyLimitMinutes ?? _settings.dailyStudyMinutes;
    if (dailyLimitMinutes != null && dailyLimitMinutes != _settings.dailyStudyMinutes) {
      _settings = _settings.copyWith(dailyStudyMinutes: dailyLimitMinutes);
    }
    final plan = CountdownPlanGenerator.generate(
      exam: exam,
      dailyLimitMinutes: limit,
      preferredBreakMinutes: _settings.preferredBreakMinutes,
      adjustedForTightTime: adjustedForTightTime,
    );
    _countdownPlans = {
      ..._countdownPlans,
      exam.id: plan,
    };
    _selectedCountdownExamId = exam.id;
    notifyListeners();
    _save();
    return plan;
  }

  bool toggleCountdownTaskCompleted(String examId, String taskId) {
    final plan = _countdownPlans[examId];
    if (plan == null) return false;
    bool nowDone = false;
    String? linkedTopicId;

    final updatedTasks = plan.tasks.map((t) {
      if (t.id != taskId) return t;
      nowDone = !t.completed;
      linkedTopicId = t.topicId;
      return t.copyWith(completed: nowDone);
    }).toList();

    _countdownPlans = {
      ..._countdownPlans,
      examId: plan.copyWith(tasks: updatedTasks),
    };

    // Keep linked exam topic in sync so Home, Exams & Progress stay accurate
    if (linkedTopicId != null) {
      _exams = _exams.map((exam) {
        if (exam.id != examId) return exam;
        final updatedTopics = exam.topics.map((topic) {
          if (topic.id != linkedTopicId) return topic;
          return topic.copyWith(completed: nowDone);
        }).toList();
        return exam.copyWith(topics: updatedTopics);
      }).toList();
    }

    notifyListeners();
    _save();
    return nowDone;
  }

  /// Moves a task to [newDate]. Returns true if within daily limit, false if gently over limit.
  bool moveCountdownTaskToDate(String examId, String taskId, DateTime newDate) {
    final plan = _countdownPlans[examId];
    if (plan == null) return true;
    final targetTask = plan.tasks.where((t) => t.id == taskId).firstOrNull;
    if (targetTask == null) return true;

    final newKey = CountdownPlanTask.dateKey(newDate);
    final usedOnTarget = plan.tasks
        .where((t) => t.dateIso == newKey && t.id != taskId)
        .fold<int>(0, (sum, t) => sum + t.durationMinutes);
    final fitsWithinLimit =
        usedOnTarget + targetTask.durationMinutes <= plan.dailyLimitMinutes;

    final updatedTasks = plan.tasks
        .map((t) => t.id == taskId ? t.copyWith(dateIso: newKey) : t)
        .toList()
      ..sort((a, b) {
        final dateCmp = a.dateIso.compareTo(b.dateIso);
        if (dateCmp != 0) return dateCmp;
        if (a.kind != b.kind) return a.kind == 'study' ? -1 : 1;
        return a.id.compareTo(b.id);
      });

    _countdownPlans = {
      ..._countdownPlans,
      examId: plan.copyWith(tasks: updatedTasks),
    };
    notifyListeners();
    _save();
    return fitsWithinLimit;
  }

  void addTopicToExam(
    String examId, {
    required String title,
    required int effortMinutes,
    required String effortLabel,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    final topic = ExamTopic(
      id: 't-${DateTime.now().microsecondsSinceEpoch}',
      title: cleanTitle,
      effortMinutes: effortMinutes,
      effortLabel: effortLabel,
    );
    _exams = _exams.map((exam) {
      if (exam.id != examId) return exam;
      final updatedTopics = [...exam.topics, topic];
      return exam.copyWith(
        topics: updatedTopics,
        topic: updatedTopics.map((t) => t.title).join(', '),
      );
    }).toList();
    notifyListeners();
    _save();
  }

  void updateTopicInExam(
    String examId, {
    required String topicId,
    required String title,
    required int effortMinutes,
    required String effortLabel,
    required bool completed,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    _exams = _exams.map((exam) {
      if (exam.id != examId) return exam;
      final updatedTopics = exam.topics.map((t) {
        if (t.id != topicId) return t;
        return t.copyWith(
          title: cleanTitle,
          effortMinutes: effortMinutes,
          effortLabel: effortLabel,
          completed: completed,
        );
      }).toList();
      return exam.copyWith(
        topics: updatedTopics,
        topic: updatedTopics.map((t) => t.title).join(', '),
      );
    }).toList();
    notifyListeners();
    _save();
  }

  bool toggleTopicCompleted(String examId, String topicId) {
    bool nowDone = false;
    _exams = _exams.map((exam) {
      if (exam.id != examId) return exam;
      final updatedTopics = exam.topics.map((t) {
        if (t.id != topicId) return t;
        nowDone = !t.completed;
        return t.copyWith(completed: nowDone);
      }).toList();
      return exam.copyWith(topics: updatedTopics);
    }).toList();

    // Sync matching countdown plan task if present
    final plan = _countdownPlans[examId];
    if (plan != null) {
      final updatedTasks = plan.tasks
          .map((t) => t.topicId == topicId ? t.copyWith(completed: nowDone) : t)
          .toList();
      _countdownPlans = {
        ..._countdownPlans,
        examId: plan.copyWith(tasks: updatedTasks),
      };
    }

    notifyListeners();
    _save();
    return nowDone;
  }

  void deleteTopicFromExam(String examId, String topicId) {
    _exams = _exams.map((exam) {
      if (exam.id != examId) return exam;
      final updatedTopics = exam.topics.where((t) => t.id != topicId).toList();
      return exam.copyWith(
        topics: updatedTopics,
        topic: updatedTopics.isEmpty
            ? 'Core revision topics'
            : updatedTopics.map((t) => t.title).join(', '),
      );
    }).toList();
    notifyListeners();
    _save();
  }

  void scheduleTopicInPlanner(UpcomingExam exam, ExamTopic topic) {
    final session = RevisionSession(
      id: 's-top-${DateTime.now().microsecondsSinceEpoch}',
      title: '${exam.subject} — ${topic.title}',
      subject: exam.subject,
      tone: exam.tone,
      day: 'Today',
      timeSlot: 'Flexible',
      durationMinutes: topic.effortMinutes,
      energy: topic.effortLabel == 'Deep' ? 'Deep Focus' : topic.effortLabel,
      completed: topic.completed,
      note: 'From your ${exam.subject} exam topics. Follow with a ${_settings.preferredBreakMinutes}m break.',
    );
    _sessions = [session, ..._sessions];
    notifyListeners();
    _save();
  }

  static String _effortLabelForMinutes(int minutes) {
    if (minutes <= 20) return 'Light';
    if (minutes >= 45) return 'Deep';
    return 'Steady';
  }

  void clearExamsForEmptyStatePreview() {
    _exams = [];
    notifyListeners();
    _save();
  }

  void nextReassurance() {
    _reassuranceIndex = (_reassuranceIndex + 1) % SeedData.dailyReassurances.length;
    notifyListeners();
  }

  bool toggleSession(String id) {
    bool nowCompleted = false;
    _sessions = _sessions.map((s) {
      if (s.id != id) return s;
      nowCompleted = !s.completed;
      return s.copyWith(completed: nowCompleted);
    }).toList();
    notifyListeners();
    _save();
    return nowCompleted;
  }

  void addSession({
    required String title,
    required String subject,
    required String day,
    required String timeSlot,
    required int durationMinutes,
    required String energy,
    required String note,
  }) {
    final session = RevisionSession(
      id: 's-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      subject: subject,
      tone: SeedData.subjectTones[subject] ?? 'lavender',
      day: day,
      timeSlot: timeSlot.isEmpty ? 'Flexible' : timeSlot,
      durationMinutes: durationMinutes,
      energy: energy,
      completed: false,
      note: note.isEmpty ? 'Take this gently with a short pause afterward.' : note,
    );
    _sessions = [session, ..._sessions];
    notifyListeners();
    _save();
  }

  void deleteSession(String id) {
    _sessions = _sessions.where((s) => s.id != id).toList();
    notifyListeners();
    _save();
  }

  void moveSessionToDay(String id, String day) {
    _sessions = _sessions
        .map((s) => s.id == id ? s.copyWith(day: day, completed: false) : s)
        .toList();
    notifyListeners();
    _save();
  }

  void setTodayMood(String moodId, {String note = ''}) {
    _todayMood = moodId;
    final meta = SeedData.moodOptions.firstWhere(
      (m) => m.id == moodId,
      orElse: () => SeedData.moodOptions[1],
    );
    final trimmed = note.trim();
    _moodLogs = [
      MoodCheckIn(
        id: 'm-${DateTime.now().microsecondsSinceEpoch}',
        moodId: moodId,
        label: meta.label,
        dateLabel: 'Just now',
        note: trimmed.isEmpty ? meta.supportText : trimmed,
      ),
      ..._moodLogs.take(7),
    ];
    notifyListeners();
    _save();
  }

  void logCalmActivity({
    required String toolName,
    required int durationMinutes,
    required String tone,
  }) {
    _calmLogs = [
      CalmActivityLog(
        id: 'c-${DateTime.now().microsecondsSinceEpoch}',
        toolName: toolName,
        durationMinutes: durationMinutes,
        dateLabel: 'Just now',
        tone: tone,
      ),
      ..._calmLogs.take(7),
    ];
    if (_weeklyRhythm.isNotEmpty) {
      final last = _weeklyRhythm.last;
      _weeklyRhythm = [
        ..._weeklyRhythm.sublist(0, _weeklyRhythm.length - 1),
        last.copyWith(calmMinutes: last.calmMinutes + durationMinutes),
      ];
    }
    notifyListeners();
    _save();
  }

  void incrementGroundingCount() {
    _completedGroundingCount += 1;
    notifyListeners();
    _save();
  }

  // ---------- Positive Self-Talk ----------

  bool toggleFavoriteScript(String id) {
    final next = Set<String>.of(_favoriteScriptIds);
    final added = next.add(id);
    if (!added) next.remove(id);
    _favoriteScriptIds = next;
    notifyListeners();
    _save();
    return added;
  }

  void addCustomScript({
    required String situation,
    required String prompt,
    required String script,
  }) {
    final cleanScript = script.trim();
    if (cleanScript.isEmpty) return;
    final entry = SelfTalkScript(
      id: 'st-custom-${DateTime.now().microsecondsSinceEpoch}',
      situation: situation,
      prompt: prompt.trim().isEmpty ? 'My personal reminder' : prompt.trim(),
      script: cleanScript,
      isCustom: true,
    );
    _customScripts = [entry, ..._customScripts];
    notifyListeners();
    _save();
  }

  void updateCustomScript({
    required String id,
    required String situation,
    required String prompt,
    required String script,
  }) {
    final cleanScript = script.trim();
    if (cleanScript.isEmpty) return;
    _customScripts = _customScripts.map((s) {
      if (s.id != id) return s;
      return s.copyWith(
        situation: situation,
        prompt: prompt.trim().isEmpty ? 'My personal reminder' : prompt.trim(),
        script: cleanScript,
      );
    }).toList();
    notifyListeners();
    _save();
  }

  void deleteCustomScript(String id) {
    _customScripts = _customScripts.where((s) => s.id != id).toList();
    _favoriteScriptIds = Set<String>.of(_favoriteScriptIds)..remove(id);
    notifyListeners();
    _save();
  }

  // ---------- Worry-to-Plan Converter ----------

  WorryActionCard addWorryActionCard({
    required String worry,
    required String inMyControl,
    required String nextAction,
    int durationMinutes = 15,
  }) {
    final card = WorryActionCard(
      id: 'wa-${DateTime.now().microsecondsSinceEpoch}',
      worry: worry.trim(),
      inMyControl: inMyControl.trim(),
      nextAction: nextAction.trim(),
      durationMinutes: durationMinutes,
      createdAtLabel: 'Just now',
    );
    _worryActionCards = [card, ..._worryActionCards];
    notifyListeners();
    _save();
    return card;
  }

  bool toggleWorryActionCompleted(String id) {
    bool nowDone = false;
    _worryActionCards = _worryActionCards.map((c) {
      if (c.id != id) return c;
      nowDone = !c.completed;
      return c.copyWith(completed: nowDone);
    }).toList();
    notifyListeners();
    _save();
    return nowDone;
  }

  void deleteWorryActionCard(String id) {
    _worryActionCards = _worryActionCards.where((c) => c.id != id).toList();
    notifyListeners();
    _save();
  }

  void addWorryActionToPlanner(String id) {
    final card = _worryActionCards.where((c) => c.id == id).firstOrNull;
    if (card == null) return;
    final subject = nextExam?.subject ?? 'Calm Focus';
    final tone = nextExam?.tone ?? 'sage';
    addSession(
      title: card.nextAction,
      subject: subject,
      day: 'Today',
      timeSlot: 'Flexible · Gentle step',
      durationMinutes: card.durationMinutes,
      energy: 'Light',
      note: 'From Worry-to-Plan: “${card.inMyControl}” (within my control).',
    );
    // Match tone if created without an exam
    if (nextExam == null && _sessions.isNotEmpty) {
      final first = _sessions.first;
      _sessions[0] = RevisionSession(
        id: first.id,
        title: first.title,
        subject: first.subject,
        tone: tone,
        day: first.day,
        timeSlot: first.timeSlot,
        durationMinutes: first.durationMinutes,
        energy: first.energy,
        completed: first.completed,
        note: first.note,
      );
    }
    _worryActionCards = _worryActionCards
        .map((c) => c.id == id ? c.copyWith(addedToPlanner: true) : c)
        .toList();
    notifyListeners();
    _save();
  }

  // ---------- Resilient Study & Break Timer ----------

  void _ensureTicker() {
    _studyTicker?.cancel();
    _studyTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      _tickStudyTimer();
    });
  }

  void _reconcileTimerAfterReload() {
    if (!_studyTimer.isRunning || _studyTimer.endTimeEpochMs == null) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final remaining = ((_studyTimer.endTimeEpochMs! - nowMs) / 1000).ceil();
    if (remaining > 0) {
      _studyTimer = _studyTimer.copyWith(remainingSeconds: remaining);
      _ensureTicker();
    } else if (_studyTimer.phase == StudyTimerPhase.studying) {
      _completeStudySession(markTaskComplete: false);
    } else {
      // Break finished while app was closed — return gently to idle ready state
      _studyTimer = StudyTimerSnapshot(
        phase: StudyTimerPhase.idle,
        totalSeconds: _settings.preferredSessionMinutes * 60,
        remainingSeconds: _settings.preferredSessionMinutes * 60,
        breakMinutes: _settings.preferredBreakMinutes,
        breakSuggestionIndex: _studyTimer.breakSuggestionIndex,
      );
    }
  }

  void _tickStudyTimer() {
    if (!_studyTimer.isRunning || _studyTimer.endTimeEpochMs == null) {
      _studyTicker?.cancel();
      return;
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final remaining = ((_studyTimer.endTimeEpochMs! - nowMs) / 1000).ceil();
    if (remaining > 0) {
      if (remaining != _studyTimer.remainingSeconds) {
        _studyTimer = _studyTimer.copyWith(remainingSeconds: remaining);
        notifyListeners();
      }
      return;
    }
    _studyTicker?.cancel();
    if (_studyTimer.phase == StudyTimerPhase.studying) {
      _completeStudySession(markTaskComplete: false);
    } else if (_studyTimer.phase == StudyTimerPhase.onBreak) {
      logCalmActivity(
        toolName: 'Gentle study break',
        durationMinutes: _studyTimer.breakMinutes,
        tone: 'sage',
      );
      _studyTimer = _studyTimer.copyWith(
        phase: StudyTimerPhase.idle,
        totalSeconds: _settings.preferredSessionMinutes * 60,
        remainingSeconds: _settings.preferredSessionMinutes * 60,
        clearEndTime: true,
        breakSuggestionIndex:
            (_studyTimer.breakSuggestionIndex + 1) % breakSuggestions.length,
      );
      notifyListeners();
      _save();
    }
  }

  void selectTimerTask({
    String? taskId,
    String? examId,
    String? source,
    required String subject,
    required String title,
    required String tone,
    int? durationMinutes,
  }) {
    if (_studyTimer.isRunning || _studyTimer.isPaused) return;
    final mins = (durationMinutes ?? _settings.preferredSessionMinutes).clamp(5, 90);
    _studyTimer = _studyTimer.copyWith(
      phase: StudyTimerPhase.idle,
      totalSeconds: mins * 60,
      remainingSeconds: mins * 60,
      clearEndTime: true,
      breakMinutes: _settings.preferredBreakMinutes,
      linkedTaskId: taskId,
      linkedExamId: examId,
      linkedSource: source,
      clearLink: taskId == null,
      linkedSubject: subject,
      linkedTitle: title,
      linkedTone: tone,
    );
    notifyListeners();
    _save();
  }

  void adjustStudyDuration(int minutes) {
    final safeMins = minutes.clamp(5, 90);
    if (_studyTimer.phase == StudyTimerPhase.idle) {
      _studyTimer = _studyTimer.copyWith(
        totalSeconds: safeMins * 60,
        remainingSeconds: safeMins * 60,
      );
      notifyListeners();
      _save();
    }
  }

  void adjustBreakMinutes(int minutes) {
    final safeBreak = minutes.clamp(3, 30);
    _studyTimer = _studyTimer.copyWith(breakMinutes: safeBreak);
    if (_studyTimer.phase == StudyTimerPhase.onBreak ||
        _studyTimer.phase == StudyTimerPhase.pausedBreak) {
      final secs = safeBreak * 60;
      _studyTimer = _studyTimer.copyWith(
        totalSeconds: secs,
        remainingSeconds: secs,
        endTimeEpochMs: _studyTimer.phase == StudyTimerPhase.onBreak
            ? DateTime.now().millisecondsSinceEpoch + secs * 1000
            : null,
        clearEndTime: _studyTimer.phase == StudyTimerPhase.pausedBreak,
      );
    }
    notifyListeners();
    _save();
  }

  void startStudyTimer({
    int? minutes,
    String? taskId,
    String? examId,
    String? source,
    String? subject,
    String? title,
    String? tone,
  }) {
    final mins = (minutes ?? (_studyTimer.totalSeconds ~/ 60))
        .clamp(5, 90);
    final totalSecs = mins * 60;
    final endMs = DateTime.now().millisecondsSinceEpoch + totalSecs * 1000;

    _studyTimer = _studyTimer.copyWith(
      phase: StudyTimerPhase.studying,
      totalSeconds: totalSecs,
      remainingSeconds: totalSecs,
      endTimeEpochMs: endMs,
      breakMinutes: _settings.preferredBreakMinutes,
      linkedTaskId: taskId ?? _studyTimer.linkedTaskId,
      linkedExamId: examId ?? _studyTimer.linkedExamId,
      linkedSource: source ?? _studyTimer.linkedSource,
      linkedSubject: subject ?? _studyTimer.linkedSubject,
      linkedTitle: title ?? _studyTimer.linkedTitle,
      linkedTone: tone ?? _studyTimer.linkedTone,
    );
    _ensureTicker();
    notifyListeners();
    _save();
  }

  void pauseStudyTimer() {
    _studyTicker?.cancel();
    if (_studyTimer.phase == StudyTimerPhase.studying) {
      _studyTimer = _studyTimer.copyWith(
        phase: StudyTimerPhase.pausedStudy,
        clearEndTime: true,
      );
    } else if (_studyTimer.phase == StudyTimerPhase.onBreak) {
      _studyTimer = _studyTimer.copyWith(
        phase: StudyTimerPhase.pausedBreak,
        clearEndTime: true,
      );
    }
    notifyListeners();
    _save();
  }

  void resumeStudyTimer() {
    final secs = _studyTimer.remainingSeconds.clamp(1, 7200);
    final endMs = DateTime.now().millisecondsSinceEpoch + secs * 1000;
    if (_studyTimer.phase == StudyTimerPhase.pausedStudy) {
      _studyTimer = _studyTimer.copyWith(
        phase: StudyTimerPhase.studying,
        endTimeEpochMs: endMs,
      );
      _ensureTicker();
    } else if (_studyTimer.phase == StudyTimerPhase.pausedBreak) {
      _studyTimer = _studyTimer.copyWith(
        phase: StudyTimerPhase.onBreak,
        endTimeEpochMs: endMs,
      );
      _ensureTicker();
    }
    notifyListeners();
    _save();
  }

  void endStudyTimer({bool markTaskComplete = false}) {
    _studyTicker?.cancel();
    if (_studyTimer.phase == StudyTimerPhase.studying ||
        _studyTimer.phase == StudyTimerPhase.pausedStudy) {
      _completeStudySession(markTaskComplete: markTaskComplete);
    } else {
      // Ending a break gently resets timer to ready
      _studyTimer = _studyTimer.copyWith(
        phase: StudyTimerPhase.idle,
        totalSeconds: _settings.preferredSessionMinutes * 60,
        remainingSeconds: _settings.preferredSessionMinutes * 60,
        clearEndTime: true,
      );
      notifyListeners();
      _save();
    }
  }

  void _completeStudySession({required bool markTaskComplete}) {
    final elapsedSecs =
        (_studyTimer.totalSeconds - _studyTimer.remainingSeconds).clamp(0, _studyTimer.totalSeconds);
    final loggedMinutes =
        elapsedSecs >= 60 ? (elapsedSecs / 60).round() : (_studyTimer.totalSeconds ~/ 60).clamp(1, 90);

    // Log session for Progress page
    _studySessionLogs = [
      StudySessionLog(
        id: 'sl-${DateTime.now().microsecondsSinceEpoch}',
        title: _studyTimer.linkedTitle,
        subject: _studyTimer.linkedSubject,
        durationMinutes: loggedMinutes,
        dateLabel: 'Just now',
        tone: _studyTimer.linkedTone,
        linkedTaskId: _studyTimer.linkedTaskId,
        completedTask: markTaskComplete,
      ),
      ..._studySessionLogs.take(19),
    ];

    if (_weeklyRhythm.isNotEmpty) {
      final last = _weeklyRhythm.last;
      _weeklyRhythm = [
        ..._weeklyRhythm.sublist(0, _weeklyRhythm.length - 1),
        last.copyWith(studyMinutes: last.studyMinutes + loggedMinutes),
      ];
    }

    // Optionally mark the linked planner task complete
    if (markTaskComplete && _studyTimer.linkedTaskId != null) {
      if (_studyTimer.linkedSource == 'countdown' &&
          _studyTimer.linkedExamId != null) {
        toggleCountdownTaskCompleted(
          _studyTimer.linkedExamId!,
          _studyTimer.linkedTaskId!,
        );
      } else if (_studyTimer.linkedSource == 'routine') {
        final match =
            _sessions.where((s) => s.id == _studyTimer.linkedTaskId).firstOrNull;
        if (match != null && !match.completed) {
          _sessions = _sessions
              .map((s) => s.id == match.id ? s.copyWith(completed: true) : s)
              .toList();
        }
      }
    }

    _studyTimer = _studyTimer.copyWith(
      phase: StudyTimerPhase.breakReminder,
      remainingSeconds: 0,
      clearEndTime: true,
      breakSuggestionIndex:
          (_studyTimer.breakSuggestionIndex + 1) % breakSuggestions.length,
    );
    notifyListeners();
    _save();
  }

  void startBreakTimer({int? minutes}) {
    final breakMins = (minutes ?? _studyTimer.breakMinutes).clamp(3, 30);
    final secs = breakMins * 60;
    _studyTimer = _studyTimer.copyWith(
      phase: StudyTimerPhase.onBreak,
      breakMinutes: breakMins,
      totalSeconds: secs,
      remainingSeconds: secs,
      endTimeEpochMs: DateTime.now().millisecondsSinceEpoch + secs * 1000,
    );
    _ensureTicker();
    notifyListeners();
    _save();
  }

  void skipBreak() {
    _studyTicker?.cancel();
    _studyTimer = _studyTimer.copyWith(
      phase: StudyTimerPhase.idle,
      totalSeconds: _settings.preferredSessionMinutes * 60,
      remainingSeconds: _settings.preferredSessionMinutes * 60,
      clearEndTime: true,
      breakMinutes: _settings.preferredBreakMinutes,
    );
    notifyListeners();
    _save();
  }

  void nextBreakSuggestion() {
    _studyTimer = _studyTimer.copyWith(
      breakSuggestionIndex:
          (_studyTimer.breakSuggestionIndex + 1) % breakSuggestions.length,
    );
    notifyListeners();
  }

  void updateSettings(UserSettings next) {
    _settings = next;
    if (_studyTimer.phase == StudyTimerPhase.idle) {
      _studyTimer = _studyTimer.copyWith(
        totalSeconds: next.preferredSessionMinutes * 60,
        remainingSeconds: next.preferredSessionMinutes * 60,
        breakMinutes: next.preferredBreakMinutes,
      );
    }
    notifyListeners();
    _save();
  }

  void completeOnboarding({
    String? studentName,
    String? examSubject,
    DateTime? examDate,
    List<String> topics = const [],
    int dailyStudyMinutes = 90,
    int sessionMinutes = 25,
    int breakMinutes = 5,
    String? moodId,
    String? moodNote,
  }) {
    final trimmedName = (studentName ?? '').trim();
    final pace = dailyStudyMinutes <= 60
        ? StudyPace.gentle
        : dailyStudyMinutes <= 120
            ? StudyPace.balanced
            : StudyPace.focused;

    _settings = _settings.copyWith(
      name: trimmedName.isNotEmpty ? trimmedName : _settings.name,
      studyPace: pace,
      dailyStudyMinutes: dailyStudyMinutes,
      preferredSessionMinutes: sessionMinutes,
      preferredBreakMinutes: breakMinutes,
      hasCompletedOnboarding: true,
    );

    final cleanSubject = (examSubject ?? '').trim();
    if (cleanSubject.isNotEmpty && examDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(examDate.year, examDate.month, examDate.day);
      final daysAway = target.difference(today).inDays.clamp(0, 365);
      final dateLabel = _formatExamDate(examDate);
      final tone = SeedData.subjectTones[cleanSubject] ?? 'lavender';
      final cleanTopics = topics.map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
      final topicSummary =
          cleanTopics.isEmpty ? 'Core revision topics' : cleanTopics.join(', ');

      final nowUs = DateTime.now().microsecondsSinceEpoch;
      final examTopics = [
        for (var i = 0; i < cleanTopics.length; i++)
          ExamTopic(
            id: 't-onb-$nowUs-$i',
            title: cleanTopics[i],
            effortMinutes: sessionMinutes,
            effortLabel: _effortLabelForMinutes(sessionMinutes),
          ),
      ];

      final newExam = UpcomingExam(
        id: 'ex-$nowUs',
        subject: cleanSubject,
        topic: topicSummary,
        dateLabel: dateLabel,
        daysAway: daysAway,
        tone: tone,
        comfortPercent: 25,
        comfortLabel: 'Just getting started',
        examDateIso: examDate.toIso8601String(),
        topics: examTopics,
      );

      _exams = [
        newExam,
        ..._exams.where(
          (e) => e.subject.toLowerCase() != cleanSubject.toLowerCase(),
        ),
      ];

      final starterTopics = cleanTopics.isEmpty ? ['Warm-up review'] : cleanTopics.take(2).toList();
      final starterSessions = <RevisionSession>[];
      for (var i = 0; i < starterTopics.length; i++) {
        final topic = starterTopics[i];
        starterSessions.add(
          RevisionSession(
            id: 's-onb-${DateTime.now().microsecondsSinceEpoch}-$i',
            title: '$cleanSubject — $topic',
            subject: cleanSubject,
            tone: tone,
            day: i == 0 ? 'Today' : 'Tomorrow',
            timeSlot: i == 0 ? 'Flexible · First step' : 'Tomorrow · Gentle pace',
            durationMinutes: sessionMinutes,
            energy: 'Light',
            completed: false,
            note: 'Take a ${breakMinutes}m calm break right after this block.',
          ),
        );
      }
      _sessions = [...starterSessions, ..._sessions];
    }

    if (moodId != null && moodId.isNotEmpty) {
      _todayMood = moodId;
      final meta = SeedData.moodOptions.firstWhere(
        (m) => m.id == moodId,
        orElse: () => SeedData.moodOptions[1],
      );
      final trimmedNote = (moodNote ?? '').trim();
      _moodLogs = [
        MoodCheckIn(
          id: 'm-onb-${DateTime.now().microsecondsSinceEpoch}',
          moodId: moodId,
          label: meta.label,
          dateLabel: 'First check-in',
          note: trimmedNote.isEmpty ? meta.supportText : trimmedNote,
        ),
        ..._moodLogs.take(7),
      ];
    }

    _activeSection = NavSection.home;
    notifyListeners();
    _save();
  }

  void skipOnboarding() {
    _settings = _settings.copyWith(hasCompletedOnboarding: true);
    _activeSection = NavSection.home;
    notifyListeners();
    _save();
  }

  void reopenOnboarding() {
    _settings = _settings.copyWith(hasCompletedOnboarding: false);
    notifyListeners();
    _save();
  }

  static String _formatExamDate(DateTime d) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }

  Future<void> resetDemoData() async {
    _sessions = List.of(SeedData.initialSessions());
    _exams = List.of(SeedData.initialExams);
    _moodLogs = List.of(SeedData.initialMoodLogs());
    _calmLogs = List.of(SeedData.initialCalmLogs());
    _weeklyRhythm = List.of(SeedData.initialWeeklyRhythm());
    _todayMood = 'steady';
    _completedGroundingCount = 2;
    _countdownPlans = {};
    _selectedCountdownExamId = null;
    _favoriteScriptIds = {'st-1', 'st-5'};
    _customScripts = [];
    _worryActionCards = [];
    _settings = SeedData.defaultSettings.copyWith(hasCompletedOnboarding: true);
    _studyTicker?.cancel();
    _studyTimer = StudyTimerSnapshot(
      totalSeconds: _settings.preferredSessionMinutes * 60,
      remainingSeconds: _settings.preferredSessionMinutes * 60,
      breakMinutes: _settings.preferredBreakMinutes,
    );
    _studySessionLogs = const [];
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }

  /// Clears all saved user data to a clean, empty state while staying on the app shell.
  Future<void> clearAllAppData() async {
    _sessions = [];
    _exams = [];
    _moodLogs = [];
    _calmLogs = [];
    _studySessionLogs = [];
    _weeklyRhythm = const [
      WeeklyRhythmPoint(day: 'Mon', studyMinutes: 0, calmMinutes: 0),
      WeeklyRhythmPoint(day: 'Tue', studyMinutes: 0, calmMinutes: 0),
      WeeklyRhythmPoint(day: 'Wed', studyMinutes: 0, calmMinutes: 0),
      WeeklyRhythmPoint(day: 'Thu', studyMinutes: 0, calmMinutes: 0),
      WeeklyRhythmPoint(day: 'Fri', studyMinutes: 0, calmMinutes: 0),
      WeeklyRhythmPoint(day: 'Sat', studyMinutes: 0, calmMinutes: 0),
      WeeklyRhythmPoint(day: 'Sun', studyMinutes: 0, calmMinutes: 0),
    ];
    _todayMood = 'steady';
    _completedGroundingCount = 0;
    _countdownPlans = {};
    _selectedCountdownExamId = null;
    _favoriteScriptIds = {};
    _customScripts = [];
    _worryActionCards = [];
    _studyTicker?.cancel();
    _settings = const UserSettings(
      name: 'Student',
      greetingNote: 'Start softly whenever you are ready.',
      studyPace: StudyPace.balanced,
      themeMode: AppThemeMode.light,
      hideDayCounts: false,
      gentleReminders: true,
      reduceMotion: false,
      softChimes: false,
      hasCompletedOnboarding: true,
      dailyStudyMinutes: 90,
      preferredSessionMinutes: 25,
      preferredBreakMinutes: 5,
    );
    _studyTimer = StudyTimerSnapshot(
      totalSeconds: _settings.preferredSessionMinutes * 60,
      remainingSeconds: _settings.preferredSessionMinutes * 60,
      breakMinutes: _settings.preferredBreakMinutes,
    );
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }
}

class ExamCalmScope extends InheritedNotifier<ExamCalmState> {
  const ExamCalmScope({
    super.key,
    required ExamCalmState state,
    required super.child,
  }) : super(notifier: state);

  static ExamCalmState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ExamCalmScope>();
    assert(scope != null, 'ExamCalmScope not found in widget tree');
    return scope!.notifier!;
  }
}
