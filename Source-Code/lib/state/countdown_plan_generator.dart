import '../models/exam_calm_models.dart';

class CountdownPlanGenerator {
  CountdownPlanGenerator._();

  /// Deterministic signature for detecting when exam details changed after generation.
  static String signatureFor(UpcomingExam exam) {
    final topicPart = exam.topics
        .map((t) => '${t.id}:${t.title}:${t.effortMinutes}')
        .join('|');
    return '${exam.subject}#${exam.resolvedDate.year}-${exam.resolvedDate.month}-${exam.resolvedDate.day}#$topicPart';
  }

  /// Generates a calm, daily-limit-safe day-by-day revision plan for [exam].
  static CountdownPlan generate({
    required UpcomingExam exam,
    required int dailyLimitMinutes,
    required int preferredBreakMinutes,
    bool adjustedForTightTime = false,
    DateTime? todayOverride,
  }) {
    final rawToday = todayOverride ?? DateTime.now();
    final today = DateTime(rawToday.year, rawToday.month, rawToday.day);
    final examDateRaw = exam.resolvedDate;
    final examDate = DateTime(examDateRaw.year, examDateRaw.month, examDateRaw.day);

    final daysUntilExam = examDate.difference(today).inDays;
    // Schedule across days up to the day before the exam; if exam is today, use today gently.
    final availableDaysCount = daysUntilExam <= 0 ? 1 : daysUntilExam;
    final availableDays = List<DateTime>.generate(
      availableDaysCount,
      (i) => today.add(Duration(days: i)),
    );

    final safeDailyLimit = dailyLimitMinutes.clamp(15, 300);
    final capacityMinutes = safeDailyLimit * availableDays.length;

    final pendingTopics = exam.topics.where((t) => !t.completed).toList();
    final recommendedReviewMinutes = pendingTopics.isEmpty
        ? (safeDailyLimit < 20 ? safeDailyLimit : 20)
        : (availableDays.length >= 2
            ? (safeDailyLimit * 0.45).round().clamp(15, 35)
            : (safeDailyLimit >= 40 ? 15 : 0));

    final requestedTopicMinutes =
        pendingTopics.fold<int>(0, (sum, t) => sum + t.effortMinutes);
    final requestedMinutes = requestedTopicMinutes + recommendedReviewMinutes;
    final isTight = requestedMinutes > capacityMinutes ||
        pendingTopics.any((t) => t.effortMinutes > safeDailyLimit);

    final dayUsed = <String, int>{
      for (final d in availableDays) CountdownPlanTask.dateKey(d): 0,
    };

    final tasks = <CountdownPlanTask>[];
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    var unscheduledMinutes = 0;

    // Reserve review day softly on the final day before the exam (if 2+ days exist).
    final reviewDay = availableDays.last;
    final reviewDateIso = CountdownPlanTask.dateKey(reviewDay);
    final studyDays = availableDays.length >= 2
        ? availableDays.sublist(0, availableDays.length - 1)
        : availableDays;

    if (pendingTopics.isEmpty) {
      final revMins = recommendedReviewMinutes.clamp(10, safeDailyLimit);
      tasks.add(
        CountdownPlanTask(
          id: 'cp-$nowUs-rev-0',
          examId: exam.id,
          subject: exam.subject,
          title: 'Light confidence review — ${exam.subject}',
          tone: exam.tone,
          dateIso: reviewDateIso,
          durationMinutes: revMins,
          kind: 'review',
          note: 'Skim highlights gently and rest well afterward.',
        ),
      );
      dayUsed[reviewDateIso] = revMins;
    } else if (adjustedForTightTime && isTight) {
      // Realistic adjusted plan: fit essential summaries for all pending topics + tiny recall
      // strictly within the student's daily limit.
      final reserveForFinalRecall = recommendedReviewMinutes > 0
          ? recommendedReviewMinutes.clamp(10, (safeDailyLimit * 0.35).round().clamp(10, 20))
          : 0;
      final usableBudget = (capacityMinutes - reserveForFinalRecall).clamp(15, capacityMinutes);

      // Assign topics to days evenly first (so we never strand a topic due to bin-packing rounding),
      // then scale each day's topic durations proportionally to fit inside that day's budget.
      final buckets = <String, List<ExamTopic>>{
        for (final d in availableDays) CountdownPlanTask.dateKey(d): [],
      };
      for (var i = 0; i < pendingTopics.length; i++) {
        final target = availableDays[i % availableDays.length];
        buckets[CountdownPlanTask.dateKey(target)]!.add(pendingTopics[i]);
      }

      var adjIdx = 0;
      for (var dIdx = 0; dIdx < availableDays.length; dIdx++) {
        final d = availableDays[dIdx];
        final key = CountdownPlanTask.dateKey(d);
        final dayTopics = buckets[key]!;
        if (dayTopics.isEmpty) continue;

        final isLastDay = dIdx == availableDays.length - 1;
        final reserved = isLastDay && reserveForFinalRecall > 0
            ? reserveForFinalRecall.clamp(0, safeDailyLimit - (dayTopics.length * 5).clamp(0, safeDailyLimit))
            : 0;
        final dayBudget = (safeDailyLimit - reserved).clamp(5, safeDailyLimit);
        final rawShare = (usableBudget / pendingTopics.length).floor().clamp(5, safeDailyLimit);
        final evenShare = (dayBudget / dayTopics.length).floor().clamp(5, safeDailyLimit);

        for (final topic in dayTopics) {
          var mins = evenShare < rawShare ? evenShare : rawShare;
          if (topic.effortMinutes < mins) mins = topic.effortMinutes;
          final remaining = safeDailyLimit - (dayUsed[key] ?? 0);
          if (remaining <= 0) {
            unscheduledMinutes += mins;
            continue;
          }
          if (mins > remaining) mins = remaining;

          tasks.add(
            CountdownPlanTask(
              id: 'cp-$nowUs-adj-$adjIdx',
              examId: exam.id,
              topicId: topic.id,
              subject: exam.subject,
              title: '${topic.title} (core essentials)',
              tone: exam.tone,
              dateIso: key,
              durationMinutes: mins,
              kind: 'study',
              note:
                  'Adjusted to fit gently — focus on main ideas, then take a ${preferredBreakMinutes}m break.',
            ),
          );
          dayUsed[key] = (dayUsed[key] ?? 0) + mins;
          adjIdx += 1;
        }
      }

      if (reserveForFinalRecall > 0) {
        final freeOnReview = safeDailyLimit - (dayUsed[reviewDateIso] ?? 0);
        if (freeOnReview >= 5) {
          final revMins = freeOnReview < reserveForFinalRecall
              ? freeOnReview
              : reserveForFinalRecall;
          tasks.add(
            CountdownPlanTask(
              id: 'cp-$nowUs-adj-rev',
              examId: exam.id,
              subject: exam.subject,
              title: 'Quick calm recall & rest prep',
              tone: exam.tone,
              dateIso: reviewDateIso,
              durationMinutes: revMins,
              kind: 'review',
              note: 'A brief skim of key formulas/themes — protect your sleep.',
            ),
          );
          dayUsed[reviewDateIso] = (dayUsed[reviewDateIso] ?? 0) + revMins;
        }
      }
    } else {
      // Standard calm distribution: spread topics across studyDays without exceeding dailyLimit.
      // Reserve review slot first if there are 2+ days.
      final reviewMins = recommendedReviewMinutes.clamp(0, safeDailyLimit);
      var studyDayCursor = 0;

      for (var i = 0; i < pendingTopics.length; i++) {
        final topic = pendingTopics[i];
        final duration = topic.effortMinutes;

        // First try studyDays (preserving final day as gentle review day),
        // then allow spilling gently into reviewDay only if still within dailyLimit.
        DateTime? targetDay;
        if (duration <= safeDailyLimit) {
          targetDay = _pickAvailableDay(
            candidates: studyDays,
            dayUsed: dayUsed,
            dailyLimit: safeDailyLimit,
            minutes: duration,
            preferredStartIdx: studyDayCursor % studyDays.length,
          );
          if (targetDay == null && availableDays.length >= 2) {
            final reserve = (safeDailyLimit - reviewMins).clamp(0, safeDailyLimit);
            if ((dayUsed[reviewDateIso] ?? 0) + duration <= reserve) {
              targetDay = reviewDay;
            }
          }
        }

        if (targetDay != null) {
          final key = CountdownPlanTask.dateKey(targetDay);
          tasks.add(
            CountdownPlanTask(
              id: 'cp-$nowUs-t-$i',
              examId: exam.id,
              topicId: topic.id,
              subject: exam.subject,
              title: topic.title,
              tone: exam.tone,
              dateIso: key,
              durationMinutes: duration,
              kind: 'study',
              note:
                  '${topic.effortLabel} focus · follow with a ${preferredBreakMinutes}m calm break.',
            ),
          );
          dayUsed[key] = (dayUsed[key] ?? 0) + duration;
          studyDayCursor += 1;
        } else {
          unscheduledMinutes += duration;
        }
      }

      // Add review session(s): always include a light review on the last day if space fits,
      // and for longer countdowns (5+ days), add a mid-way gentle recap session too.
      if (reviewMins > 0) {
        final freeLast = safeDailyLimit - (dayUsed[reviewDateIso] ?? 0);
        if (freeLast >= 10) {
          final rMins = freeLast < reviewMins ? freeLast : reviewMins;
          tasks.add(
            CountdownPlanTask(
              id: 'cp-$nowUs-rev-final',
              examId: exam.id,
              subject: exam.subject,
              title: 'Final gentle review & confidence check',
              tone: exam.tone,
              dateIso: reviewDateIso,
              durationMinutes: rMins,
              kind: 'review',
              note: 'Revisit highlights softly — no cramming. Stop on time.',
            ),
          );
          dayUsed[reviewDateIso] = (dayUsed[reviewDateIso] ?? 0) + rMins;
        } else {
          unscheduledMinutes += reviewMins;
        }
      }

      if (availableDays.length >= 6) {
        final midDay = availableDays[availableDays.length ~/ 2];
        final midKey = CountdownPlanTask.dateKey(midDay);
        final midFree = safeDailyLimit - (dayUsed[midKey] ?? 0);
        if (midFree >= 15) {
          final midMins = midFree < 20 ? midFree : 20;
          tasks.add(
            CountdownPlanTask(
              id: 'cp-$nowUs-rev-mid',
              examId: exam.id,
              subject: exam.subject,
              title: 'Mid-way calm recap',
              tone: exam.tone,
              dateIso: midKey,
              durationMinutes: midMins,
              kind: 'review',
              note: 'Quick check-in on topics you already touched to keep memory warm.',
            ),
          );
          dayUsed[midKey] = (dayUsed[midKey] ?? 0) + midMins;
        }
      }
    }

    // Sort tasks chronologically by date, with study blocks before review blocks on same day.
    tasks.sort((a, b) {
      final dateCmp = a.dateIso.compareTo(b.dateIso);
      if (dateCmp != 0) return dateCmp;
      if (a.kind != b.kind) return a.kind == 'study' ? -1 : 1;
      return a.id.compareTo(b.id);
    });

    final adjustmentNote = _buildAdjustmentNote(
      isTight: isTight,
      isAdjusted: adjustedForTightTime && isTight,
      examSubject: exam.subject,
      availableDays: availableDays.length,
      dailyLimit: safeDailyLimit,
      requestedMinutes: requestedMinutes,
      capacityMinutes: capacityMinutes,
      unscheduledMinutes: unscheduledMinutes,
    );

    return CountdownPlan(
      examId: exam.id,
      examSubject: exam.subject,
      examDateIso: examDate.toIso8601String(),
      dailyLimitMinutes: safeDailyLimit,
      generatedAtIso: DateTime.now().toIso8601String(),
      capacityMinutes: capacityMinutes,
      requestedMinutes: requestedMinutes,
      unscheduledMinutes: unscheduledMinutes,
      isTight: isTight,
      isAdjustedPlan: adjustedForTightTime && isTight,
      adjustmentNote: adjustmentNote,
      topicSignature: signatureFor(exam),
      tasks: tasks,
    );
  }

  /// Finds the day with the lowest current load (starting from preferredStartIdx)
  /// that can accommodate [minutes] without exceeding [dailyLimit].
  static DateTime? _pickAvailableDay({
    required List<DateTime> candidates,
    required Map<String, int> dayUsed,
    required int dailyLimit,
    required int minutes,
    required int preferredStartIdx,
  }) {
    DateTime? bestDay;
    int bestLoad = 1 << 30;

    for (var offset = 0; offset < candidates.length; offset++) {
      final day = candidates[(preferredStartIdx + offset) % candidates.length];
      final key = CountdownPlanTask.dateKey(day);
      final used = dayUsed[key] ?? 0;
      if (used + minutes <= dailyLimit) {
        if (used < bestLoad) {
          bestLoad = used;
          bestDay = day;
        }
      }
    }
    return bestDay;
  }

  static String _buildAdjustmentNote({
    required bool isTight,
    required bool isAdjusted,
    required String examSubject,
    required int availableDays,
    required int dailyLimit,
    required int requestedMinutes,
    required int capacityMinutes,
    required int unscheduledMinutes,
  }) {
    if (!isTight) {
      return 'Everything fits gently within your ${dailyLimit}m/day comfort cap across $availableDays ${availableDays == 1 ? 'day' : 'days'}, with review time built in.';
    }
    if (isAdjusted) {
      return 'We trimmed $examSubject down to calm core essentials so every day stays at or under ${dailyLimit}m. Focusing on key ideas beats exhausted cramming.';
    }
    final gap = requestedMinutes > capacityMinutes
        ? requestedMinutes - capacityMinutes
        : unscheduledMinutes;
    return 'There are about $requestedMinutes min of topics + review for $examSubject, and $capacityMinutes min available at ${dailyLimit}m/day (${gap}m over). '
        'That is completely okay — try the realistic adjusted plan to cover core essentials safely within your daily limit.';
  }
}
