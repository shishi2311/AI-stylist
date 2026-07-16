import 'package:flutter/material.dart';

import '../theme.dart';
import 'closet_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';
import 'style_me_screen.dart';

/// Bottom-nav shell: Closet · Style me · Feed · Me.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();

  static HomeShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<HomeShellState>();
}

class HomeShellState extends State<HomeShell> {
  int _tab = 0;

  void goToTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    const screens = [ClosetScreen(), StyleMeScreen(), FeedScreen(), ProfileScreen()];
    return Scaffold(
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.cocoaFaded(.1))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
            child: Row(
              children: [
                for (final (i, label) in ['Closet', 'Style me', 'Feed', 'Me'].indexed)
                  _NavItem(label: label, active: _tab == i, onTap: () => goToTab(i)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.cocoa : AppColors.cocoaFaded(.42);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: active ? AppColors.rose : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color, width: 2),
                ),
              ),
              const SizedBox(height: 5),
              Text(label, style: AppText.body(12, color: color, weight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
