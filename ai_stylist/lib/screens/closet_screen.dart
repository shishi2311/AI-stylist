import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'add_item_screen.dart';
import 'item_detail_screen.dart';

/// 2c — Closet: one horizontal shelf per category, + opens the camera.
class ClosetScreen extends StatelessWidget {
  const ClosetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Closet', style: AppText.heading(26)),
                    const SizedBox(height: 3),
                    Text('${state.items.length} items · ${state.looks.length} saved looks',
                        style: AppText.mono(12)),
                  ],
                ),
                Material(
                  color: AppColors.rose,
                  shape: const CircleBorder(side: BorderSide(color: AppColors.cocoa, width: 2)),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddItemScreen()),
                    ),
                    child: const SizedBox(
                        width: 52, height: 52, child: Icon(Icons.add, color: AppColors.cocoa)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: state.items.isEmpty
                ? _EmptyCloset(onAdd: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddItemScreen()),
                    ))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 0, 12),
                    children: [
                      for (final category in ItemCategory.values) ...[
                        _Shelf(state: state, category: category),
                        const SizedBox(height: 20),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCloset extends StatelessWidget {
  const _EmptyCloset({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Your closet is empty', textAlign: TextAlign.center, style: AppText.heading(18)),
          const SizedBox(height: 10),
          Text('Snap your tops, bottoms and shoes —\nthe stylist does the rest.',
              textAlign: TextAlign.center,
              style: AppText.body(14, color: AppColors.cocoaFaded(.55))),
          const SizedBox(height: 22),
          BigButton('Scan your first item', primary: true, onTap: onAdd),
        ],
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({required this.state, required this.category});

  final AppState state;
  final ItemCategory category;

  @override
  Widget build(BuildContext context) {
    final items = state.byCategory(category);
    final tileHeight = category == ItemCategory.shoes ? 104.0 : 120.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: category.plural, style: AppText.heading(15)),
            TextSpan(
                text: '  ${items.length}',
                style: AppText.mono(12, color: AppColors.cocoaFaded(.45))),
          ])),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: tileHeight,
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AddItemScreen())),
                    child: SizedBox(
                      width: 160,
                      child: Skeleton(
                          label: '+ add ${category == ItemCategory.shoes ? 'shoes' : 'a ${category.label}'}', dashed: true, fontSize: 12),
                    ),
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(right: 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: items[i].id)),
                    ),
                    child: ItemThumb(items[i], width: 108, height: tileHeight),
                  ),
                ),
        ),
      ],
    );
  }
}
