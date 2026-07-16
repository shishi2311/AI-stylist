import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'onboarding_screen.dart';
import 'saved_looks_screen.dart';

/// 2f — Me: style profile (real taste vibes), closet stats, settings rows.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final vibes = state.vibes.toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Me', style: AppText.heading(24)),
                const Icon(Icons.settings_outlined, color: AppColors.cocoa),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
              children: [
                Row(
                  children: [
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.cocoa, width: 2),
                      ),
                      child: const ClipOval(child: Skeleton(label: 'you', radius: 99)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(state.userName, style: AppText.heading(18)),
                          const SizedBox(height: 7),
                          if (vibes.isEmpty)
                            Text('no taste profile yet — take the quiz',
                                style: AppText.body(12, color: AppColors.cocoaFaded(.5)))
                          else
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final (i, v) in vibes.take(4).indexed)
                                  StyleChip(v,
                                      style: i == vibes.length - 1
                                          ? ChipStyle.accent
                                          : ChipStyle.outline,
                                      dense: true, fontSize: 11),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                        child: _StatCard(value: '${state.items.length}', label: 'items')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _StatCard(value: '${state.looks.length}', label: 'looks ♥')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _StatCard(
                            value: '${state.neverWornCount}',
                            label: 'never worn', accent: true)),
                  ],
                ),
                const SizedBox(height: 14),
                if (state.neverWornCount > 0)
                  Text(
                      '${state.neverWornCount} '
                      '${state.neverWornCount == 1 ? 'piece is' : 'pieces are'} '
                      'waiting for a first outing — shuffle Style me to work them in',
                      style: AppText.body(13, color: AppColors.cocoaFaded(.5))),
                const SizedBox(height: 18),
                Container(height: 1.5, color: AppColors.cocoaFaded(.12)),
                _SettingsRow('Saved outfits', onTap: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SavedLooksScreen()));
                }),
                _SettingsRow('Retake style quiz', onTap: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const OnboardingScreen()));
                }),
                _SettingsRow('Notifications', onTap: () {
                  showToast(context, 'Notifications are on — daily looks at 8:00');
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, this.accent = false});

  final String value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: accent ? AppColors.rose : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cocoa, width: 2),
      ),
      child: Column(
        children: [
          Text(value, style: AppText.heading(20)),
          const SizedBox(height: 2),
          Text(label, style: AppText.mono(11, color: AppColors.cocoaFaded(accent ? .6 : .5))),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(this.label, {this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.cocoaFaded(.12), width: 1.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppText.body(15, weight: FontWeight.w500)),
            const Icon(Icons.arrow_forward, size: 16, color: AppColors.cocoa),
          ],
        ),
      ),
    );
  }
}
