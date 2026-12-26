import 'package:flutter/material.dart';
import '../data/seed_data.dart';
import '../models/exam_calm_models.dart';
import '../state/app_state.dart';
import '../theme/exam_calm_theme.dart';
import 'calm_widgets.dart';

class SelfTalkView extends StatefulWidget {
  const SelfTalkView({super.key});

  @override
  State<SelfTalkView> createState() => _SelfTalkViewState();
}

class _SelfTalkViewState extends State<SelfTalkView> {
  String _filter = 'All';
  final Set<String> _readIds = {};

  static const _filters = [
    'All',
    'Favorites',
    'My scripts',
    ...SeedData.selfTalkSituations,
  ];

  String _toneForSituation(String situation) {
    switch (situation) {
      case 'Overwhelmed':
        return 'lavender';
      case 'Comparison':
        return 'blue';
      case 'Before an exam':
        return 'sage';
      case 'After a tough day':
      default:
        return 'sand';
    }
  }

  Future<void> _openScriptSheet(BuildContext context, {SelfTalkScript? existing}) async {
    final state = ExamCalmScope.of(context);
    final promptCtrl = TextEditingController(text: existing?.prompt ?? '');
    final scriptCtrl = TextEditingController(text: existing?.script ?? '');
    String situation = existing?.situation ?? SeedData.selfTalkSituations.first;
    String? errorMsg;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.calm.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final p = ctx.calm;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(ctx).bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          existing == null
                              ? 'Write a personal script'
                              : 'Edit personal script',
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close form',
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    'Use words you would offer to a close friend before an exam.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Situation',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: p.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: SeedData.selfTalkSituations.map((s) {
                      final selected = situation == s;
                      return ChoiceChip(
                        label: Text(s),
                        selected: selected,
                        onSelected: (_) => setSheetState(() => situation = s),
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
                  const SizedBox(height: 14),
                  TextField(
                    controller: promptCtrl,
                    decoration: const InputDecoration(
                      labelText: 'When does this help? (optional)',
                      hintText: 'e.g., When I freeze on the first math question',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: scriptCtrl,
                    maxLines: 3,
                    onChanged: (_) {
                      if (errorMsg != null) setSheetState(() => errorMsg = null);
                    },
                    decoration: InputDecoration(
                      labelText: 'Your supportive script *',
                      hintText: 'e.g., I can skip to an easier question and come back calmly.',
                      errorText: errorMsg,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: p.sage),
                        onPressed: () {
                          final text = scriptCtrl.text.trim();
                          if (text.isEmpty) {
                            setSheetState(
                              () => errorMsg = 'Please write a short supportive sentence first.',
                            );
                            return;
                          }
                          if (existing == null) {
                            state.addCustomScript(
                              situation: situation,
                              prompt: promptCtrl.text,
                              script: text,
                            );
                            Navigator.of(ctx).pop();
                            showCalmSnack(context, 'Personal script saved.');
                          } else {
                            state.updateCustomScript(
                              id: existing.id,
                              situation: situation,
                              prompt: promptCtrl.text,
                              script: text,
                            );
                            Navigator.of(ctx).pop();
                            showCalmSnack(context, 'Personal script updated.');
                          }
                        },
                        icon: const Icon(Icons.check_rounded, size: 17),
                        label: Text(existing == null ? 'Save script' : 'Save changes'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteScript(BuildContext context, SelfTalkScript script) async {
    final state = ExamCalmScope.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete personal script?'),
        content: const Text(
          'This removes your custom reminder from Positive Self-Talk. You can always write a new one later.',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      state.deleteCustomScript(script.id);
      showCalmSnack(context, 'Personal script deleted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ExamCalmScope.of(context);
    final p = context.calm;

    final allScripts = state.allSelfTalkScripts;
    final filtered = allScripts.where((s) {
      if (_filter == 'All') return true;
      if (_filter == 'Favorites') return state.favoriteScriptIds.contains(s.id);
      if (_filter == 'My scripts') return s.isCustom;
      return s.situation == _filter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const IconBadge(icon: Icons.chat_bubble_outline_rounded, tone: 'lavender'),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Positive Self-Talk',
                                style: Theme.of(context).textTheme.titleLarge),
                            Text('Short, gentle reminders for tricky exam moments.',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  FilledButton.icon(
                    onPressed: () => _openScriptSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('New script'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _filters.map((f) {
                  final selected = _filter == f;
                  return ChoiceChip(
                    label: Text(
                      f == 'Favorites'
                          ? 'Favorites (${state.favoriteScriptIds.length})'
                          : f == 'My scripts'
                              ? 'My scripts (${state.customScripts.length})'
                              : f,
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = f),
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          CalmCard(
            color: p.lavenderTint,
            borderColor: p.lavenderTintStrong,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _filter == 'Favorites'
                      ? 'No favorite scripts yet'
                      : 'No personal scripts yet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  _filter == 'Favorites'
                      ? 'Tap the heart on any reminder that feels comforting to keep it close here.'
                      : 'Write a kind sentence in your own voice for moments when exam nerves show up.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (_filter == 'My scripts') ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _openScriptSheet(context),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: const Text('Write my first script'),
                  ),
                ],
              ],
            ),
          )
        else
          ...filtered.map((item) {
            final isFav = state.favoriteScriptIds.contains(item.id);
            final isRead = _readIds.contains(item.id);
            final tone = _toneForSituation(item.situation);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CalmCard(
                color: isRead ? p.sageTint : p.surface,
                borderColor: isRead ? p.sageTintStrong : p.border,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            TonePill(label: item.situation, tone: tone),
                            if (item.isCustom)
                              const NeutralPill(label: 'My script'),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: isFav ? 'Remove from favorites' : 'Save to favorites',
                              onPressed: () {
                                final added = state.toggleFavoriteScript(item.id);
                                showCalmSnack(
                                  context,
                                  added
                                      ? 'Saved to your favorite scripts.'
                                      : 'Removed from favorites.',
                                );
                              },
                              icon: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isFav ? p.lavender : p.inkMuted,
                                size: 20,
                              ),
                            ),
                            if (item.isCustom) ...[
                              IconButton(
                                tooltip: 'Edit script',
                                onPressed: () => _openScriptSheet(context, existing: item),
                                icon: Icon(Icons.edit_outlined,
                                    size: 19, color: p.inkSecondary),
                              ),
                              IconButton(
                                tooltip: 'Delete script',
                                onPressed: () => _confirmDeleteScript(context, item),
                                icon: Icon(Icons.delete_outline_rounded,
                                    size: 19, color: p.inkMuted),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.prompt,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '“${item.script}”',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: p.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          setState(() {
                            if (isRead) {
                              _readIds.remove(item.id);
                            } else {
                              _readIds.add(item.id);
                            }
                          });
                        },
                        icon: Icon(
                          isRead ? Icons.check_circle_rounded : Icons.eco_outlined,
                          size: 17,
                          color: p.sage,
                        ),
                        label: Text(
                          isRead ? 'Read softly' : 'Mark as read',
                          style: TextStyle(color: p.sage),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
