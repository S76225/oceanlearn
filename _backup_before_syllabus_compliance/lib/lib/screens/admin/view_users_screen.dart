import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/ocean_models.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// Read-only Admin Users directory with search bar.
class ViewUsersScreen extends StatefulWidget {
  const ViewUsersScreen({super.key});

  @override
  State<ViewUsersScreen> createState() => _ViewUsersScreenState();
}

class _ViewUsersScreenState extends State<ViewUsersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final filtered =
        admin.users
            .where(
              (u) =>
                  _query.isEmpty ||
                  u.name.toLowerCase().contains(_query) ||
                  u.email.toLowerCase().contains(_query),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('View Users'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: admin.loadUsers,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search name or email...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child:
                admin.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                    ? const EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'No users found',
                      subtitle: 'Registered learners will appear here.',
                    )
                    : ListView.separated(
                      padding: const EdgeInsets.all(18),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final u = filtered[i];
                        return OceanCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.oceanBlue,
                                    child: Text(
                                      u.name.isNotEmpty
                                          ? u.name[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          u.name,
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                        ),
                                        Text(
                                          u.email,
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      u.role.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    side: BorderSide.none,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 12,
                                runSpacing: 6,
                                children: [
                                  Text('Points: ${u.totalPoints}'),
                                  Text('Level: ${getUserLevel(u.totalPoints)}'),
                                  Text('Lessons: ${u.completedLessons}'),
                                  Text('Challenges: ${u.completedActivities}'),
                                  Text('Best Quiz: ${u.highestScore}/10'),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
