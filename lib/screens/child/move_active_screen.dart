import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_moves_catalog.dart';
import '../../providers/app_providers.dart';

class MoveActiveScreen extends ConsumerStatefulWidget {
  const MoveActiveScreen({super.key});

  @override
  ConsumerState<MoveActiveScreen> createState() => _MoveActiveScreenState();
}

class _MoveActiveScreenState extends ConsumerState<MoveActiveScreen> {
  int _selectedMoveIndex = 0;
  bool _isPlaying = true;
  bool _bounceStep = false;
  Timer? _animTimer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _animTimer = Timer.periodic(const Duration(milliseconds: 550), (_) {
      if (!mounted || !_isPlaying) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      setState(() => _bounceStep = !_bounceStep);
    });
  }

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }

  Future<void> _toggleMoveDone(int moveId) async {
    final now = DateTime.now();
    final child = ref.read(profileProvider).activeChild;
    final childId = child?.id ?? 1;
    final move = ChildMovesCatalog.moves[moveId];

    final added =
        await ref.read(childEducationProvider).toggleMoveDone(moveId, now);
    if (added) {
      await ref.read(trackerProvider).logChildHabit(
            childId: childId,
            title: 'Gerak Yuk: ${move.title}',
            category: 'Aktivitas Fisik',
            durationMinutes: 15,
            notes: 'Diselesaikan di mode Gerak Yuk!',
            date: now,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hebat! "${move.title}" tercatat (+10 XP) 🎉'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final edu = ref.watch(childEducationProvider);
    final tracker = ref.watch(trackerProvider);
    final childId = ref.watch(profileProvider).activeChild?.id ?? 1;
    final move = ChildMovesCatalog.moves[_selectedMoveIndex];
    final isDone = edu.completedMoveIds.contains(move.id);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(title: const Text('Gerak Yuk! 🤸')),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageGutter),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: ChildColors.paper,
                borderRadius: BorderRadius.circular(ChildSizes.cardRadius),
                border: Border.all(color: ChildColors.berryPurple, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          move.title,
                          style: ChildTypography.sectionTitle,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _isPlaying = !_isPlaying),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        icon: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                        label: Text(_isPlaying ? 'Jeda' : 'Putar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    height: 120,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ChildColors.berryBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: AnimatedSlide(
                      offset: (!disableAnimations && _isPlaying && _bounceStep)
                          ? const Offset(0, -0.08)
                          : Offset.zero,
                      duration: disableAnimations
                          ? Duration.zero
                          : const Duration(milliseconds: 300),
                      child: Text(
                        move.emoji,
                        style: const TextStyle(fontSize: 64),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(move.instruction, style: ChildTypography.body),
                  const SizedBox(height: AppSpacing.md),
                  Material(
                    color: isDone ? ChildColors.gardenBg : ChildColors.cream,
                    borderRadius: BorderRadius.circular(16),
                    child: CheckboxListTile(
                      value: isDone,
                      onChanged: (_) => _toggleMoveDone(move.id),
                      title: Text(
                        'Sudah kulakukan hari ini',
                        style: ChildTypography.cardTitle.copyWith(fontSize: 15),
                      ),
                      subtitle: const Text(
                        'Otomatis masuk catatan aktivitas untuk Orang Tua',
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      activeColor: ChildColors.gardenGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            final next = (_selectedMoveIndex +
                                    1 +
                                    _random.nextInt(
                                      ChildMovesCatalog.moves.length - 1,
                                    )) %
                                ChildMovesCatalog.moves.length;
                            setState(() => _selectedMoveIndex = next);
                          },
                          child: const Text('Pilih Acak'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => setState(() {
                            _selectedMoveIndex = (_selectedMoveIndex + 1) %
                                ChildMovesCatalog.moves.length;
                          }),
                          child: const Text('Kegiatan Lain'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: ChildColors.skyBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ChildColors.skyWater.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Text('💧', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sudah minum air putih?',
                          style: ChildTypography.cardTitle.copyWith(
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Hari ini: ${tracker.waterGlasses}/8 gelas',
                          style: ChildTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => tracker.incrementWater(childId),
                    style: FilledButton.styleFrom(
                      backgroundColor: ChildColors.skyWater,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('+1 Gelas'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Pilih Gerakan (${edu.completedMoveIds.length}/12 selesai hari ini)',
              style: ChildTypography.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ChildMovesCatalog.moves.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.0,
              ),
              itemBuilder: (_, i) {
                final item = ChildMovesCatalog.moves[i];
                final selected = i == _selectedMoveIndex;
                final done = edu.completedMoveIds.contains(item.id);
                return Material(
                  color: selected
                      ? ChildColors.berryPurple
                      : (done ? ChildColors.gardenBg : ChildColors.paper),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _selectedMoveIndex = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? ChildColors.berryPurple
                              : ChildColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(item.emoji, style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${done ? '✓ ' : ''}${item.title}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : ChildColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Pilih yang kamu suka. Ajak orang dewasa mendampingi dan istirahat saat tubuh terasa lelah.',
              style: ChildTypography.caption,
            ),
          ],
        ),
      ),
    );
  }
}
