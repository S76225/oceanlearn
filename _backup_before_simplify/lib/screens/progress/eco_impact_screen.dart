import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/ocean_utils.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// Tracks real user-recorded eco-impact activities and clearly distinguishes
/// self-reported entries from verified approved challenges.
class EcoImpactScreen extends StatelessWidget {
  const EcoImpactScreen({super.key});

  static const _types = [
    (
      'bottles_avoided',
      'Plastic Bottles Avoided',
      'bottles',
      Icons.local_drink_outlined,
    ),
    (
      'reusable_bags',
      'Reusable Bags Used',
      'bags',
      Icons.shopping_bag_outlined,
    ),
    (
      'beach_cleanup',
      'Beach Cleanups Completed',
      'cleanups',
      Icons.beach_access_outlined,
    ),
    ('waste_kg', 'Waste Collected', 'kg', Icons.delete_sweep_outlined),
    (
      'water_saving',
      'Water-Saving Actions',
      'actions',
      Icons.water_drop_outlined,
    ),
  ];

  void _openLogDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final qtyCtrl = TextEditingController(text: '1');
    final noteCtrl = TextEditingController();
    String selectedType = _types.first.$1;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder:
          (ctx) => StatefulBuilder(
            builder: (ctx, setModalState) {
              final meta = _types.firstWhere((t) => t.$1 == selectedType);
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Log Eco Activity',
                        style: Theme.of(ctx).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Entries logged here are marked as self-reported.',
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Activity Type',
                        ),
                        items: [
                          for (final t in _types)
                            DropdownMenuItem(value: t.$1, child: Text(t.$2)),
                        ],
                        onChanged: (v) {
                          if (v != null) setModalState(() => selectedType = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: OceanValidators.positiveNumber,
                        decoration: InputDecoration(
                          labelText: 'Measured Quantity (${meta.$3})',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: noteCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Optional Note',
                          hintText: 'e.g., Campus refill station',
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final qty = double.parse(qtyCtrl.text.trim());
                          final ok = await context
                              .read<ProgressProvider>()
                              .logEcoImpact(
                                type: selectedType,
                                quantity: qty,
                                unit: meta.$3,
                                note: noteCtrl.text,
                              );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          showOceanSnackBar(
                            context,
                            ok
                                ? 'Eco activity logged!'
                                : 'Unable to save activity.',
                            isError: !ok,
                          );
                        },
                        child: const Text('Save Activity'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final items = progress.ecoImpacts;
    final totals = <String, double>{};
    for (final e in items) {
      totals[e.type] = (totals[e.type] ?? 0) + e.quantity;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Eco Impact Tracker')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openLogDialog(context),
        backgroundColor: AppColors.coralOrange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Action'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 88),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REAL MEASURED IMPACT',
                      style: TextStyle(
                        color: AppColors.turquoise,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${progress.progress.completedActivities.length} verified conservation challenges completed',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Self-reported activities are tracked separately below without fabricated CO₂ estimates.',
                      style: TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  for (final t in _types.take(4))
                    OceanCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(t.$4, color: AppColors.turquoise, size: 22),
                          const SizedBox(height: 8),
                          Text(
                            '${(totals[t.$1] ?? 0).toStringAsFixed(t.$1 == 'waste_kg' ? 1 : 0)} ${t.$3}',
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(fontSize: 18),
                          ),
                          Text(
                            t.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),

              const SectionHeader(title: 'Impact Breakdown'),
              const SizedBox(height: 8),
              OceanCard(
                child: SizedBox(
                  height: 170,
                  child: BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, _) {
                              const labels = [
                                'Bottles',
                                'Bags',
                                'Cleanups',
                                'Waste kg',
                                'Water',
                              ];
                              final idx = val.toInt();
                              if (idx < 0 || idx >= labels.length) {
                                return const SizedBox();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  labels[idx],
                                  style: const TextStyle(fontSize: 10.5),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (int i = 0; i < _types.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY:
                                    (totals[_types[i].$1] ?? 0) == 0
                                        ? 0.4
                                        : totals[_types[i].$1]!,
                                width: 20,
                                borderRadius: BorderRadius.circular(8),
                                color:
                                    (totals[_types[i].$1] ?? 0) == 0
                                        ? AppColors.lightMint
                                        : AppColors.oceanBlue,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const SectionHeader(title: 'Recorded Activities'),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const EmptyStateWidget(
                  icon: Icons.eco_outlined,
                  title: 'No logs yet',
                  subtitle:
                      'Tap "Log Action" to record your real conservation steps.',
                )
              else
                for (final e in items) ...[
                  OceanCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${e.quantity.toStringAsFixed(e.type == 'waste_kg' ? 1 : 0)} ${e.unit}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.oceanBlue,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: (e.verified
                                              ? AppColors.successGreen
                                              : AppColors.warningAmber)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      e.verified ? 'Verified' : 'Self-reported',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            e.verified
                                                ? AppColors.successGreen
                                                : AppColors.warningAmber,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(e.displayLabel),
                              if (e.note.isNotEmpty)
                                Text(
                                  e.note,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              Text(
                                OceanDateUtils.formatDateTime(e.recordedAt),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete entry',
                          onPressed: () => progress.deleteEcoImpact(e.id),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
