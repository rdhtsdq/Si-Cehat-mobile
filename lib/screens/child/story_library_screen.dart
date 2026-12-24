import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/child_theme.dart';
import '../../data/child_stories_catalog.dart';
import '../../providers/app_providers.dart';
import 'story_reader_screen.dart';

class StoryLibraryScreen extends ConsumerStatefulWidget {
  const StoryLibraryScreen({super.key});

  @override
  ConsumerState<StoryLibraryScreen> createState() => _StoryLibraryScreenState();
}

class _StoryLibraryScreenState extends ConsumerState<StoryLibraryScreen> {
  int _selectedTopic = -1; // -1: Semua
  String _query = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edu = ref.watch(childEducationProvider);
    final completed = edu.completedStoryIds;

    final filtered = ChildStoriesCatalog.stories.where((s) {
      final matchesTopic = _selectedTopic == -1 || s.topicIndex == _selectedTopic;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty || s.title.toLowerCase().contains(q);
      return matchesTopic && matchesQuery;
    }).toList();

    return Theme(
      data: ChildTheme.themeData,
      child: Scaffold(
        backgroundColor: ChildColors.cream,
        appBar: AppBar(title: const Text('Rak Buku Si Cehat 📖')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageGutter,
                AppSpacing.md,
                AppSpacing.pageGutter,
                AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pilih buku ceritamu',
                          style: ChildTypography.sectionTitle,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: ChildColors.storyBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '★ ${completed.length} / 50 selesai',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: ChildColors.storyTeal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: completed.length / 50.0,
                      minHeight: 8,
                      backgroundColor: ChildColors.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        ChildColors.storyTeal,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Cari judul cerita…',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: const Text('Semua'),
                            selected: _selectedTopic == -1,
                            onSelected: (_) =>
                                setState(() => _selectedTopic = -1),
                          ),
                        ),
                        for (var i = 0;
                            i < ChildStoriesCatalog.topics.length;
                            i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(ChildStoriesCatalog.topics[i]),
                              selected: _selectedTopic == i,
                              onSelected: (_) =>
                                  setState(() => _selectedTopic = i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'Belum ada cerita yang cocok. Coba judul lain ya!',
                          textAlign: TextAlign.center,
                          style: ChildTypography.body,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageGutter,
                        AppSpacing.xs,
                        AppSpacing.pageGutter,
                        AppSpacing.xl,
                      ),
                      itemCount: filtered.length + 1,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, index) {
                        if (index == filtered.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.md),
                            child: Text(
                              'Catatan untuk orang tua: cerita ini berfokus pada edukasi umum kebiasaan sehat untuk membantu menurunkan risiko diabetes tipe 2 (referensi CDC & WHO), bukan diagnosis medis.',
                              style: ChildTypography.caption,
                            ),
                          );
                        }
                        final story = filtered[index];
                        final isDone = completed.contains(story.id);
                        return Material(
                          color: ChildColors.paper,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StoryReaderScreen(story: story),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isDone
                                      ? ChildColors.storyTeal
                                      : ChildColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? ChildColors.storyBg
                                          : AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      isDone ? '✓' : '📘',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ChildStoriesCatalog
                                              .topics[story.topicIndex],
                                          style: ChildTypography.caption.copyWith(
                                            fontSize: 11,
                                            color: ChildColors.storyTeal,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          story.title,
                                          style: ChildTypography.cardTitle.copyWith(
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isDone
                                              ? 'Sudah dibaca · Baca lagi'
                                              : 'Baca cerita',
                                          style: ChildTypography.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
