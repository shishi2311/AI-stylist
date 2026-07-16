import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_shell.dart';

/// 2a — taste-swipe onboarding. ♥ votes become the taste profile the
/// stylist engine scores outfits against.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _cards = [
    ('street-style look\ncandid, full outfit', 'streetwear'),
    ('minimal look\nclean lines, neutrals', 'minimal'),
    ('y2k look\nlow rise, baby tee', 'y2k'),
    ('sporty look\ntrack jacket, sneakers', 'sporty'),
    ('boho look\nlayers, prints', 'boho'),
    ('office look\ntailored, tonal', 'office'),
    ('grunge look\nflannel, boots', 'grunge'),
    ('clean-girl look\nslick bun, gold hoops', 'clean girl'),
  ];

  int _index = 0;
  final _liked = <String>{};

  void _vote(bool liked) {
    if (liked) _liked.add(_cards[_index].$2);
    if (_index >= _cards.length - 1) {
      _finish();
    } else {
      setState(() => _index++);
    }
  }

  void _finish() {
    context.read<AppState>().completeOnboarding(_liked);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (photoLabel, vibe) = _cards[_index];
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 10, 28, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      '${(_index + 1).toString().padLeft(2, '0')} / '
                      '${_cards.length.toString().padLeft(2, '0')}',
                      style: AppText.mono(13)),
                  GestureDetector(
                    onTap: _finish,
                    child: Text('skip',
                        style: AppText.body(14,
                            weight: FontWeight.w600, decoration: TextDecoration.underline)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 14, 28, 0),
              child: Text('Do you vibe\nwith this?', style: AppText.heading(26)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
                child: Stack(
                  children: [
                    Positioned(
                      left: 14, right: -6, top: 10, bottom: -4,
                      child: Transform.rotate(
                        angle: 2.5 * 3.1416 / 180,
                        child: const Opacity(opacity: .5, child: Skeleton(radius: 14)),
                      ),
                    ),
                    Positioned(
                      left: 0, right: 8, top: 0, bottom: 6,
                      child: Transform.rotate(
                        angle: -1.5 * 3.1416 / 180,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Skeleton(label: photoLabel, emphasized: true, fontSize: 12),
                            ),
                            Positioned(
                              left: 14, bottom: 22,
                              child: StyleChip(vibe, style: ChipStyle.accent),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _VoteButton(
                      icon: Icons.close,
                      background: AppColors.surface,
                      onTap: () => _vote(false)),
                  const SizedBox(width: 14),
                  _VoteButton(
                      icon: Icons.favorite,
                      background: AppColors.rose,
                      onTap: () => _vote(true)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 26),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                    _liked.isEmpty
                        ? 'your taste profile builds as you swipe'
                        : 'so far: ${_liked.join(' · ')}',
                    textAlign: TextAlign.center,
                    style: AppText.body(13, color: AppColors.cocoaFaded(.5))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({required this.icon, required this.background, required this.onTap});

  final IconData icon;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(side: BorderSide(color: AppColors.cocoa, width: 2)),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(width: 72, height: 72, child: Icon(icon, size: 28, color: AppColors.cocoa)),
      ),
    );
  }
}
