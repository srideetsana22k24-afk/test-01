import 'package:examcalm/main.dart';
import 'package:examcalm/models/exam_calm_models.dart';
import 'package:examcalm/state/app_state.dart';
import 'package:examcalm/state/countdown_plan_generator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ExamCalm renders Home and navigates across all 5 sections', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('ExamCalm'), findsWidgets);
    expect(find.textContaining('Take a soft breath'), findsOneWidget);
    expect(find.text('Next exam'), findsOneWidget);
    expect(find.text('Next suggested break'), findsOneWidget);
    expect(find.text('Today’s revision tasks'), findsOneWidget);

    await tester.tap(find.text('Planner').first);
    await tester.pumpAndSettle();
    expect(find.text('Calm Revision Planner'), findsOneWidget);

    await tester.tap(find.text('Calm Tools').first);
    await tester.pumpAndSettle();
    expect(find.text('Box Breathing'), findsWidgets);

    await tester.tap(find.text('Progress').first);
    await tester.pumpAndSettle();
    expect(find.text('Your Calm Progress'), findsOneWidget);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Reminders & comfort options'), findsOneWidget);
    expect(find.text('Replay welcome setup'), findsOneWidget);
  });

  testWidgets('Home primary buttons navigate to matching working features', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    // Start studying -> opens Calm Tools directly on Study & Break Timer
    await tester.tap(find.text('Start studying'));
    await tester.pumpAndSettle();
    expect(find.text('Study & Break Timer'), findsOneWidget);

    // Go Home -> I'm feeling anxious -> Breathing
    await tester.tap(find.text('Home').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('I’m feeling anxious'));
    await tester.pumpAndSettle();
    expect(find.text('Box Breathing'), findsWidgets);

    // Go Home -> View my plan -> Planner
    await tester.tap(find.text('Home').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('View my plan').first);
    await tester.pumpAndSettle();
    expect(find.text('Calm Revision Planner'), findsOneWidget);

    // Go Home -> Check in -> opens Gentle Check-In sheet
    await tester.tap(find.text('Home').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(find.text('Gentle Check-In'), findsOneWidget);
    await tester.tap(find.text('Save check-in'));
    await tester.pumpAndSettle();
  });

  testWidgets('Home shows helpful empty state when no exam has been added', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true, emptyExams: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('No exam added yet'), findsOneWidget);
    expect(find.text('Add your first exam'), findsOneWidget);
    expect(find.text('Your day looks wonderfully open.'), findsOneWidget);
  });

  testWidgets('Mobile layout displays bottom navigation bar cleanly', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Home')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Planner')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Calm')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Progress')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Settings')), findsOneWidget);
  });

  testWidgets('First-time onboarding validates inputs, saves exam, and opens Home',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState();
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please enter a subject name so we can personalize your plan.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Exam subject *'),
      'Organic Chemistry',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Key topics (comma-separated) *'),
      'Alkenes, Stereochemistry',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('35 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 min break'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('A little tense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finish & open Home'));
    await tester.pumpAndSettle();

    expect(state.settings.hasCompletedOnboarding, isTrue);
    expect(find.text('35m focus · 10m break'), findsOneWidget);
    expect(find.text('Organic Chemistry'), findsWidgets);
    expect(find.text('Alkenes, Stereochemistry'), findsOneWidget);
    expect(find.textContaining('in 14d'), findsOneWidget);
    expect(find.text('12 days remaining'), findsOneWidget);
  });

  testWidgets('Onboarding Skip to dashboard navigates straight to Home', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState();
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip to dashboard'));
    await tester.pumpAndSettle();

    expect(state.settings.hasCompletedOnboarding, isTrue);
    expect(find.textContaining('Take a soft breath'), findsOneWidget);
  });

  testWidgets('Exam management adds, edits, completes topics, confirms delete, and syncs Home',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true, emptyExams: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    // Open Planner -> Exams tab
    await tester.tap(find.text('Planner').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();

    // Helpful empty state
    expect(find.text('No exams added yet'), findsOneWidget);

    // Add exam with validation check
    await tester.tap(find.text('Add exam'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add exam').last);
    await tester.pumpAndSettle();
    expect(find.text('Please enter a subject name to continue.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Subject name *'), 'Physics');
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes (optional)'),
      'Bring formula sheet',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Starting topics (optional, comma-separated)'),
      'Optics',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add exam').last);
    await tester.pumpAndSettle();

    expect(find.text('Physics'), findsWidgets);
    expect(find.text('Bring formula sheet'), findsOneWidget);
    expect(find.text('Optics'), findsOneWidget);

    // Add a second topic
    await tester.tap(find.text('Add topic'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Topic title *'),
      'Waves & Sound',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add topic'));
    await tester.pumpAndSettle();
    expect(find.text('Waves & Sound'), findsOneWidget);
    expect(find.text('0 of 2 topics complete'), findsOneWidget);

    // Edit exam notes and verify update
    await tester.tap(find.byTooltip('Edit Physics'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Notes (optional)'),
      'Formula sheet + calculator',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Formula sheet + calculator'), findsOneWidget);

    // Complete first topic via accessible Semantics label
    await tester.tap(find.bySemanticsLabel('Mark Optics as complete'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 topics complete'), findsOneWidget);

    // Schedule topic into Planner
    await tester.tap(find.text('+ Plan today').first);
    await tester.pumpAndSettle();

    // Verify synced on Home dashboard
    await tester.tap(find.text('Home').first);
    await tester.pumpAndSettle();
    expect(find.text('Physics'), findsWidgets);
    expect(find.text('1 of 2 · 50%'), findsOneWidget);

    // Return to Exams & topics and delete with confirmation
    await tester.tap(find.text('Manage exams'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove Physics'));
    await tester.pumpAndSettle();
    expect(find.text('Remove Physics?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();

    expect(find.text('No exams added yet'), findsOneWidget);
    expect(state.exams, isEmpty);
  });

  test('CountdownPlanGenerator respects daily limits, adds review, and adjusts tight plans', () {
    final today = DateTime(2026, 12, 26);

    // 1. Spacious 5-day exam with 60m/day cap
    final spaciousExam = UpcomingExam(
      id: 'ex-spacious',
      subject: 'Biology',
      topic: 'Cells, Genetics, Enzymes',
      dateLabel: 'Dec 31',
      daysAway: 5,
      tone: 'sage',
      comfortPercent: 0,
      comfortLabel: 'Start',
      examDateIso: today.add(const Duration(days: 5)).toIso8601String(),
      topics: const [
        ExamTopic(id: 't1', title: 'Cells', effortMinutes: 25, effortLabel: 'Light'),
        ExamTopic(id: 't2', title: 'Genetics', effortMinutes: 30, effortLabel: 'Steady'),
        ExamTopic(id: 't3', title: 'Enzymes', effortMinutes: 25, effortLabel: 'Light'),
      ],
    );

    final plan = CountdownPlanGenerator.generate(
      exam: spaciousExam,
      dailyLimitMinutes: 60,
      preferredBreakMinutes: 5,
      todayOverride: today,
    );

    expect(plan.isTight, isFalse);
    expect(plan.totalReviewMinutes, greaterThan(0));
    final byDate = <String, int>{};
    for (final task in plan.tasks) {
      byDate[task.dateIso] = (byDate[task.dateIso] ?? 0) + task.durationMinutes;
    }
    for (final mins in byDate.values) {
      expect(mins, lessThanOrEqualTo(60));
    }

    // 2. Tight 2-day exam with 30m/day cap (60m capacity vs 105m needed)
    final tightExam = UpcomingExam(
      id: 'ex-tight',
      subject: 'Calculus',
      topic: 'Integrals, Series, Proofs',
      dateLabel: 'Dec 28',
      daysAway: 2,
      tone: 'blue',
      comfortPercent: 0,
      comfortLabel: 'Start',
      examDateIso: today.add(const Duration(days: 2)).toIso8601String(),
      topics: const [
        ExamTopic(id: 'c1', title: 'Integrals', effortMinutes: 35, effortLabel: 'Steady'),
        ExamTopic(id: 'c2', title: 'Series', effortMinutes: 35, effortLabel: 'Steady'),
        ExamTopic(id: 'c3', title: 'Proofs', effortMinutes: 35, effortLabel: 'Steady'),
      ],
    );

    final tightPlan = CountdownPlanGenerator.generate(
      exam: tightExam,
      dailyLimitMinutes: 30,
      preferredBreakMinutes: 5,
      todayOverride: today,
    );
    expect(tightPlan.isTight, isTrue);
    expect(tightPlan.isAdjustedPlan, isFalse);

    final adjustedPlan = CountdownPlanGenerator.generate(
      exam: tightExam,
      dailyLimitMinutes: 30,
      preferredBreakMinutes: 5,
      adjustedForTightTime: true,
      todayOverride: today,
    );
    expect(adjustedPlan.isAdjustedPlan, isTrue);
    expect(adjustedPlan.unscheduledMinutes, 0);
    final adjByDate = <String, int>{};
    for (final task in adjustedPlan.tasks) {
      adjByDate[task.dateIso] = (adjByDate[task.dateIso] ?? 0) + task.durationMinutes;
    }
    for (final mins in adjByDate.values) {
      expect(mins, lessThanOrEqualTo(30));
    }
  });

  testWidgets('Countdown planner generates plan, switches day/week, completes task, and syncs Home',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    // Open Planner -> Countdown tab
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Planner'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Countdown'));
    await tester.pumpAndSettle();

    Future<void> tapVisible(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    expect(find.text('Generate countdown plan'), findsOneWidget);
    await tapVisible(find.text('Generate countdown plan'));

    expect(find.text('Today’s next task'), findsOneWidget);
    expect(find.text('Day'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);

    // Switch to Week view and confirm Week 1 appears without overflow
    await tapVisible(find.text('Week'));
    expect(find.textContaining('Week 1'), findsOneWidget);

    // Switch back to Day view and mark Today's next task done
    await tapVisible(find.text('Day'));
    await tapVisible(find.text('Mark done'));

    // Confirm synced state inside exam & plan
    final activePlan = state.countdownPlanFor(state.selectedCountdownExam!.id)!;
    expect(activePlan.completedTasksCount, greaterThanOrEqualTo(1));

    // Confirm stale banner triggers when exam details change
    state.addTopicToExam(
      state.selectedCountdownExam!.id,
      title: 'Bonus calm topic',
      effortMinutes: 20,
      effortLabel: 'Light',
    );
    await tester.pumpAndSettle();
    expect(find.text('Update plan'), findsOneWidget);
    await tapVisible(find.text('Update plan'));
    expect(find.text('Update plan'), findsNothing);
  });

  testWidgets('Guided breathing supports intro, pause, restart, finish, check-in, and return',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    state.updateSettings(state.settings.copyWith(reduceMotion: true));
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tapVisible(find.text('I’m feeling anxious'));
    expect(find.text('Start breathing'), findsOneWidget);
    expect(find.text('Leave'), findsOneWidget);

    await tapVisible(find.text('Start breathing'));
    expect(find.textContaining('Cycle 1 of 3'), findsOneWidget);

    await tapVisible(find.text('Pause'));
    expect(find.text('Paused — take your time'), findsOneWidget);

    await tapVisible(find.text('Finish'));
    expect(find.text('How do you feel now? (optional)'), findsOneWidget);
    await tapVisible(find.text('Much calmer'));
    await tapVisible(find.text('Save check-in'));
    expect(find.text('Check-in saved to your Progress reflections.'), findsOneWidget);

    await tapVisible(find.text('Return to study plan'));
    expect(find.text('Calm Revision Planner'), findsOneWidget);
    expect(state.activePlannerTab, PlannerTab.countdown);
  });

  testWidgets('5-4-3-2-1 Grounding walks through steps, pauses, finishes, and lets user leave',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    state.openCalmTool(CalmToolTab.grounding);
    await tester.pumpAndSettle();

    expect(find.text('Start grounding'), findsOneWidget);
    await tapVisible(find.text('Start grounding'));
    expect(find.textContaining('Step 1 of 5'), findsOneWidget);

    await tapVisible(find.text('Next step'));
    expect(find.textContaining('Step 2 of 5'), findsOneWidget);

    await tapVisible(find.text('Pause'));
    expect(find.text('Paused gently'), findsOneWidget);

    await tapVisible(find.text('Resume').first);
    expect(find.text('4 things to feel'), findsOneWidget);

    // Finish early -> post-exercise reflection appears
    await tapVisible(find.text('Finish'));
    expect(find.text('Well done for pausing.'), findsOneWidget);
    expect(find.text('How do you feel now? (optional)'), findsOneWidget);

    // Repeat and verify Leave returns home safely
    await tapVisible(find.text('Practice again'));
    expect(find.text('Start grounding'), findsOneWidget);
    await tapVisible(find.text('Leave'));
    expect(find.textContaining('Take a soft breath'), findsOneWidget);
  });

  testWidgets('Study timer stays active across navigation, logs session, and shows break reminder',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    // Start studying from Home (auto-links next uncompleted task!)
    await tapVisible(find.text('Start studying'));
    expect(find.text('Study & Break Timer'), findsOneWidget);

    await tapVisible(find.text('Start session'));
    expect(find.text('Focusing gently'), findsOneWidget);

    // Navigate away to Home — persistent mini-banner stays visible!
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Home'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Open timer'), findsOneWidget);

    // Pause from persistent banner and reopen timer
    await tapVisible(find.text('Pause'));
    expect(find.text('Resume'), findsOneWidget);
    await tapVisible(find.text('Open timer'));
    expect(find.text('Paused · take a breath'), findsOneWidget);

    // Finish & mark linked task done -> visible break reminder appears
    await tapVisible(find.text('Finish & mark done'));
    expect(find.text('Lovely work — time for a gentle break.'), findsOneWidget);

    // Adjust break length and start break, then skip/end cleanly
    await tapVisible(find.text('10m break'));
    expect(find.text('Start 10m break'), findsOneWidget);
    await tapVisible(find.text('Start 10m break'));
    expect(find.text('Resting softly'), findsOneWidget);
    await tapVisible(find.text('End break'));
    expect(find.text('Ready to begin'), findsOneWidget);

    // Confirm session logged on Progress page
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Progress'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Study sessions'), findsOneWidget);
    expect(find.text('Recent study & calm logs'), findsOneWidget);
    expect(state.studySessionLogs.length, greaterThanOrEqualTo(2));
  });

  testWidgets('Positive Self-Talk browses situations, saves favorites, and creates custom scripts',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    state.openCalmTool(CalmToolTab.selfTalk);
    await tester.pumpAndSettle();

    expect(find.text('Positive Self-Talk'), findsOneWidget);

    // Create a custom script with validation check
    await tester.tap(find.text('New script'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save script'));
    await tester.pumpAndSettle();
    expect(find.text('Please write a short supportive sentence first.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Your supportive script *'),
      'One calm question at a time is always enough.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save script'));
    await tester.pumpAndSettle();

    expect(find.textContaining('One calm question at a time'), findsOneWidget);
    expect(state.customScripts.length, 1);

    // Filter to My scripts and toggle favorite
    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tapVisible(find.text('My scripts (1)'));
    await tapVisible(find.byTooltip('Save to favorites'));
    expect(state.favoriteScriptIds.contains(state.customScripts.first.id), isTrue);

    // Delete custom script with confirmation
    await tapVisible(find.byTooltip('Delete script'));
    await tapVisible(find.widgetWithText(FilledButton, 'Delete'));
    expect(find.text('No personal scripts yet'), findsOneWidget);
  });

  testWidgets('Worry-to-Plan validates, creates action card, adds to Planner, and completes',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    state.openCalmTool(CalmToolTab.worryToPlan);
    await tester.pumpAndSettle();

    expect(find.text('No action cards yet'), findsOneWidget);

    // Validation blocks empty submission
    await tapVisible(find.text('Create calm action card'));
    expect(find.text('Write down what’s on your mind — even a few words help.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'What exam worry is sitting with you? *'),
      'Worried about forgetting formulas',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'What small part can you gently influence today? *'),
      'Practicing 3 key formulas calmly',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'One calm step you can take *'),
      'Write 3 formula cards',
    );
    await tapVisible(find.text('Create calm action card'));

    expect(find.text('Next step: Write 3 formula cards'), findsOneWidget);
    final sessionsBefore = state.sessions.length;

    // Add to Planner -> real session created!
    await tapVisible(find.text('Add to Planner'));
    expect(find.text('View in Planner'), findsOneWidget);
    expect(state.sessions.length, sessionsBefore + 1);

    // Mark complete
    await tapVisible(find.text('Mark complete'));
    expect(state.worryActionCards.first.completed, isTrue);
  });

  testWidgets('Settings updates study/break prefs, clears data with confirmation, and Progress shows empty states',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ExamCalmState(onboardingCompleted: true);
    await tester.pumpWidget(ExamCalmApp(state: state));
    await tester.pumpAndSettle();

    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Settings'),
    ));
    await tester.pumpAndSettle();

    // Update study session, break length, and daily comfort limit
    await tapVisible(find.text('35m'));
    await tapVisible(find.text('10m break'));
    await tapVisible(find.text('2h'));
    expect(state.settings.preferredSessionMinutes, 35);
    expect(state.settings.preferredBreakMinutes, 10);
    expect(state.settings.dailyStudyMinutes, 120);

    // Clear all saved data with confirmation
    await tapVisible(find.text('Clear all data'));
    expect(find.text('Clear all saved app data?'), findsOneWidget);
    await tapVisible(find.widgetWithText(FilledButton, 'Clear all data'));

    expect(state.exams, isEmpty);
    expect(state.sessions, isEmpty);
    expect(state.moodLogs, isEmpty);
    expect(state.studySessionLogs, isEmpty);

    // Verify helpful empty states in Progress
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Progress'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tasks completed'), findsOneWidget);
    expect(find.text('No upcoming exams yet'), findsOneWidget);
    expect(
      find.textContaining('No check-ins recorded yet.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('No study or calm sessions logged yet.'),
      findsOneWidget,
    );
  });

  test('Full state survives SharedPreferences reload and exam edit syncs countdown plan',
      () async {
    SharedPreferences.setMockInitialValues({});

    final state1 = ExamCalmState();
    state1.completeOnboarding(
      studentName: 'Meera',
      examSubject: 'Physics',
      examDate: DateTime.now().add(const Duration(days: 8)),
      topics: const ['Optics', 'Waves'],
      dailyStudyMinutes: 90,
      sessionMinutes: 35,
      breakMinutes: 10,
      moodId: 'calm',
      moodNote: 'Starting softly.',
    );

    final physicsId = state1.exams.firstWhere((e) => e.subject == 'Physics').id;
    final plan = state1.generateCountdownPlan(physicsId, dailyLimitMinutes: 90)!;
    expect(plan.examSubject, 'Physics');

    // Finish a study session & calm activity so weeklyRhythm updates
    state1.selectTimerTask(
      taskId: plan.tasks.first.id,
      examId: physicsId,
      source: 'countdown',
      subject: 'Physics',
      title: plan.tasks.first.title,
      tone: 'lavender',
      durationMinutes: 25,
    );
    state1.startStudyTimer(minutes: 25);
    state1.endStudyTimer(markTaskComplete: true);
    state1.logCalmActivity(
      toolName: 'Box Breathing',
      durationMinutes: 4,
      tone: 'blue',
    );
    state1.addCustomScript(
      situation: 'Before an exam',
      prompt: 'Walking in',
      script: 'I can answer one question at a time.',
    );
    state1.addWorryActionCard(
      worry: 'Running out of time',
      inMyControl: 'Reading calmly first',
      nextAction: 'Do 2 practice problems',
    );

    // Rename exam and verify countdown plan & timer stay synced
    state1.updateExam(
      id: physicsId,
      subject: 'Applied Physics',
      examDate: DateTime.now().add(const Duration(days: 10)),
      notes: 'Updated notes',
    );
    expect(state1.countdownPlanFor(physicsId)!.examSubject, 'Applied Physics');
    expect(state1.studyTimer.linkedSubject, 'Applied Physics');

    // Give async SharedPreferences save a microtask tick
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final expectedStudyLast = state1.weeklyRhythm.last.studyMinutes;
    final expectedCalmLast = state1.weeklyRhythm.last.calmMinutes;

    // Fresh instance loads from disk
    final state2 = ExamCalmState();
    await state2.loadFromDisk();

    expect(state2.settings.hasCompletedOnboarding, isTrue);
    expect(state2.settings.name, 'Meera');
    expect(state2.settings.preferredSessionMinutes, 35);
    expect(state2.settings.preferredBreakMinutes, 10);
    expect(state2.exams.any((e) => e.subject == 'Applied Physics'), isTrue);
    expect(state2.countdownPlanFor(physicsId)!.examSubject, 'Applied Physics');
    expect(state2.weeklyRhythm.last.studyMinutes, expectedStudyLast);
    expect(state2.weeklyRhythm.last.calmMinutes, expectedCalmLast);
    expect(state2.studySessionLogs.length, greaterThanOrEqualTo(2));
    expect(state2.customScripts.length, 1);
    expect(state2.worryActionCards.length, 1);
  });
}
