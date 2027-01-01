import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// Public leaderboard showing weekly and all-time top ocean protectors
/// using public-only display profiles (no email addresses exposed).
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lb = context.watch<LeaderboardProvider>();
    final currentUid = context.watch<AuthProvider>().uid;
    final entries = lb.entries;

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('All-Time')),
                        selected: !lb.weeklyMode,
                        onSelected: (_) => lb.toggleMode(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Weekly')),
                        selected: lb.weeklyMode,
                        onSelected: (_) => lb.toggleMode(true),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child:
                    lb.isLoading
                        ? ListView.separated(
                          padding: const EdgeInsets.all(18),
                          itemCount: 5,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 10),
                          itemBuilder:
                              (_, __) => const SkeletonCard(height: 70),
                        )
                        : lb.errorMessage != null
                        ? ErrorRetryWidget(
                          message: lb.errorMessage!,
                          onRetry: () => lb.listen(weekly: lb.weeklyMode),
                        )
                        : entries.isEmpty
                        ? const EmptyStateWidget(
                          icon: Icons.leaderboard_rounded,
                          title: 'No rankings yet',
                          subtitle:
                              'Complete lessons and quizzes to appear on the public leaderboard!',
                        )
                        : ListView(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                          children: [
                            if (entries.isNotEmpty)
                              _Podium(
                                top3: entries.take(3).toList(),
                                weekly: lb.weeklyMode,
                              ),
                            const SizedBox(height: 18),
                            for (int i = 0; i < entries.length; i++) ...[
                              Builder(
                                builder: (_) {
                                  final e = entries[i];
                                  final isMe = e.uid == currentUid;
                                  final pts =
                                      lb.weeklyMode
                                          ? e.weeklyPoints
                                          : e.totalPoints;
                                  return OceanCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    color:
                                        isMe
                                            ? AppColors.lightMint.withValues(
                                              alpha: 0.42,
                                            )
                                            : null,
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 30,
                                          child: Text(
                                            '#${i + 1}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color:
                                                  i < 3
                                                      ? AppColors.coralOrange
                                                      : AppColors.mutedText,
                                            ),
                                          ),
                                        ),
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: AppColors.oceanBlue,
                                          backgroundImage:
                                              e.avatarUrl.isNotEmpty
                                                  ? NetworkImage(e.avatarUrl)
                                                  : null,
                                          child:
                                              e.avatarUrl.isEmpty
                                                  ? Text(
                                                    e.displayName.isNotEmpty
                                                        ? e.displayName[0]
                                                            .toUpperCase()
                                                        : 'O',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  )
                                                  : null,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                isMe
                                                    ? '${e.displayName} (You)'
                                                    : e.displayName,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(fontSize: 15),
                                              ),
                                              Text(
                                                e.level,
                                                style:
                                                    Theme.of(
                                                      context,
                                                    ).textTheme.bodySmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          '$pts pts',
                                          style: const TextStyle(
                                            color: AppColors.oceanBlue,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                            ],
                          ],
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  final List<PublicProfileModel> top3;
  final bool weekly;

  const _Podium({required this.top3, required this.weekly});

  @override
  Widget build(BuildContext context) {
    final first = top3.isNotEmpty ? top3[0] : null;
    final second = top3.length > 1 ? top3[1] : null;
    final third = top3.length > 2 ? top3[2] : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (second != null)
            _PodiumColumn(
              entry: second,
              rank: 2,
              height: 74,
              color: const Color(0xFFCBD5E1),
              weekly: weekly,
            ),
          if (first != null)
            _PodiumColumn(
              entry: first,
              rank: 1,
              height: 104,
              color: const Color(0xFFFBBF24),
              weekly: weekly,
            ),
          if (third != null)
            _PodiumColumn(
              entry: third,
              rank: 3,
              height: 58,
              color: const Color(0xFFFB923C),
              weekly: weekly,
            ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  final PublicProfileModel entry;
  final int rank;
  final double height;
  final Color color;
  final bool weekly;

  const _PodiumColumn({
    required this.entry,
    required this.rank,
    required this.height,
    required this.color,
    required this.weekly,
  });

  @override
  Widget build(BuildContext context) {
    final pts = weekly ? entry.weeklyPoints : entry.totalPoints;
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            radius: rank == 1 ? 28 : 22,
            backgroundColor: color,
            backgroundImage:
                entry.avatarUrl.isNotEmpty
                    ? NetworkImage(entry.avatarUrl)
                    : null,
            child:
                entry.avatarUrl.isEmpty
                    ? Text(
                      entry.displayName.isNotEmpty
                          ? entry.displayName[0].toUpperCase()
                          : 'O',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepOceanNavy,
                      ),
                    )
                    : null,
          ),
          const SizedBox(height: 6),
          Text(
            entry.displayName.split(' ').first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          Text(
            '$pts pts',
            style: const TextStyle(
              color: AppColors.lightMint,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: height,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.25),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
              border: Border.all(color: color),
            ),
            child: Text(
              '#$rank',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
