import '../data/leaderboard_data.dart';

class LeaderboardItem {
  const LeaderboardItem({
    required this.rank,
    required this.name,
    required this.score,
    required this.isCurrentUser,
  });
  final int rank;
  final String name;
  final int score;
  final bool isCurrentUser;
}

/// Sahte listeyi kullanıcı skoru ile birleştirir, puana göre sıralar ve sıra numarası verir.
List<LeaderboardItem> buildLeaderboardWithUser({
  required int userScore,
  String currentUserName = 'Sen',
}) {
  final all = <({String name, int score, bool isUser})>[];
  for (final e in fakeLeaderboard) {
    all.add((name: e.name, score: e.score, isUser: false));
  }
  all.add((name: currentUserName, score: userScore, isUser: true));

  all.sort((a, b) => b.score.compareTo(a.score));

  return List.generate(all.length, (i) {
    final e = all[i];
    return LeaderboardItem(
      rank: i + 1,
      name: e.name,
      score: e.score,
      isCurrentUser: e.isUser,
    );
  });
}
