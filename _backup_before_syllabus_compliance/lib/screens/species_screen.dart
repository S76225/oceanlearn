import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/content_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'species_detail_screen.dart';

/// Marine Species Explorer with GridView, search, category chips,
/// Malaysian biodiversity tags, and favourite heart button.
class SpeciesScreen extends StatefulWidget {
  final bool favouritesOnly;
  const SpeciesScreen({super.key, this.favouritesOnly = false});

  @override
  State<SpeciesScreen> createState() => _SpeciesScreenState();
}

class _SpeciesScreenState extends State<SpeciesScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  late bool _showFavOnly = widget.favouritesOnly;

  @override
  Widget build(BuildContext context) {
    final allSpecies = context.watch<ContentProvider>().species;
    final favIds = context.watch<ProgressProvider>().favouriteSpecies;

    final filtered =
        allSpecies.where((s) {
          final matchesCat =
              _selectedCategory == 'All' || s.category == _selectedCategory;
          final matchesFav = !_showFavOnly || favIds.contains(s.id);
          final matchesSearch =
              _searchQuery.isEmpty ||
              s.name.toLowerCase().contains(_searchQuery) ||
              s.scientificName.toLowerCase().contains(_searchQuery);
          return matchesCat && matchesFav && matchesSearch;
        }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Marine Species')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
                child: TextField(
                  onChanged:
                      (v) =>
                          setState(() => _searchQuery = v.trim().toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'Search species name...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    FilterChip(
                      label: const Text('Favourites'),
                      selected: _showFavOnly,
                      onSelected: (v) => setState(() => _showFavOnly = v),
                    ),
                    const SizedBox(width: 8),
                    for (final cat in AppConstants.speciesCategories) ...[
                      ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected:
                            (_) => setState(() => _selectedCategory = cat),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child:
                    filtered.isEmpty
                        ? const EmptyState(
                          icon: Icons.pets_rounded,
                          title: 'No species found',
                          subtitle:
                              'Try clearing filters or adding favourites.',
                        )
                        : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 230,
                                childAspectRatio: 0.78,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final sp = filtered[i];
                            final isFav = favIds.contains(sp.id);
                            return OceanCard(
                              padding: EdgeInsets.zero,
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              SpeciesDetailScreen(species: sp),
                                    ),
                                  ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        OceanImage(
                                          imageUrl: sp.imageUrl,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(24),
                                              ),
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap:
                                                () => context
                                                    .read<ProgressProvider>()
                                                    .toggleFavourite(sp.id),
                                            child: CircleAvatar(
                                              radius: 16,
                                              backgroundColor: Colors.black
                                                  .withValues(alpha: 0.35),
                                              child: Icon(
                                                isFav
                                                    ? Icons.favorite_rounded
                                                    : Icons
                                                        .favorite_border_rounded,
                                                size: 16,
                                                color:
                                                    isFav
                                                        ? AppColors.coralOrange
                                                        : Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (sp.foundInMalaysia)
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.deepOceanNavy
                                                    .withValues(alpha: 0.78),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: const Text(
                                                'MY',
                                                style: TextStyle(
                                                  color: AppColors.lightMint,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(11),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sp.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(fontSize: 14),
                                        ),
                                        Text(
                                          sp.scientificName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall?.copyWith(
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        ConservationBadge(
                                          status: sp.status,
                                          compact: true,
                                        ),
                                      ],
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
