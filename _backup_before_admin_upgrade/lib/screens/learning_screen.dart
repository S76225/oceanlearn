import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'lesson_detail_screen.dart';

/// Learning Categories Screen with search, category filter chips,
/// completion checkmarks, and a clean progress banner.
class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final lessons = context.watch<ContentProvider>().lessons;
    final completed = context.watch<ProgressProvider>().completedLessons;

    final filtered =
        lessons.where((lesson) {
          final matchesCat =
              _selectedCategory == 'All' ||
              lesson.category == _selectedCategory;
          final matchesSearch =
              _searchQuery.isEmpty ||
              lesson.title.toLowerCase().contains(_searchQuery) ||
              lesson.category.toLowerCase().contains(_searchQuery);
          return matchesCat && matchesSearch;
        }).toList();

    final pct = lessons.isEmpty ? 0.0 : completed.length / lessons.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                child: Column(
                  children: [
                    OceanCard(
                      color: AppColors.deepOceanNavy,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircularProgressIndicator(
                            value: pct,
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
                                  '${completed.length} of ${lessons.length} lessons completed',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const Text(
                                  'Complete each lesson once to earn +10 points.',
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
                      onChanged:
                          (v) => setState(
                            () => _searchQuery = v.trim().toLowerCase(),
                          ),
                      decoration: const InputDecoration(
                        hintText: 'Search lessons...',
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
                      selected: _selectedCategory == cat,
                      onSelected:
                          (_) => setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child:
                    filtered.isEmpty
                        ? const EmptyState(
                          icon: Icons.menu_book_rounded,
                          title: 'No lessons found',
                          subtitle: 'Try another search word or category.',
                        )
                        : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                          itemCount: filtered.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final lesson = filtered[i];
                            final isDone = completed.contains(lesson.id);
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
                                    width: 84,
                                    height: 84,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lesson.category,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.oceanBlue,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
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
                                        Text(
                                          '${lesson.duration} • +${lesson.points} pts',
                                          style: const TextStyle(
                                            color: AppColors.turquoise,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : Icons.chevron_right_rounded,
                                    color:
                                        isDone
                                            ? AppColors.successGreen
                                            : AppColors.mutedText,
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
