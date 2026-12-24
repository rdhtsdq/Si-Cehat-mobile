import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_stories_catalog.dart';
import '../../data/models/child_education_models.dart';
import '../../providers/app_providers.dart';

class StoryReaderScreen extends ConsumerStatefulWidget {
  final ChildStory story;

  const StoryReaderScreen({super.key, required this.story});

  @override
  ConsumerState<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends ConsumerState<StoryReaderScreen> {
  int _step = 0; // 0: Petunjuk, 1: Keputusan, 2: Akhir
  final List<int> _openedHints = [];
  int? _pickedAnswer;

  @override
  Widget build(BuildContext context) {
    final s = widget.story;
    final topic = ChildStoriesCatalog.topics[s.topicIndex];
    final isCorrect = _pickedAnswer == s.goodIndex;

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(title: Text(s.title)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    topic,
                    style: ChildTypography.caption.copyWith(
                      color: ChildColors.storyTeal,
                    ),
                  ),
                  Text(
                    'Langkah ${_step + 1} / 3',
                    style: ChildTypography.caption,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (_step + 1) / 3.0,
                  minHeight: 8,
                  backgroundColor: ChildColors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    ChildColors.storyTeal,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_step == 0) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: ChildColors.paper,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ChildColors.border),
                  ),
                  child: Text(s.intro, style: ChildTypography.body.copyWith(fontSize: 16)),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Buka dua petunjuk cerita:', style: ChildTypography.cardTitle),
                const SizedBox(height: AppSpacing.xs),
                for (var i = 0; i < s.hints.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _openedHints.remove(i);
                          _openedHints.add(i);
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        backgroundColor: _openedHints.contains(i)
                            ? ChildColors.storyBg
                            : ChildColors.paper,
                      ),
                      child: Text(
                        '${_openedHints.contains(i) ? '✓ ' : ''}${s.hints[i][0]}',
                      ),
                    ),
                  ),
                ],
                if (_openedHints.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: ChildColors.honey.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      s.hints[_openedHints.last][1],
                      style: ChildTypography.body,
                    ),
                  ),
                ],
                if (_openedHints.length >= 2) ...[
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => setState(() => _step = 1),
                    child: const Text('Ambil Keputusan'),
                  ),
                ],
              ] else if (_step == 1) ...[
                Text(s.question, style: ChildTypography.sectionTitle),
                const SizedBox(height: AppSpacing.md),
                for (var i = 0; i < s.answers.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _pickedAnswer = i;
                          _step = 2;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.all(16),
                      ),
                      child: Text(s.answers[i]),
                    ),
                  ),
                ],
                TextButton(
                  onPressed: () => setState(() => _step = 0),
                  child: const Text('Lihat Petunjuk Lagi'),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: isCorrect ? ChildColors.gardenBg : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isCorrect
                          ? ChildColors.gardenGreen
                          : ChildColors.tangerine,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect
                            ? 'Misteri Terpecahkan! 🎉'
                            : 'Yuk, Periksa Lagi 🔍',
                        style: ChildTypography.sectionTitle,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        isCorrect
                            ? s.ending
                            : '${s.hints[0][1]} ${s.hints[1][1]}',
                        style: ChildTypography.body.copyWith(fontSize: 15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (isCorrect)
                  FilledButton(
                    onPressed: () async {
                      await ref
                          .read(childEducationProvider)
                          .completeStory(s.id);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: const Text('Selesai Membaca (+15 XP)'),
                  )
                else
                  FilledButton(
                    onPressed: () => setState(() => _step = 1),
                    child: const Text('Pilih Jawaban Lagi'),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
