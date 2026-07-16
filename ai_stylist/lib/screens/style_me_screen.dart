import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'add_item_screen.dart';

/// 2d — Style me: outfit stack built by the stylist engine, with per-slot
/// swap ↻ (opens the 3a sheet) and lock 🔒, plus shuffle / save.
class StyleMeScreen extends StatelessWidget {
  const StyleMeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (!state.canStyle) return _NotEnoughItems(state: state);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Style me', style: AppText.heading(24)),
                StyleChip('AI pick · ${state.matchPercent}% match',
                    style: ChipStyle.accent, mono: true, fontSize: 12),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                children: [
                  Expanded(flex: 4, child: _Slot(state: state, category: ItemCategory.top)),
                  const SizedBox(height: 12),
                  Expanded(flex: 4, child: _Slot(state: state, category: ItemCategory.bottom)),
                  const SizedBox(height: 12),
                  Expanded(flex: 3, child: _Slot(state: state, category: ItemCategory.shoes)),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('↻ swaps that piece · 🔒 keeps it when you shuffle',
                        style: AppText.body(13, color: AppColors.cocoaFaded(.5))),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(child: BigButton('⟳ Shuffle', onTap: state.shuffle)),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: BigButton('Save look', primary: true,
                              onTap: () => _saveLook(context, state)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveLook(BuildContext context, AppState state) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Name this look', style: AppText.heading(17)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppText.body(15),
          decoration: InputDecoration(
            hintText: 'e.g. Sat brunch',
            hintStyle: AppText.body(15, color: AppColors.cocoaFaded(.4)),
          ),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel', style: AppText.body(14, color: AppColors.cocoaFaded(.6))),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text('save ♥', style: AppText.body(14, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (name == null) return;
    final look = state.saveCurrentLook(name.trim().isEmpty ? 'Untitled look' : name.trim());
    if (look != null && context.mounted) showToast(context, '“${look.name}” saved ♥');
  }
}

class _NotEnoughItems extends StatelessWidget {
  const _NotEnoughItems({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final missing = [
      for (final c in ItemCategory.values)
        if (state.byCategory(c).isEmpty) c.label,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Almost there', textAlign: TextAlign.center, style: AppText.heading(18)),
            const SizedBox(height: 10),
            Text(
                'The stylist needs at least one top, bottom and pair of shoes.\n'
                'Still missing: ${missing.join(', ')}.',
                textAlign: TextAlign.center,
                style: AppText.body(14, color: AppColors.cocoaFaded(.55))),
            const SizedBox(height: 22),
            BigButton('Scan an item', primary: true, onTap: () {
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddItemScreen()));
            }),
          ],
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({required this.state, required this.category});

  final AppState state;
  final ItemCategory category;

  @override
  Widget build(BuildContext context) {
    final item = state.slotItem(category)!;
    final locked = state.slotLocked(category);
    return Row(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ItemThumb(item, emphasized: true, fontSize: 12),
              Positioned(
                left: 8, bottom: 8,
                child: StyleChip('${category.label.toUpperCase()} — ${item.name}',
                    mono: true, dense: true, fontSize: 10),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RoundControl(Icons.refresh, onTap: () => _openSwapSheet(context)),
            const SizedBox(height: 8),
            RoundControl(
              locked ? Icons.lock : Icons.lock_open,
              active: locked,
              filled: locked,
              onTap: () => state.toggleLock(category),
            ),
          ],
        ),
      ],
    );
  }

  void _openSwapSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      barrierColor: AppColors.cocoaFaded(.45),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => SwapSheet(category: category),
    );
  }
}

/// 3a — swap sheet: alternatives for one slot, ranked by the engine.
class SwapSheet extends StatefulWidget {
  const SwapSheet({super.key, required this.category});

  final ItemCategory category;

  @override
  State<SwapSheet> createState() => _SwapSheetState();
}

class _SwapSheetState extends State<SwapSheet> {
  ClosetItem? _selected;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final current = state.slotItem(widget.category)!;
    final candidates = state.swapCandidates(widget.category);
    if (_selected == null && candidates.isNotEmpty) {
      _selected = candidates.first.item;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44, height: 5,
                decoration: BoxDecoration(
                    color: AppColors.cocoaFaded(.2), borderRadius: BorderRadius.circular(99)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Swap the ${widget.category.label}', style: AppText.heading(17)),
                Text('ranked by match', style: AppText.mono(12)),
              ],
            ),
            const SizedBox(height: 14),
            if (candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                    'No other ${widget.category.plural.toLowerCase()} in your closet yet — scan a few more.',
                    textAlign: TextAlign.center,
                    style: AppText.body(14, color: AppColors.cocoaFaded(.55))),
              )
            else
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: .78,
                children: [
                  for (final c in candidates.take(5))
                    _tile(c.item, '${c.score}%', selected: c.item == _selected, onTap: () {
                      setState(() => _selected = c.item);
                    }),
                  _tile(current, 'on now', selected: false, onTap: null),
                ],
              ),
            const SizedBox(height: 14),
            BigButton(
              _selected == null ? 'Nothing to swap in' : 'Use ${_selected!.name}',
              primary: true,
              onTap: _selected == null
                  ? null
                  : () {
                      state.swapSlot(widget.category, _selected!);
                      Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(ClosetItem item, String badge, {required bool selected, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: ItemThumb(item, emphasized: selected),
            ),
          ),
          const SizedBox(height: 6),
          StyleChip(badge,
              style: selected ? ChipStyle.accent : ChipStyle.outline,
              mono: true, dense: true, fontSize: 11),
        ],
      ),
    );
  }
}
