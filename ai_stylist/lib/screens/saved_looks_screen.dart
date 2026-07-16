import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

/// 3c — Saved looks: the ♥ library with All / Worn / Never worn filters.
/// Tapping a look offers wear-today / try-on / delete.
class SavedLooksScreen extends StatefulWidget {
  const SavedLooksScreen({super.key});

  @override
  State<SavedLooksScreen> createState() => _SavedLooksScreenState();
}

class _SavedLooksScreenState extends State<SavedLooksScreen> {
  int _filter = 0; // 0 all · 1 worn · 2 never worn

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final looks = switch (_filter) {
      1 => state.looks.where((l) => l.worn).toList(),
      2 => state.looks.where((l) => !l.worn).toList(),
      _ => state.looks,
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        leading: const BackButton(color: AppColors.cocoa),
        toolbarHeight: 44,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saved looks', style: AppText.heading(26)),
                  const SizedBox(height: 3),
                  Text('${state.looks.length} ${state.looks.length == 1 ? 'look' : 'looks'}',
                      style: AppText.mono(12)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (i, label) in ['All', 'Worn', 'Never worn'].indexed)
                    StyleChip(label,
                        style: _filter == i ? ChipStyle.filled : ChipStyle.outline,
                        onTap: () => setState(() => _filter = i)),
                ],
              ),
            ),
            Expanded(
              child: looks.isEmpty && state.looks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                            'No saved looks yet.\nSave one from Style me or the feed ♥',
                            textAlign: TextAlign.center,
                            style: AppText.body(14, color: AppColors.cocoaFaded(.55))),
                      ),
                    )
                  : GridView.count(
                      crossAxisCount: 2,
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: .92,
                      children: [
                        for (final (i, look) in looks.indexed)
                          LookCard(
                            state: state,
                            look: look,
                            emphasized: i == 0,
                            onTap: () => _showLookActions(context, state, look),
                            footer: Padding(
                              padding: const EdgeInsets.fromLTRB(2, 2, 2, 0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(look.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.mono(11)),
                                  ),
                                  Text(look.worn ? '${look.wornCount}× ♥' : '♥',
                                      style: AppText.mono(11)),
                                ],
                              ),
                            ),
                          ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            HomeShell.of(context)?.goToTab(1);
                          },
                          child: const Skeleton(label: '+ new look', dashed: true, fontSize: 13),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLookActions(BuildContext context, AppState state, SavedLook look) {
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
              Text(look.name, textAlign: TextAlign.center, style: AppText.heading(17)),
              const SizedBox(height: 16),
              BigButton('Wearing it today', primary: true, onTap: () {
                state.wearLook(look);
                Navigator.of(sheetContext).pop();
                showToast(context, 'Logged — enjoy the fit ♥');
              }),
              const SizedBox(height: 10),
              BigButton('Load into Style me', accent: true, onTap: () {
                final top = state.itemById(look.topId);
                final bottom = state.itemById(look.bottomId);
                final shoes = state.itemById(look.shoesId);
                Navigator.of(sheetContext).pop();
                if (top == null || bottom == null || shoes == null) {
                  showToast(context, 'Some pieces of this look were removed');
                  return;
                }
                state.tryOn(top, bottom, shoes);
                Navigator.of(context).pop();
                HomeShell.of(context)?.goToTab(1);
              }),
              const SizedBox(height: 10),
              BigButton('Delete look', onTap: () {
                state.deleteLook(look);
                Navigator.of(sheetContext).pop();
              }),
            ],
          ),
        ),
      ),
    );
  }
}
