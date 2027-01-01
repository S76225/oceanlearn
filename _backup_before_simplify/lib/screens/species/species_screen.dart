import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/progress_provider.dart';
import '../../providers/species_provider.dart';
import '../../widgets/ocean_widgets.dart';
import 'species_detail_screen.dart';

/// Marine Species Explorer with GridView / ListView toggle, IUCN status filters,
/// Malaysian biodiversity highlight, search, and favourites collection.
class SpeciesScreen extends StatelessWidget {
  const SpeciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final speciesProv = context.watch<SpeciesProvider>();
    final favIds = context.watch<ProgressProvider>().progress.favouriteSpecies;
    final items = speciesProv.filteredSpecies(favouriteIds: favIds);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marine Species'),
        actions: [
          IconButton(
            tooltip: speciesProv.isGridView ? 'List view' : 'Grid view',
            onPressed: speciesProv.toggleViewMode,
            icon: Icon(
              speciesProv.isGridView
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
                child: TextField(
                  onChanged: speciesProv.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'Search common or scientific name...',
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
                      label: const Text('Malaysia'),
                      selected: speciesProv.malaysiaOnly,
                      onSelected: speciesProv.setMalaysiaOnly,
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Favourites'),
                      avatar: Icon(
                        speciesProv.favouritesOnly
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 16,
                      ),
                      selected: speciesProv.favouritesOnly,
                      onSelected: speciesProv.setFavouritesOnly,
                    ),
                    const SizedBox(width: 8),
                    for (final cat in AppConstants.speciesCategories) ...[
                      ChoiceChip(
                        label: Text(cat),
                        selected: speciesProv.selectedCategory == cat,
                        onSelected: (_) => speciesProv.setCategory(cat),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: AppConstants.conservationStatuses.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final st = AppConstants.conservationStatuses[i];
                    return ChoiceChip(
                      label: Text(st == 'All' ? 'Any Status' : st),
                      selected: speciesProv.selectedStatus == st,
                      onSelected: (_) => speciesProv.setStatus(st),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child:
                    items.isEmpty
                        ? EmptyStateWidget(
                          icon: Icons.pets_rounded,
                          title: 'No species match',
                          subtitle:
                              'Try resetting your filters or search query.',
                          buttonLabel: 'Reset Filters',
                          onButtonPressed: () {
                            speciesProv.setCategory('All');
                            speciesProv.setStatus('All');
                            speciesProv.setMalaysiaOnly(false);
                            speciesProv.setFavouritesOnly(false);
                            speciesProv.setSearchQuery('');
                          },
                        )
                        : speciesProv.isGridView
                        ? GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 240,
                                childAspectRatio: 0.78,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: items.length,
                          itemBuilder: (_, i) {
                            final sp = items[i];
                            final fav = favIds.contains(sp.id);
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
                                        Hero(
                                          tag: 'species_${sp.id}',
                                          child: OceanImage(
                                            imageUrl: sp.imageUrl,
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                  top: Radius.circular(24),
                                                ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap:
                                                () => context
                                                    .read<ProgressProvider>()
                                                    .toggleFavouriteSpecies(
                                                      sp.id,
                                                    ),
                                            child: CircleAvatar(
                                              radius: 16,
                                              backgroundColor: Colors.black
                                                  .withValues(alpha: 0.35),
                                              child: Icon(
                                                fav
                                                    ? Icons.favorite_rounded
                                                    : Icons
                                                        .favorite_border_rounded,
                                                size: 16,
                                                color:
                                                    fav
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
                                                    BorderRadius.circular(14),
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
                                        ConservationStatusBadge(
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
                        )
                        : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                          itemCount: items.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final sp = items[i];
                            final fav = favIds.contains(sp.id);
                            return OceanCard(
                              padding: const EdgeInsets.all(12),
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              SpeciesDetailScreen(species: sp),
                                    ),
                                  ),
                              child: Row(
                                children: [
                                  Hero(
                                    tag: 'species_${sp.id}',
                                    child: OceanImage(
                                      imageUrl: sp.imageUrl,
                                      width: 78,
                                      height: 78,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sp.name,
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                        ),
                                        Text(
                                          sp.scientificName,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall?.copyWith(
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        ConservationStatusBadge(
                                          status: sp.status,
                                          compact: true,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed:
                                        () => context
                                            .read<ProgressProvider>()
                                            .toggleFavouriteSpecies(sp.id),
                                    icon: Icon(
                                      fav
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color:
                                          fav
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
