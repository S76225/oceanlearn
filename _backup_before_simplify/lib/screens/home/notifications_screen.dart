import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/ocean_utils.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// In-app notification history screen powered by Cloud Firestore.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case 'achievement':
        return Icons.emoji_events_rounded;
      case 'challenge':
        return Icons.eco_rounded;
      case 'aquarium':
        return Icons.water_rounded;
      case 'reminder':
        return Icons.alarm_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'achievement':
        return AppColors.warningAmber;
      case 'challenge':
        return AppColors.successGreen;
      case 'aquarium':
        return AppColors.brightAqua;
      case 'reminder':
        return AppColors.coralOrange;
      default:
        return AppColors.oceanBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final items = progress.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (progress.unreadNotificationsCount > 0)
            TextButton(
              onPressed: () => progress.markAllNotificationsRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body:
          items.isEmpty
              ? const EmptyStateWidget(
                icon: Icons.notifications_none_rounded,
                title: 'All caught up!',
                subtitle:
                    'Achievements, aquarium unlocks, and challenge review updates will appear here.',
              )
              : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = items[i];
                  final color = _colorForType(n.type);
                  return OceanCard(
                    padding: const EdgeInsets.all(14),
                    color:
                        n.isRead
                            ? null
                            : AppColors.lightMint.withValues(alpha: 0.28),
                    onTap:
                        n.isRead
                            ? null
                            : () => progress.markNotificationRead(n.id),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _iconForType(n.type),
                            color: color,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontSize: 15),
                                    ),
                                  ),
                                  if (!n.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: AppColors.coralOrange,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                n.body,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                OceanDateUtils.relativeTime(n.createdAt),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
    );
  }
}
