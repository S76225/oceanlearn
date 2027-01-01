import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';

/// Shows full details of one marine species and lets the user toggle Favourite.
class SpeciesDetailScreen extends StatelessWidget {
  final Species species;
  const SpeciesDetailScreen({super.key, required this.species});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final isFav = progress.favouriteSpecies.contains(species.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(species.category),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove favourite' : 'Add to favourites',
            onPressed: () => progress.toggleFavourite(species.id),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.coralOrange : null,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              OceanImage(
                imageUrl: species.imageUrl,
                height: 240,
                width: double.infinity,
                borderRadius: BorderRadius.circular(24),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ConservationBadge(status: species.status),
                  if (species.foundInMalaysia)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.oceanBlue.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Found in Malaysia',
                        style: TextStyle(
                          color: AppColors.oceanBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                species.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              _DetailBox('HABITAT', species.habitat, Icons.public_rounded),
              _DetailBox('DIET', species.diet, Icons.restaurant_rounded),
              _DetailBox(
                'INTERESTING FACT',
                species.fact,
                Icons.auto_awesome_rounded,
                bg: AppColors.lightMint.withValues(alpha: 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? bg;

  const _DetailBox(this.label, this.value, this.icon, {this.bg});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OceanCard(
        color: bg,
        padding: const EdgeInsets.all(14),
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
                    label,
                    style: const TextStyle(
                      color: AppColors.oceanBlue,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(value, style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
