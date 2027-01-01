import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/species_model.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// Detailed species encyclopedia screen with IUCN status badge, taxonomy,
/// habitat, diet, lifespan, distribution, threats, conservation, and source reference.
class SpeciesDetailScreen extends StatelessWidget {
  final SpeciesModel species;
  const SpeciesDetailScreen({super.key, required this.species});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final fav = progress.progress.favouriteSpecies.contains(species.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.deepOceanNavy,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: fav ? 'Remove favourite' : 'Add to favourites',
                onPressed: () => progress.toggleFavouriteSpecies(species.id),
                icon: Icon(
                  fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: fav ? AppColors.coralOrange : Colors.white,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'species_${species.id}',
                    child: OceanImage(imageUrl: species.imageUrl),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x55032B43),
                          Colors.transparent,
                          Color(0xBB032B43),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ConservationStatusBadge(status: species.status),
                          if (species.foundInMalaysia)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.oceanBlue.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Found in Malaysia',
                                style: TextStyle(
                                  color: AppColors.oceanBlue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        species.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        species.scientificName,
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        species.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 18),
                      _InfoSection(
                        icon: Icons.public_rounded,
                        title: 'Habitat',
                        body: species.habitat,
                      ),
                      _InfoSection(
                        icon: Icons.restaurant_rounded,
                        title: 'Diet',
                        body: species.diet,
                      ),
                      _InfoSection(
                        icon: Icons.hourglass_bottom_rounded,
                        title: 'Estimated Lifespan',
                        body: species.lifespan,
                      ),
                      _InfoSection(
                        icon: Icons.map_rounded,
                        title: 'Geographic Distribution',
                        body: species.distribution,
                      ),
                      _InfoSection(
                        icon: Icons.auto_awesome_rounded,
                        title: 'Interesting Fact',
                        body: species.fact,
                        highlight: AppColors.lightMint.withValues(alpha: 0.35),
                      ),
                      _InfoSection(
                        icon: Icons.warning_amber_rounded,
                        title: 'Environmental Threats',
                        body: species.threats,
                      ),
                      _InfoSection(
                        icon: Icons.shield_rounded,
                        title: 'Conservation Methods',
                        body: species.conservationMethods,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Scientific Reference: ${species.sourceReference}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color? highlight;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.body,
    this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OceanCard(
        color: highlight,
        padding: const EdgeInsets.all(15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.oceanBlue, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.oceanBlue,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
