import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/child_theme.dart';
import '../../providers/app_mode_provider.dart';
import '../../providers/app_providers.dart';
import '../shell/main_shell_screen.dart';
import 'child_activity_screen.dart';
import 'child_home_screen.dart';
import 'child_play_hub_screen.dart';
import 'child_rewards_screen.dart';
import 'widgets/parent_gate_sheet.dart';

class ChildShellScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const ChildShellScreen({super.key, this.initialIndex = 0});

  @override
  ConsumerState<ChildShellScreen> createState() => _ChildShellScreenState();
}

class _ChildShellScreenState extends ConsumerState<ChildShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChildData();
    });
  }

  void _loadChildData() {
    final child = ref.read(profileProvider).activeChild;
    final childId = child?.id?.toString() ?? '1';
    ref.read(childEducationProvider).loadForChild(childId);
    ref.read(trackerProvider).loadActivities(child?.id ?? 1);
  }

  Future<void> _switchToParentMode() async {
    final allowed = await ParentGateSheet.show(context);
    if (!allowed || !mounted) return;
    await ref.read(appModeProvider).setMode(AppMode.parent);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(profileProvider.select((p) => p.activeChild?.id), (prev, next) {
      if (next != null && next != prev) {
        _loadChildData();
      }
    });

    final pages = [
      ChildHomeScreen(
        onNavigateTab: (index) => setState(() => _currentIndex = index),
        onRequestParentMode: _switchToParentMode,
      ),
      const ChildPlayHubScreen(),
      const ChildActivityScreen(),
      const ChildRewardsScreen(),
    ];

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        body: IndexedStack(index: _currentIndex, children: pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: ChildColors.paper,
            border: Border(top: BorderSide(color: ChildColors.border, width: 1.5)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: ChildSizes.navHeight,
              child: Row(
                children: [
                  _ChildNavItem(
                    icon: Icons.home_rounded,
                    label: 'Beranda',
                    selected: _currentIndex == 0,
                    onTap: () => setState(() => _currentIndex = 0),
                  ),
                  _ChildNavItem(
                    icon: Icons.extension_rounded,
                    label: 'Belajar',
                    selected: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                  _ChildNavItem(
                    icon: Icons.star_rounded,
                    label: 'Kegiatanku',
                    selected: _currentIndex == 2,
                    onTap: () => setState(() => _currentIndex = 2),
                  ),
                  _ChildNavItem(
                    icon: Icons.emoji_events_rounded,
                    label: 'Bintangku',
                    selected: _currentIndex == 3,
                    onTap: () => setState(() => _currentIndex = 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChildNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChildNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: selected ? ChildColors.tangerine : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: selected ? ChildColors.ink : ChildColors.inkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? AppColors.primary : ChildColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
