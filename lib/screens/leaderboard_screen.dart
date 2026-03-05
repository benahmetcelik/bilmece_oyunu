import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/score_service.dart';
import '../services/firebase_leaderboard_service.dart';
import '../services/leaderboard_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    ScoreService.instance.load();
  }

  Future<void> _retryFirebase() async {
    setState(() => _retrying = true);
    await FirebaseLeaderboardService.instance.init();
    setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final fb = FirebaseLeaderboardService.instance;
    ScoreService.instance.load();

    if (!fb.isReady) {
      final userScore = ScoreService.instance.totalScore;
      final fallbackItems = buildLeaderboardWithUser(
        userScore: userScore,
        currentUserName: fb.displayName,
      );
      return Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Liderlik',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: kDarkBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Yerel sıralama görünüyor.',
                        style: TextStyle(
                          fontSize: 14,
                          color: kTextMuted,
                        ),
                      ),
                      if (fb.lastError != null && fb.lastError!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _ErrorCard(message: fb.lastError!),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        'Çevrimiçi sıralama için aşağıdaki butonu deneyin.',
                        style: TextStyle(fontSize: 13, color: kTextMuted),
                      ),
                      const SizedBox(height: 12),
                      if (!_retrying)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _retryFirebase,
                            icon: const Icon(Icons.cloud_sync, size: 20),
                            label: const Text('Çevrimiçi sıralamaya bağlan'),
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = fallbackItems[index];
                      return _LeaderboardTile(
                        rank: item.rank,
                        name: item.name,
                        score: item.score,
                        isCurrentUser: item.isCurrentUser,
                      );
                    },
                    childCount: fallbackItems.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<LeaderboardEntry>>(
          stream: fb.leaderboardStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: kPrimary),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Hata: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kTextMuted),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _retryFirebase,
                        icon: const Icon(Icons.refresh, size: 20),
                        label: const Text('Tekrar dene'),
                      ),
                    ],
                  ),
                ),
              );
            }
            final list = snapshot.data ?? [];
            if (list.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Henüz sıralama yok. İlk doğru cevabı sen ver!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: kTextMuted),
                  ),
                ),
              );
            }
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Text(
                      'Liderlik',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: kDarkBlue,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = list[index];
                        return _LeaderboardTile(
                          rank: item.rank,
                          name: item.username,
                          score: item.score,
                          isCurrentUser: item.isCurrentUser,
                        );
                      },
                      childCount: list.length,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kError.withOpacity(0.1),
        borderRadius: BorderRadius.circular(kRadiusCard),
        border: Border.all(color: kError.withOpacity(0.3)),
      ),
      child: Text(
        message,
        style: const TextStyle(fontSize: 13, color: kError),
      ),
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  const _LeaderboardTile({
    required this.rank,
    required this.name,
    required this.score,
    required this.isCurrentUser,
  });

  final int rank;
  final String name;
  final int score;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isCurrentUser ? kPrimary.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(kRadiusCard),
        border: isCurrentUser ? Border.all(color: kPrimary.withOpacity(0.3)) : null,
        boxShadow: [
          BoxShadow(
            color: kShadowLight.withOpacity(0.06),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isCurrentUser ? kPrimary : kDarkBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: isCurrentUser ? Colors.white : kDarkBlue,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isCurrentUser ? FontWeight.w600 : FontWeight.w500,
                color: kDarkBlue,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '$score puan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: isCurrentUser ? FontWeight.w600 : FontWeight.w500,
              color: isCurrentUser ? kPrimary : kTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}
