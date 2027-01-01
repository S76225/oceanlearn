import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/learning_provider.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';
import 'lesson_detail_screen.dart';

/// Interactive Learning Module with 8 categories, search, bookmarks, and progress.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningProvider>();
    final progress = context.watch<ProgressProvider>().progress;
    final lessons = learning.filteredLessons(
      bookmarkedIds: progress.bookmarkedLessons,
    );
    final total = learning.allLessons.length;
    final doneCount = progress.completedLessons.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learn'),
        actions: [
          FilterChip(
            label: const Text('Saved'),
            avatar: Icon(
              learning.showSavedOnly
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              size: 16,
            ),
            selected: learning.showSavedOnly,
            onSelected: (v) => learning.setShowSavedOnly(v),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
                child: Column(
                  children: [
                    // Progress header
                    OceanCard(
                      padding: const EdgeInsets.all(14),
                      color: AppColors.deepOceanNavy,
                      child: Row(
                        children: [
                          CircularProgressIndicator(
                            value: total == 0 ? 0 : doneCount / total,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.2,
                            ),
                            color: AppColors.turquoise,
                            strokeWidth: 5,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$doneCount of $total lessons completed',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Complete each lesson once to earn +10 pts.',
                                  style: TextStyle(
                                    color: AppColors.lightMint,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: learning.setSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'Search marine lessons...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: AppConstants.learningCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = AppConstants.learningCategories[i];
                    return ChoiceChip(
                      label: Text(cat),
                      selected: learning.selectedCategory == cat,
                      onSelected: (_) => learning.setCategory(cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child:
                    learning.isLoading
                        ? ListView.separated(
                          padding: const EdgeInsets.all(18),
                          itemCount: 4,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder:
                              (_, __) => const SkeletonCard(height: 112),
                        )
                        : lessons.isEmpty
                        ? EmptyStateWidget(
                          icon: Icons.menu_book_rounded,
                          title: 'No matching lessons',
                          subtitle:
                              'Try clearing your search or switching category filters.',
                          buttonLabel: 'Reset Filters',
                          onButtonPressed: () {
                            learning.setCategory('All');
                            learning.setShowSavedOnly(false);
                            learning.setSearchQuery('');
                          },
                        )
                        : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                          itemCount: lessons.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final lesson = lessons[i];
                            final completed = progress.completedLessons
                                .contains(lesson.id);
                            final bookmarked = progress.bookmarkedLessons
                                .contains(lesson.id);
                            return OceanCard(
                              padding: const EdgeInsets.all(12),
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => LessonDetailScreen(
                                            lesson: lesson,
                                          ),
                                    ),
                                  ),
                              child: Row(
                                children: [
                                  OceanImage(
                                    imageUrl: lesson.imageUrl,
                                    width: 88,
                                    height: 88,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                lesson.category,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: AppColors.oceanBlue,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            if (completed)
                                              const Icon(
                                                Icons.check_circle_rounded,
                                                color: AppColors.successGreen,
                                                size: 18,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          lesson.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 8,
                                          children: [
                                            Text(
                                              lesson.duration,
                                              style:
                                                  Theme.of(
                                                    context,
                                                  ).textTheme.bodySmall,
                                            ),
                                            Text(
                                              '• ${lesson.difficulty}',
                                              style:
                                                  Theme.of(
                                                    context,
                                                  ).textTheme.bodySmall,
                                            ),
                                            Text(
                                              '• +${lesson.points} pts',
                                              style: const TextStyle(
                                                color: AppColors.turquoise,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip:
                                        bookmarked
                                            ? 'Remove bookmark'
                                            : 'Save lesson',
                                    onPressed:
                                        () => context
                                            .read<ProgressProvider>()
                                            .toggleBookmark(lesson.id),
                                    icon: Icon(
                                      bookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      color:
                                          bookmarked
                                              ? AppColors.coralOrange
                                              : AppColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
