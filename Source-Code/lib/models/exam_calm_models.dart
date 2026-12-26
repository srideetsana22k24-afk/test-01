import 'package:flutter/foundation.dart';

enum NavSection {
  home('Home', 'Gentle overview & check-in'),
  planner('Planner', 'Calm revision schedule'),
  calmTools('Calm Tools', 'Breathing & grounding'),
  progress('Progress', 'Kind reflection & trends'),
  settings('Settings', 'Pace & comfort options');

  const NavSection(this.label, this.hint);
  final String label;
  final String hint;
}

enum CalmToolTab { breathing, grounding, timer, selfTalk, worryToPlan, reframe }

enum PlannerTab { routine, countdown, exams }

enum StudyTimerPhase {
  idle,
  studying,
  pausedStudy,
  breakReminder,
  onBreak,
  pausedBreak,
}

enum StudyPace {
  gentle('Gentle', '1–2 short blocks/day (~60 min)', 60),
  balanced('Balanced', '3–4 calm blocks/day (~120 min)', 120),
  focused('Focused', '4–5 steady blocks/day (~165 min)', 165);

  const StudyPace(this.label, this.description, this.targetMinutes);
  final String label;
  final String description;
  final int targetMinutes;
}

enum AppThemeMode {
  light('Cream Light'),
  evening('Soft Evening'),
  system('Match Device');

  const AppThemeMode(this.label);
  final String label;
}

@immutable
class RevisionSession {
  const RevisionSession({
    required this.id,
    required this.title,
    required this.subject,
    required this.tone,
    required this.day,
    required this.timeSlot,
    required this.durationMinutes,
    required this.energy,
    required this.completed,
    required this.note,
  });

  final String id;
  final String title;
  final String subject;
  final String tone;
  final String day; // Today, Tomorrow, This Week
  final String timeSlot;
  final int durationMinutes;
  final String energy; // Light, Steady, Deep Focus
  final bool completed;
  final String note;

  RevisionSession copyWith({
    String? day,
    bool? completed,
  }) {
    return RevisionSession(
      id: id,
      title: title,
      subject: subject,
      tone: tone,
      day: day ?? this.day,
      timeSlot: timeSlot,
      durationMinutes: durationMinutes,
      energy: energy,
      completed: completed ?? this.completed,
      note: note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'tone': tone,
        'day': day,
        'timeSlot': timeSlot,
        'durationMinutes': durationMinutes,
        'energy': energy,
        'completed': completed,
        'note': note,
      };

  factory RevisionSession.fromJson(Map<String, dynamic> j) => RevisionSession(
        id: j['id'] as String,
        title: j['title'] as String,
        subject: j['subject'] as String,
        tone: (j['tone'] as String?) ?? 'lavender',
        day: (j['day'] as String?) ?? 'Today',
        timeSlot: (j['timeSlot'] as String?) ?? 'Flexible',
        durationMinutes: (j['durationMinutes'] as int?) ?? 25,
        energy: (j['energy'] as String?) ?? 'Light',
        completed: (j['completed'] as bool?) ?? false,
        note: (j['note'] as String?) ?? '',
      );
}

@immutable
class ExamTopic {
  const ExamTopic({
    required this.id,
    required this.title,
    this.effortMinutes = 25,
    this.effortLabel = 'Steady',
    this.completed = false,
  });

  final String id;
  final String title;
  final int effortMinutes;
  final String effortLabel; // Light, Steady, Deep
  final bool completed;

  ExamTopic copyWith({
    String? title,
    int? effortMinutes,
    String? effortLabel,
    bool? completed,
  }) {
    return ExamTopic(
      id: id,
      title: title ?? this.title,
      effortMinutes: effortMinutes ?? this.effortMinutes,
      effortLabel: effortLabel ?? this.effortLabel,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'effortMinutes': effortMinutes,
        'effortLabel': effortLabel,
        'completed': completed,
      };

  factory ExamTopic.fromJson(Map<String, dynamic> j) => ExamTopic(
        id: j['id'] as String,
        title: (j['title'] as String?) ?? '',
        effortMinutes: (j['effortMinutes'] as int?) ?? 25,
        effortLabel: (j['effortLabel'] as String?) ?? 'Steady',
        completed: (j['completed'] as bool?) ?? false,
      );
}

@immutable
class CountdownPlanTask {
  const CountdownPlanTask({
    required this.id,
    required this.examId,
    required this.subject,
    required this.title,
    required this.tone,
    required this.dateIso,
    required this.durationMinutes,
    this.topicId,
    this.kind = 'study', // 'study' | 'review'
    this.completed = false,
    this.note = '',
  });

  final String id;
  final String examId;
  final String? topicId;
  final String subject;
  final String title;
  final String tone;
  final String dateIso; // yyyy-MM-dd
  final int durationMinutes;
  final String kind;
  final bool completed;
  final String note;

  DateTime get date {
    final parsed = DateTime.tryParse(dateIso);
    if (parsed != null) return DateTime(parsed.year, parsed.month, parsed.day);
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  CountdownPlanTask copyWith({
    String? dateIso,
    bool? completed,
    int? durationMinutes,
    String? note,
  }) {
    return CountdownPlanTask(
      id: id,
      examId: examId,
      topicId: topicId,
      subject: subject,
      title: title,
      tone: tone,
      dateIso: dateIso ?? this.dateIso,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      kind: kind,
      completed: completed ?? this.completed,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'topicId': topicId,
        'subject': subject,
        'title': title,
        'tone': tone,
        'dateIso': dateIso,
        'durationMinutes': durationMinutes,
        'kind': kind,
        'completed': completed,
        'note': note,
      };

  factory CountdownPlanTask.fromJson(Map<String, dynamic> j) => CountdownPlanTask(
        id: j['id'] as String,
        examId: (j['examId'] as String?) ?? '',
        topicId: j['topicId'] as String?,
        subject: (j['subject'] as String?) ?? '',
        title: (j['title'] as String?) ?? '',
        tone: (j['tone'] as String?) ?? 'lavender',
        dateIso: (j['dateIso'] as String?) ?? dateKey(DateTime.now()),
        durationMinutes: (j['durationMinutes'] as int?) ?? 25,
        kind: (j['kind'] as String?) ?? 'study',
        completed: (j['completed'] as bool?) ?? false,
        note: (j['note'] as String?) ?? '',
      );
}

@immutable
class CountdownPlan {
  const CountdownPlan({
    required this.examId,
    required this.examSubject,
    required this.examDateIso,
    required this.dailyLimitMinutes,
    required this.generatedAtIso,
    required this.capacityMinutes,
    required this.requestedMinutes,
    required this.unscheduledMinutes,
    required this.isTight,
    required this.isAdjustedPlan,
    required this.adjustmentNote,
    required this.topicSignature,
    required this.tasks,
  });

  final String examId;
  final String examSubject;
  final String examDateIso;
  final int dailyLimitMinutes;
  final String generatedAtIso;
  final int capacityMinutes;
  final int requestedMinutes;
  final int unscheduledMinutes;
  final bool isTight;
  final bool isAdjustedPlan;
  final String adjustmentNote;
  final String topicSignature;
  final List<CountdownPlanTask> tasks;

  int get totalScheduledMinutes =>
      tasks.fold<int>(0, (sum, t) => sum + t.durationMinutes);

  int get totalReviewMinutes => tasks
      .where((t) => t.kind == 'review')
      .fold<int>(0, (sum, t) => sum + t.durationMinutes);

  int get completedTasksCount => tasks.where((t) => t.completed).length;

  double get completionRatio =>
      tasks.isEmpty ? 0.0 : completedTasksCount / tasks.length;

  int minutesScheduledForDate(String dateIso) => tasks
      .where((t) => t.dateIso == dateIso)
      .fold<int>(0, (sum, t) => sum + t.durationMinutes);

  CountdownPlan copyWith({
    int? dailyLimitMinutes,
    bool? isAdjustedPlan,
    String? adjustmentNote,
    List<CountdownPlanTask>? tasks,
  }) {
    return CountdownPlan(
      examId: examId,
      examSubject: examSubject,
      examDateIso: examDateIso,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      generatedAtIso: generatedAtIso,
      capacityMinutes: capacityMinutes,
      requestedMinutes: requestedMinutes,
      unscheduledMinutes: unscheduledMinutes,
      isTight: isTight,
      isAdjustedPlan: isAdjustedPlan ?? this.isAdjustedPlan,
      adjustmentNote: adjustmentNote ?? this.adjustmentNote,
      topicSignature: topicSignature,
      tasks: tasks ?? this.tasks,
    );
  }

  Map<String, dynamic> toJson() => {
        'examId': examId,
        'examSubject': examSubject,
        'examDateIso': examDateIso,
        'dailyLimitMinutes': dailyLimitMinutes,
        'generatedAtIso': generatedAtIso,
        'capacityMinutes': capacityMinutes,
        'requestedMinutes': requestedMinutes,
        'unscheduledMinutes': unscheduledMinutes,
        'isTight': isTight,
        'isAdjustedPlan': isAdjustedPlan,
        'adjustmentNote': adjustmentNote,
        'topicSignature': topicSignature,
        'tasks': tasks.map((t) => t.toJson()).toList(),
      };

  factory CountdownPlan.fromJson(Map<String, dynamic> j) => CountdownPlan(
        examId: (j['examId'] as String?) ?? '',
        examSubject: (j['examSubject'] as String?) ?? '',
        examDateIso: (j['examDateIso'] as String?) ?? '',
        dailyLimitMinutes: (j['dailyLimitMinutes'] as int?) ?? 90,
        generatedAtIso: (j['generatedAtIso'] as String?) ?? '',
        capacityMinutes: (j['capacityMinutes'] as int?) ?? 0,
        requestedMinutes: (j['requestedMinutes'] as int?) ?? 0,
        unscheduledMinutes: (j['unscheduledMinutes'] as int?) ?? 0,
        isTight: (j['isTight'] as bool?) ?? false,
        isAdjustedPlan: (j['isAdjustedPlan'] as bool?) ?? false,
        adjustmentNote: (j['adjustmentNote'] as String?) ?? '',
        topicSignature: (j['topicSignature'] as String?) ?? '',
        tasks: (j['tasks'] is List)
            ? (j['tasks'] as List)
                .map((e) => CountdownPlanTask.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList()
            : const [],
      );
}

@immutable
class UpcomingExam {
  const UpcomingExam({
    required this.id,
    required this.subject,
    required this.topic,
    required this.dateLabel,
    required this.daysAway,
    required this.tone,
    required this.comfortPercent,
    required this.comfortLabel,
    this.examDateIso,
    this.notes = '',
    this.topics = const [],
  });

  final String id;
  final String subject;
  final String topic;
  final String dateLabel;
  final int daysAway;
  final String tone;
  final int comfortPercent;
  final String comfortLabel;
  final String? examDateIso;
  final String notes;
  final List<ExamTopic> topics;

  int get totalTopicsCount => topics.length;
  int get completedTopicsCount => topics.where((t) => t.completed).length;
  double get topicCompletionRatio =>
      topics.isEmpty ? (comfortPercent / 100.0) : completedTopicsCount / topics.length;

  int get remainingEffortMinutes => topics
      .where((t) => !t.completed)
      .fold<int>(0, (sum, t) => sum + t.effortMinutes);

  String get topicSummary => topics.isEmpty
      ? (topic.isEmpty ? 'No topics added yet' : topic)
      : topics.map((t) => t.title).join(', ');

  int get effectiveComfortPercent =>
      topics.isEmpty ? comfortPercent : (topicCompletionRatio * 100).round();

  String get effectiveComfortLabel {
    if (topics.isEmpty) return comfortLabel;
    final pct = effectiveComfortPercent;
    if (pct >= 100) return 'Feeling ready & rested';
    if (pct >= 67) return 'Growing comfortable';
    if (pct >= 34) return 'Building steadily';
    return 'Just getting started';
  }

  DateTime get resolvedDate {
    if (examDateIso != null) {
      final parsed = DateTime.tryParse(examDateIso!);
      if (parsed != null) return parsed;
    }
    return DateTime.now().add(Duration(days: daysAway));
  }

  UpcomingExam copyWith({
    String? subject,
    String? topic,
    String? dateLabel,
    int? daysAway,
    String? tone,
    int? comfortPercent,
    String? comfortLabel,
    String? examDateIso,
    String? notes,
    List<ExamTopic>? topics,
  }) {
    return UpcomingExam(
      id: id,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      dateLabel: dateLabel ?? this.dateLabel,
      daysAway: daysAway ?? this.daysAway,
      tone: tone ?? this.tone,
      comfortPercent: comfortPercent ?? this.comfortPercent,
      comfortLabel: comfortLabel ?? this.comfortLabel,
      examDateIso: examDateIso ?? this.examDateIso,
      notes: notes ?? this.notes,
      topics: topics ?? this.topics,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'topic': topic,
        'dateLabel': dateLabel,
        'daysAway': daysAway,
        'tone': tone,
        'comfortPercent': comfortPercent,
        'comfortLabel': comfortLabel,
        'examDateIso': examDateIso,
        'notes': notes,
        'topics': topics.map((t) => t.toJson()).toList(),
      };

  factory UpcomingExam.fromJson(Map<String, dynamic> j) {
    final fallbackTopicStr = (j['topic'] as String?) ?? '';
    List<ExamTopic> parsedTopics = [];
    if (j['topics'] is List) {
      parsedTopics = (j['topics'] as List)
          .map((e) => ExamTopic.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } else if (fallbackTopicStr.trim().isNotEmpty) {
      final parts = fallbackTopicStr
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      for (var i = 0; i < parts.length; i++) {
        parsedTopics.add(
          ExamTopic(
            id: '${j['id']}-t$i',
            title: parts[i],
            effortMinutes: 25,
            effortLabel: 'Steady',
          ),
        );
      }
    }

    return UpcomingExam(
      id: j['id'] as String,
      subject: j['subject'] as String,
      topic: fallbackTopicStr,
      dateLabel: (j['dateLabel'] as String?) ?? 'Upcoming',
      daysAway: (j['daysAway'] as int?) ?? 7,
      tone: (j['tone'] as String?) ?? 'lavender',
      comfortPercent: (j['comfortPercent'] as int?) ?? 25,
      comfortLabel: (j['comfortLabel'] as String?) ?? 'Just getting started',
      examDateIso: j['examDateIso'] as String?,
      notes: (j['notes'] as String?) ?? '',
      topics: parsedTopics,
    );
  }
}

@immutable
class MoodOption {
  const MoodOption({
    required this.id,
    required this.label,
    required this.description,
    required this.supportText,
    required this.tone,
  });

  final String id;
  final String label;
  final String description;
  final String supportText;
  final String tone;
}

@immutable
class MoodCheckIn {
  const MoodCheckIn({
    required this.id,
    required this.moodId,
    required this.label,
    required this.dateLabel,
    required this.note,
  });

  final String id;
  final String moodId;
  final String label;
  final String dateLabel;
  final String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'moodId': moodId,
        'label': label,
        'dateLabel': dateLabel,
        'note': note,
      };

  factory MoodCheckIn.fromJson(Map<String, dynamic> j) => MoodCheckIn(
        id: j['id'] as String,
        moodId: j['moodId'] as String,
        label: j['label'] as String,
        dateLabel: j['dateLabel'] as String,
        note: j['note'] as String,
      );
}

@immutable
class CalmActivityLog {
  const CalmActivityLog({
    required this.id,
    required this.toolName,
    required this.durationMinutes,
    required this.dateLabel,
    required this.tone,
  });

  final String id;
  final String toolName;
  final int durationMinutes;
  final String dateLabel;
  final String tone;

  Map<String, dynamic> toJson() => {
        'id': id,
        'toolName': toolName,
        'durationMinutes': durationMinutes,
        'dateLabel': dateLabel,
        'tone': tone,
      };

  factory CalmActivityLog.fromJson(Map<String, dynamic> j) => CalmActivityLog(
        id: j['id'] as String,
        toolName: j['toolName'] as String,
        durationMinutes: (j['durationMinutes'] as int?) ?? 2,
        dateLabel: (j['dateLabel'] as String?) ?? 'Today',
        tone: (j['tone'] as String?) ?? 'sage',
      );
}

@immutable
class StudySessionLog {
  const StudySessionLog({
    required this.id,
    required this.title,
    required this.subject,
    required this.durationMinutes,
    required this.dateLabel,
    required this.tone,
    this.linkedTaskId,
    this.completedTask = false,
  });

  final String id;
  final String title;
  final String subject;
  final int durationMinutes;
  final String dateLabel;
  final String tone;
  final String? linkedTaskId;
  final bool completedTask;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'durationMinutes': durationMinutes,
        'dateLabel': dateLabel,
        'tone': tone,
        'linkedTaskId': linkedTaskId,
        'completedTask': completedTask,
      };

  factory StudySessionLog.fromJson(Map<String, dynamic> j) => StudySessionLog(
        id: j['id'] as String,
        title: (j['title'] as String?) ?? 'Calm study session',
        subject: (j['subject'] as String?) ?? 'General',
        durationMinutes: (j['durationMinutes'] as int?) ?? 25,
        dateLabel: (j['dateLabel'] as String?) ?? 'Today',
        tone: (j['tone'] as String?) ?? 'blue',
        linkedTaskId: j['linkedTaskId'] as String?,
        completedTask: (j['completedTask'] as bool?) ?? false,
      );
}

@immutable
class StudyTimerSnapshot {
  const StudyTimerSnapshot({
    this.phase = StudyTimerPhase.idle,
    this.totalSeconds = 1500,
    this.remainingSeconds = 1500,
    this.endTimeEpochMs,
    this.breakMinutes = 5,
    this.linkedTaskId,
    this.linkedExamId,
    this.linkedSource, // 'routine' | 'countdown' | null
    this.linkedSubject = 'Calm Focus',
    this.linkedTitle = 'Flexible study block',
    this.linkedTone = 'blue',
    this.breakSuggestionIndex = 0,
  });

  final StudyTimerPhase phase;
  final int totalSeconds;
  final int remainingSeconds;
  final int? endTimeEpochMs;
  final int breakMinutes;
  final String? linkedTaskId;
  final String? linkedExamId;
  final String? linkedSource;
  final String linkedSubject;
  final String linkedTitle;
  final String linkedTone;
  final int breakSuggestionIndex;

  bool get isRunning =>
      phase == StudyTimerPhase.studying || phase == StudyTimerPhase.onBreak;

  bool get isPaused =>
      phase == StudyTimerPhase.pausedStudy || phase == StudyTimerPhase.pausedBreak;

  bool get isActiveOrReminder => phase != StudyTimerPhase.idle;

  StudyTimerSnapshot copyWith({
    StudyTimerPhase? phase,
    int? totalSeconds,
    int? remainingSeconds,
    int? endTimeEpochMs,
    bool clearEndTime = false,
    int? breakMinutes,
    String? linkedTaskId,
    String? linkedExamId,
    String? linkedSource,
    bool clearLink = false,
    String? linkedSubject,
    String? linkedTitle,
    String? linkedTone,
    int? breakSuggestionIndex,
  }) {
    return StudyTimerSnapshot(
      phase: phase ?? this.phase,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      endTimeEpochMs: clearEndTime ? null : (endTimeEpochMs ?? this.endTimeEpochMs),
      breakMinutes: breakMinutes ?? this.breakMinutes,
      linkedTaskId: clearLink ? null : (linkedTaskId ?? this.linkedTaskId),
      linkedExamId: clearLink ? null : (linkedExamId ?? this.linkedExamId),
      linkedSource: clearLink ? null : (linkedSource ?? this.linkedSource),
      linkedSubject: linkedSubject ?? this.linkedSubject,
      linkedTitle: linkedTitle ?? this.linkedTitle,
      linkedTone: linkedTone ?? this.linkedTone,
      breakSuggestionIndex: breakSuggestionIndex ?? this.breakSuggestionIndex,
    );
  }

  Map<String, dynamic> toJson() => {
        'phase': phase.name,
        'totalSeconds': totalSeconds,
        'remainingSeconds': remainingSeconds,
        'endTimeEpochMs': endTimeEpochMs,
        'breakMinutes': breakMinutes,
        'linkedTaskId': linkedTaskId,
        'linkedExamId': linkedExamId,
        'linkedSource': linkedSource,
        'linkedSubject': linkedSubject,
        'linkedTitle': linkedTitle,
        'linkedTone': linkedTone,
        'breakSuggestionIndex': breakSuggestionIndex,
      };

  factory StudyTimerSnapshot.fromJson(Map<String, dynamic> j) => StudyTimerSnapshot(
        phase: StudyTimerPhase.values.firstWhere(
          (p) => p.name == j['phase'],
          orElse: () => StudyTimerPhase.idle,
        ),
        totalSeconds: (j['totalSeconds'] as int?) ?? 1500,
        remainingSeconds: (j['remainingSeconds'] as int?) ?? 1500,
        endTimeEpochMs: j['endTimeEpochMs'] as int?,
        breakMinutes: (j['breakMinutes'] as int?) ?? 5,
        linkedTaskId: j['linkedTaskId'] as String?,
        linkedExamId: j['linkedExamId'] as String?,
        linkedSource: j['linkedSource'] as String?,
        linkedSubject: (j['linkedSubject'] as String?) ?? 'Calm Focus',
        linkedTitle: (j['linkedTitle'] as String?) ?? 'Flexible study block',
        linkedTone: (j['linkedTone'] as String?) ?? 'blue',
        breakSuggestionIndex: (j['breakSuggestionIndex'] as int?) ?? 0,
      );
}

@immutable
class WeeklyRhythmPoint {
  const WeeklyRhythmPoint({
    required this.day,
    required this.studyMinutes,
    required this.calmMinutes,
  });

  final String day;
  final int studyMinutes;
  final int calmMinutes;

  WeeklyRhythmPoint copyWith({int? studyMinutes, int? calmMinutes}) =>
      WeeklyRhythmPoint(
        day: day,
        studyMinutes: studyMinutes ?? this.studyMinutes,
        calmMinutes: calmMinutes ?? this.calmMinutes,
      );

  Map<String, dynamic> toJson() => {
        'day': day,
        'studyMinutes': studyMinutes,
        'calmMinutes': calmMinutes,
      };

  factory WeeklyRhythmPoint.fromJson(Map<String, dynamic> j) =>
      WeeklyRhythmPoint(
        day: (j['day'] as String?) ?? '',
        studyMinutes: (j['studyMinutes'] as int?) ?? 0,
        calmMinutes: (j['calmMinutes'] as int?) ?? 0,
      );
}

@immutable
class BreathingPhase {
  const BreathingPhase({
    required this.label,
    required this.seconds,
    required this.cue,
  });

  final String label;
  final int seconds;
  final String cue;
}

@immutable
class BreathingPattern {
  const BreathingPattern({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.tone,
    required this.phases,
  });

  final String id;
  final String name;
  final String subtitle;
  final String description;
  final String tone;
  final List<BreathingPhase> phases;
}

@immutable
class GroundingStep {
  const GroundingStep({
    required this.count,
    required this.sense,
    required this.prompt,
    required this.example,
    required this.tone,
  });

  final int count;
  final String sense;
  final String prompt;
  final String example;
  final String tone;
}

@immutable
class ThoughtReframe {
  const ThoughtReframe({
    required this.id,
    required this.worry,
    required this.reframe,
    required this.tinyAction,
  });

  final String id;
  final String worry;
  final String reframe;
  final String tinyAction;
}

@immutable
class UserSettings {
  const UserSettings({
    required this.name,
    required this.greetingNote,
    required this.studyPace,
    required this.themeMode,
    required this.hideDayCounts,
    required this.gentleReminders,
    required this.reduceMotion,
    required this.softChimes,
    this.hasCompletedOnboarding = false,
    this.dailyStudyMinutes = 90,
    this.preferredSessionMinutes = 25,
    this.preferredBreakMinutes = 5,
  });

  final String name;
  final String greetingNote;
  final StudyPace studyPace;
  final AppThemeMode themeMode;
  final bool hideDayCounts;
  final bool gentleReminders;
  final bool reduceMotion;
  final bool softChimes;
  final bool hasCompletedOnboarding;
  final int dailyStudyMinutes;
  final int preferredSessionMinutes;
  final int preferredBreakMinutes;

  UserSettings copyWith({
    String? name,
    String? greetingNote,
    StudyPace? studyPace,
    AppThemeMode? themeMode,
    bool? hideDayCounts,
    bool? gentleReminders,
    bool? reduceMotion,
    bool? softChimes,
    bool? hasCompletedOnboarding,
    int? dailyStudyMinutes,
    int? preferredSessionMinutes,
    int? preferredBreakMinutes,
  }) {
    return UserSettings(
      name: name ?? this.name,
      greetingNote: greetingNote ?? this.greetingNote,
      studyPace: studyPace ?? this.studyPace,
      themeMode: themeMode ?? this.themeMode,
      hideDayCounts: hideDayCounts ?? this.hideDayCounts,
      gentleReminders: gentleReminders ?? this.gentleReminders,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      softChimes: softChimes ?? this.softChimes,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      dailyStudyMinutes: dailyStudyMinutes ?? this.dailyStudyMinutes,
      preferredSessionMinutes: preferredSessionMinutes ?? this.preferredSessionMinutes,
      preferredBreakMinutes: preferredBreakMinutes ?? this.preferredBreakMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'greetingNote': greetingNote,
        'studyPace': studyPace.name,
        'themeMode': themeMode.name,
        'hideDayCounts': hideDayCounts,
        'gentleReminders': gentleReminders,
        'reduceMotion': reduceMotion,
        'softChimes': softChimes,
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'dailyStudyMinutes': dailyStudyMinutes,
        'preferredSessionMinutes': preferredSessionMinutes,
        'preferredBreakMinutes': preferredBreakMinutes,
      };

  factory UserSettings.fromJson(Map<String, dynamic> j) => UserSettings(
        name: (j['name'] as String?) ?? 'Ananya',
        greetingNote: (j['greetingNote'] as String?) ??
            'Warm tea, clear desk, one gentle step at a time.',
        studyPace: StudyPace.values.firstWhere(
          (p) => p.name == j['studyPace'],
          orElse: () => StudyPace.balanced,
        ),
        themeMode: AppThemeMode.values.firstWhere(
          (t) => t.name == j['themeMode'],
          orElse: () => AppThemeMode.light,
        ),
        hideDayCounts: (j['hideDayCounts'] as bool?) ?? false,
        gentleReminders: (j['gentleReminders'] as bool?) ?? true,
        reduceMotion: (j['reduceMotion'] as bool?) ?? false,
        softChimes: (j['softChimes'] as bool?) ?? false,
        hasCompletedOnboarding: (j['hasCompletedOnboarding'] as bool?) ?? false,
        dailyStudyMinutes: (j['dailyStudyMinutes'] as int?) ?? 90,
        preferredSessionMinutes: (j['preferredSessionMinutes'] as int?) ?? 25,
        preferredBreakMinutes: (j['preferredBreakMinutes'] as int?) ?? 5,
      );
}

@immutable
class SelfTalkScript {
  const SelfTalkScript({
    required this.id,
    required this.situation,
    required this.prompt,
    required this.script,
    this.isCustom = false,
  });

  final String id;
  final String situation; // Overwhelmed, Comparison, Before an exam, After a tough day
  final String prompt;
  final String script;
  final bool isCustom;

  SelfTalkScript copyWith({
    String? situation,
    String? prompt,
    String? script,
  }) {
    return SelfTalkScript(
      id: id,
      situation: situation ?? this.situation,
      prompt: prompt ?? this.prompt,
      script: script ?? this.script,
      isCustom: isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'situation': situation,
        'prompt': prompt,
        'script': script,
        'isCustom': isCustom,
      };

  factory SelfTalkScript.fromJson(Map<String, dynamic> j) => SelfTalkScript(
        id: j['id'] as String,
        situation: (j['situation'] as String?) ?? 'Overwhelmed',
        prompt: (j['prompt'] as String?) ?? '',
        script: (j['script'] as String?) ?? '',
        isCustom: (j['isCustom'] as bool?) ?? true,
      );
}

@immutable
class WorryActionCard {
  const WorryActionCard({
    required this.id,
    required this.worry,
    required this.inMyControl,
    required this.nextAction,
    this.durationMinutes = 15,
    required this.createdAtLabel,
    this.completed = false,
    this.addedToPlanner = false,
  });

  final String id;
  final String worry;
  final String inMyControl;
  final String nextAction;
  final int durationMinutes;
  final String createdAtLabel;
  final bool completed;
  final bool addedToPlanner;

  WorryActionCard copyWith({
    bool? completed,
    bool? addedToPlanner,
  }) {
    return WorryActionCard(
      id: id,
      worry: worry,
      inMyControl: inMyControl,
      nextAction: nextAction,
      durationMinutes: durationMinutes,
      createdAtLabel: createdAtLabel,
      completed: completed ?? this.completed,
      addedToPlanner: addedToPlanner ?? this.addedToPlanner,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'worry': worry,
        'inMyControl': inMyControl,
        'nextAction': nextAction,
        'durationMinutes': durationMinutes,
        'createdAtLabel': createdAtLabel,
        'completed': completed,
        'addedToPlanner': addedToPlanner,
      };

  factory WorryActionCard.fromJson(Map<String, dynamic> j) => WorryActionCard(
        id: j['id'] as String,
        worry: (j['worry'] as String?) ?? '',
        inMyControl: (j['inMyControl'] as String?) ?? '',
        nextAction: (j['nextAction'] as String?) ?? '',
        durationMinutes: (j['durationMinutes'] as int?) ?? 15,
        createdAtLabel: (j['createdAtLabel'] as String?) ?? 'Today',
        completed: (j['completed'] as bool?) ?? false,
        addedToPlanner: (j['addedToPlanner'] as bool?) ?? false,
      );
}
