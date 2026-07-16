import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

/// 3b — Item detail: photo, tags, wear stats, looks featuring the item,
/// "build a look around this", rename and delete.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final item = state.itemById(itemId);
    if (item == null) {
      // Deleted while open.
      return const Scaffold(body: SizedBox());
    }
    final featuring = state.looksFeaturing(item);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.arrow_back, color: AppColors.cocoa),
                  ),
                  Expanded(
                    child: Text(_capitalize(item.name),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.heading(15)),
                  ),
                  GestureDetector(
                    onTap: () => _showActions(context, state, item),
                    child: const Icon(Icons.more_horiz, color: AppColors.cocoa),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: ItemThumb(item, height: 230, emphasized: true, width: double.infinity, fontSize: 12),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in item.tags) StyleChip(tag, style: ChipStyle.filled),
                  StyleChip('✎', onTap: () => _rename(context, state, item)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Row(
                children: [
                  Text('worn ${item.wornCount}×', style: AppText.mono(12)),
                  const SizedBox(width: 16),
                  Text(
                      item.lastWorn == null
                          ? 'never worn'
                          : 'last: ${item.daysSinceWorn} days ago',
                      style: AppText.mono(12)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 24, top: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        featuring.isEmpty
                            ? 'Not in any saved looks yet'
                            : 'In ${featuring.length} saved '
                                '${featuring.length == 1 ? 'look' : 'looks'}',
                        style: AppText.heading(15)),
                    const SizedBox(height: 10),
                    if (featuring.isNotEmpty)
                      SizedBox(
                        height: 132,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(right: 24),
                          itemCount: featuring.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (_, i) => SizedBox(
                            width: 96,
                            child: LookCard(
                                state: state,
                                look: featuring[i],
                                emphasized: i == 0,
                                compact: true),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 26),
              child: BigButton('Build a look around this', accent: true, onTap: () {
                state.buildAround(item);
                Navigator.of(context).pop();
                HomeShell.of(context)?.goToTab(1);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, AppState state, ClosetItem item) async {
    final controller = TextEditingController(text: item.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Rename', style: AppText.heading(17)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppText.body(15),
          onSubmitted: (v) => Navigator.of(context).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('cancel', style: AppText.body(14, color: AppColors.cocoaFaded(.6))),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text('save', style: AppText.body(14, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty) {
      item.name = name.trim();
      state.updateItem(item);
    }
  }

  void _showActions(BuildContext context, AppState state, ClosetItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BigButton('Rename', onTap: () {
                Navigator.of(sheetContext).pop();
                _rename(context, state, item);
              }),
              const SizedBox(height: 10),
              BigButton('Remove from closet', onTap: () {
                Navigator.of(sheetContext).pop();
                state.deleteItem(item);
                Navigator.of(context).pop();
                showToast(context, '${item.name} removed');
              }),
            ],
          ),
        ),
      ),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
