import 'package:flutter/material.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import '../widgets/calm_widgets.dart';

const _sessionLengths = [15, 25, 35, 45];
const _breakLengths = [5, 10, 15];
const _dailyLimits = [30, 60, 90, 120, 150, 180];

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _noteCtrl;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final s = ExamCalmScope.of(context).settings;
      _nameCtrl = TextEditingController(text: s.name);
      _noteCtrl = TextEditingController(text: s.greetingNote);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmRestoreSample(BuildContext context) async {
    final state = ExamCalmScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore sample ExamCalm data?'),
        content: const Text(
          'This replaces your current revision blocks, check-ins, and preferences with the default sample routine.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep my data'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Restore defaults'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await state.resetDemoData();
      _nameCtrl.text = state.settings.name;
      _noteCtrl.text = state.settings.greetingNote;
      if (context.mounted) {
        showCalmSnack(context, 'Sample wellness data restored.');
      }
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final state = ExamCalmScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all saved app data?'),
        content: const Text(
          'This permanently clears your exams, topics, revision plans, check-ins, scripts, and timer logs on this device so you can start completely fresh.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep my data'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.calm.sand,
              foregroundColor: ctx.calm.onAccent,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear all data'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await state.clearAllAppData();
      _nameCtrl.text = state.settings.name;
      _noteCtrl.text = state.settings.greetingNote;
      if (context.mounted) {
        showCalmSnack(context, 'All saved data cleared. Fresh start ready.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final s = state.settings;
    final p = context.calm;
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final nextExam = state.nextExam;

    final profileCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile & greeting', style: Theme.of(context).textTheme.titleLarge),
          Text('Saved privately on this device.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'First name or nickname'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Daily encouragement note'),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () {
                state.updateSettings(
                  s.copyWith(
                    name: _nameCtrl.text.trim().isEmpty
                        ? 'Student'
                        : _nameCtrl.text.trim(),
                    greetingNote: _noteCtrl.text.trim(),
                  ),
                );
                showCalmSnack(context, 'Profile preferences updated.');
              },
              child: const Text('Save profile'),
            ),
          ),
        ],
      ),
    );

    final studyAndBreakCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Study & break preferences',
              style: Theme.of(context).textTheme.titleLarge),
          Text('Updates your timer, countdown plan, and Home rhythm immediately.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 14),
          Text('Study session length',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.inkMuted)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sessionLengths.map((mins) {
              final selected = s.preferredSessionMinutes == mins;
              return ChoiceChip(
                label: Text('${mins}m'),
                selected: selected,
                onSelected: (_) {
                  state.updateSettings(s.copyWith(preferredSessionMinutes: mins));
                  showCalmSnack(context, 'Default study session set to ${mins}m.');
                },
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
          const SizedBox(height: 14),
          Text('Break length',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.inkMuted)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _breakLengths.map((b) {
              final selected = s.preferredBreakMinutes == b;
              return ChoiceChip(
                label: Text('${b}m break'),
                selected: selected,
                onSelected: (_) {
                  state.updateSettings(s.copyWith(preferredBreakMinutes: b));
                  showCalmSnack(context, 'Default break length set to ${b}m.');
                },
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
          const SizedBox(height: 14),
          Text('Daily study comfort limit',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.inkMuted)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _dailyLimits.map((mins) {
              final selected = s.dailyStudyMinutes == mins;
              final label = mins >= 60
                  ? (mins % 60 == 0 ? '${mins ~/ 60}h' : '${mins ~/ 60}h 30m')
                  : '${mins}m';
              return ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) {
                  state.updateSettings(s.copyWith(dailyStudyMinutes: mins));
                  showCalmSnack(context, 'Daily comfort limit set to $label.');
                },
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
      ),
    );

    final appearanceAndPace = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppThemeMode.values.map((mode) {
                  final selected = s.themeMode == mode;
                  final icon = switch (mode) {
                    AppThemeMode.light => Icons.wb_sunny_outlined,
                    AppThemeMode.evening => Icons.dark_mode_outlined,
                    AppThemeMode.system => Icons.devices_outlined,
                  };
                  return ChoiceChip(
                    avatar: Icon(icon, size: 16,
                        color: selected ? p.lavender : p.inkSecondary),
                    label: Text(mode.label),
                    selected: selected,
                    onSelected: (_) =>
                        state.updateSettings(s.copyWith(themeMode: mode)),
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
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Exam details', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              if (nextExam == null)
                Text(
                  'No exams added yet. Add your first subject and exam date anytime.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                Text(
                  '${state.exams.length} ${state.exams.length == 1 ? 'exam' : 'exams'} tracked · Next: ${nextExam.subject} (${nextExam.dateLabel})',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () => state.openPlannerTab(PlannerTab.exams),
                    icon: const Icon(Icons.school_outlined, size: 17),
                    label: const Text('Update exam details'),
                  ),
                  OutlinedButton.icon(
                    onPressed: state.reopenOnboarding,
                    icon: const Icon(Icons.spa_outlined, size: 17),
                    label: const Text('Replay welcome setup'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    final remindersCard = CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reminders & comfort options',
              style: Theme.of(context).textTheme.titleLarge),
          Text('Adjust cues to keep revision gentle and accessible.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Gentle check-in nudges',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
            subtitle: const Text(
                'Soft visual reminders to pause for water and stretch between blocks.'),
            value: s.gentleReminders,
            onChanged: (v) =>
                state.updateSettings(s.copyWith(gentleReminders: v)),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hide exam day countdowns',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
            subtitle: const Text(
                'Show only exam dates on Home and Progress so the schedule feels calmer.'),
            value: s.hideDayCounts,
            onChanged: (v) =>
                state.updateSettings(s.copyWith(hideDayCounts: v)),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reduce subtle transitions',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
            subtitle: const Text(
                'Keep view transitions and breathing orb motion still for comfort.'),
            value: s.reduceMotion,
            onChanged: (v) =>
                state.updateSettings(s.copyWith(reduceMotion: v)),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Soft timer chime preference',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
            subtitle: const Text(
                'Visible break alerts are always shown; this remembers your audio preference.'),
            value: s.softChimes,
            onChanged: (v) =>
                state.updateSettings(s.copyWith(softChimes: v)),
          ),
        ],
      ),
    );

    final dataCard = CalmCard(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        spacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saved app data & storage',
                  style: Theme.of(context).textTheme.titleLarge),
              Text(
                'Everything stays offline on this device. You can restore defaults or clear everything cleanly.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _confirmRestoreSample(context),
                icon: const Icon(Icons.restore_rounded, size: 18),
                label: const Text('Restore sample data'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.sand,
                  side: BorderSide(color: p.sand.withValues(alpha: 0.6)),
                ),
                onPressed: () => _confirmClearAll(context),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Clear all data'),
              ),
            ],
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionEyebrow(
                icon: Icons.settings_outlined, label: 'Personal comfort'),
            const SizedBox(height: 10),
            Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Tailor ExamCalm so it feels reassuring, spacious, and genuinely supportive.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (isWide) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: profileCard),
              const SizedBox(width: 18),
              Expanded(child: appearanceAndPace),
            ],
          ),
          const SizedBox(height: 18),
          studyAndBreakCard,
        ] else ...[
          profileCard,
          const SizedBox(height: 16),
          studyAndBreakCard,
          const SizedBox(height: 16),
          appearanceAndPace,
        ],
        const SizedBox(height: 18),
        remindersCard,
        const SizedBox(height: 16),
        dataCard,
      ],
    );
  }
}
