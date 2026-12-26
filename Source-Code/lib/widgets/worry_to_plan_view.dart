import 'package:flutter/material.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import 'calm_widgets.dart';

const _controlIdeas = [
  'What I spend the next 15 minutes on',
  'Taking a calm breath & sipping water',
  'Reviewing just one summary page',
  'Asking a classmate or teacher one question',
];

const _actionDurations = [10, 15, 20, 25];

class WorryToPlanView extends StatefulWidget {
  const WorryToPlanView({super.key});

  @override
  State<WorryToPlanView> createState() => _WorryToPlanViewState();
}

class _WorryToPlanViewState extends State<WorryToPlanView> {
  final _worryCtrl = TextEditingController();
  final _controlCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();
  int _durationMinutes = 15;

  String? _worryError;
  String? _controlError;
  String? _actionError;

  @override
  void dispose() {
    _worryCtrl.dispose();
    _controlCtrl.dispose();
    _actionCtrl.dispose();
    super.dispose();
  }

  void _handleCreateCard() {
    final worry = _worryCtrl.text.trim();
    final control = _controlCtrl.text.trim();
    final action = _actionCtrl.text.trim();

    setState(() {
      _worryError = worry.isEmpty
          ? 'Write down what’s on your mind — even a few words help.'
          : null;
      _controlError = control.isEmpty
          ? 'Note one small part that is within your reach right now.'
          : null;
      _actionError = action.isEmpty
          ? 'Choose one tiny, gentle next step you could try.'
          : null;
    });

    if (_worryError != null || _controlError != null || _actionError != null) {
      return;
    }

    ExamCalmScope.of(context).addWorryActionCard(
      worry: worry,
      inMyControl: control,
      nextAction: action,
      durationMinutes: _durationMinutes,
    );

    _worryCtrl.clear();
    _controlCtrl.clear();
    _actionCtrl.clear();
    setState(() => _durationMinutes = 15);
    showCalmSnack(context, 'Turned your worry into a calm action card.');
  }

  Future<void> _confirmDelete(BuildContext context, WorryActionCard card) async {
    final state = ExamCalmScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove action card?'),
        content: const Text(
          'This removes the card from your Worry-to-Plan list. Anything already sent to Planner stays safe there.',
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.calm.sand,
              foregroundColor: ctx.calm.onAccent,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      state.deleteWorryActionCard(card.id);
      showCalmSnack(context, 'Action card removed.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;
    final cards = state.worryActionCards;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Guided 3-step converter card
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(icon: Icons.transform_rounded, tone: 'sage'),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Worry-to-Plan Converter',
                            style: Theme.of(context).textTheme.titleLarge),
                        Text(
                          'Gently sort a busy thought into one tiny, doable step.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Step 1
              const SectionEyebrow(icon: Icons.edit_outlined, label: '1 · Name the worry', tone: 'lavender'),
              const SizedBox(height: 8),
              TextField(
                controller: _worryCtrl,
                maxLines: 2,
                onChanged: (_) {
                  if (_worryError != null) setState(() => _worryError = null);
                },
                decoration: InputDecoration(
                  labelText: 'What exam worry is sitting with you? *',
                  hintText: 'e.g., I’m worried I won’t finish revising Calculus in time.',
                  errorText: _worryError,
                ),
              ),
              const SizedBox(height: 16),

              // Step 2
              const SectionEyebrow(icon: Icons.check_circle_outline_rounded, label: '2 · What is in my control', tone: 'blue'),
              const SizedBox(height: 8),
              TextField(
                controller: _controlCtrl,
                maxLines: 2,
                onChanged: (_) {
                  if (_controlError != null) setState(() => _controlError = null);
                },
                decoration: InputDecoration(
                  labelText: 'What small part can you gently influence today? *',
                  hintText: 'e.g., Working through 2 easy example problems before tea.',
                  errorText: _controlError,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _controlIdeas.map((idea) {
                  return ActionChip(
                    label: Text(idea, style: const TextStyle(fontSize: 12)),
                    backgroundColor: p.blueTint,
                    side: BorderSide(color: p.blueTintStrong),
                    shape: const StadiumBorder(),
                    onPressed: () {
                      setState(() {
                        _controlCtrl.text = idea;
                        _controlError = null;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Step 3
              const SectionEyebrow(icon: Icons.directions_walk_rounded, label: '3 · One small next action', tone: 'sage'),
              const SizedBox(height: 8),
              TextField(
                controller: _actionCtrl,
                onChanged: (_) {
                  if (_actionError != null) setState(() => _actionError = null);
                },
                decoration: InputDecoration(
                  labelText: 'One calm step you can take *',
                  hintText: 'e.g., Try 2 substitution examples without a stopwatch',
                  errorText: _actionError,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Time needed:',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.inkMuted),
                  ),
                  ..._actionDurations.map((m) {
                    final selected = _durationMinutes == m;
                    return ChoiceChip(
                      label: Text('${m}m'),
                      selected: selected,
                      onSelected: (_) => setState(() => _durationMinutes = m),
                      selectedColor: p.sageTint,
                      side: BorderSide(color: selected ? p.sage : p.border),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        color: selected ? p.sage : p.inkSecondary,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      ),
                      shape: const StadiumBorder(),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: p.sage),
                onPressed: _handleCreateCard,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('Create calm action card'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Saved Action Cards
        Text(
          'Your saved action cards (${cards.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        if (cards.isEmpty)
          CalmCard(
            color: p.blueTint,
            borderColor: p.blueTintStrong,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No action cards yet', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'When a worry shows up, write it above and turn it into a gentle step you can send right into your Planner.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          )
        else
          ...cards.map(
            (card) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CalmCard(
                color: card.completed ? p.sageTint : p.surface,
                borderColor: card.completed ? p.sageTintStrong : p.border,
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
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            TonePill(
                              label: card.completed ? 'Completed' : 'Action card',
                              tone: card.completed ? 'sage' : 'blue',
                            ),
                            NeutralPill(label: '${card.durationMinutes} min'),
                            if (card.addedToPlanner)
                              const TonePill(label: 'In Planner', tone: 'lavender'),
                          ],
                        ),
                        IconButton(
                          tooltip: 'Remove action card',
                          onPressed: () => _confirmDelete(context, card),
                          icon: Icon(Icons.delete_outline_rounded, size: 19, color: p.inkMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Worry: “${card.worry}”',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'In my control: ${card.inMyControl}',
                      style: TextStyle(fontSize: 13.5, color: p.inkSecondary),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: card.completed ? p.surface : p.sageTint,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.sageTintStrong),
                      ),
                      child: Text(
                        'Next step: ${card.nextAction}',
                        style: TextStyle(
                          fontSize: 14.8,
                          fontWeight: FontWeight.w600,
                          color: card.completed ? p.sage : p.inkPrimary,
                          decoration: card.completed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (!card.addedToPlanner)
                          FilledButton.icon(
                            onPressed: () {
                              state.addWorryActionToPlanner(card.id);
                              showCalmSnack(
                                context,
                                'Added “${card.nextAction}” to Today’s Planner.',
                              );
                            },
                            icon: const Icon(Icons.event_note_rounded, size: 17),
                            label: const Text('Add to Planner'),
                          )
                        else
                          OutlinedButton.icon(
                            onPressed: () => state.openPlannerTab(PlannerTab.routine),
                            icon: const Icon(Icons.open_in_new_rounded, size: 16),
                            label: const Text('View in Planner'),
                          ),
                        OutlinedButton.icon(
                          onPressed: () {
                            final done = state.toggleWorryActionCompleted(card.id);
                            showCalmSnack(
                              context,
                              done
                                  ? 'Lovely step — marked complete.'
                                  : 'Moved back to active.',
                            );
                          },
                          icon: Icon(
                            card.completed
                                ? Icons.replay_rounded
                                : Icons.check_rounded,
                            size: 17,
                          ),
                          label: Text(card.completed ? 'Reopen' : 'Mark complete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
