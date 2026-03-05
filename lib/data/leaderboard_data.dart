/// Sahte liderlik tablosu. Kullanıcı puan kazandıkça bu listede yukarı çıkıyormuş hissi verilir.
/// Puanlar düşükten yükseğe dağıtıldı; kullanıcı skoru bu listeye eklenip sıralanacak.
class FakeLeaderboardEntry {
  const FakeLeaderboardEntry({required this.name, required this.score});
  final String name;
  final int score;
}

const List<FakeLeaderboardEntry> fakeLeaderboard = [
  FakeLeaderboardEntry(name: 'Elif K.', score: 10),
  FakeLeaderboardEntry(name: 'Can Y.', score: 20),
  FakeLeaderboardEntry(name: 'Zeynep A.', score: 30),
  FakeLeaderboardEntry(name: 'Burak M.', score: 40),
  FakeLeaderboardEntry(name: 'Deniz T.', score: 50),
  FakeLeaderboardEntry(name: 'Selin Ö.', score: 60),
  FakeLeaderboardEntry(name: 'Emre D.', score: 70),
  FakeLeaderboardEntry(name: 'Ayşe Ç.', score: 80),
  FakeLeaderboardEntry(name: 'Kerem S.', score: 90),
  FakeLeaderboardEntry(name: 'Merve G.', score: 100),
  FakeLeaderboardEntry(name: 'Oğuz L.', score: 110),
  FakeLeaderboardEntry(name: 'Defne P.', score: 120),
  FakeLeaderboardEntry(name: 'Ege K.', score: 130),
  FakeLeaderboardEntry(name: 'Ceren N.', score: 140),
  FakeLeaderboardEntry(name: 'Alp R.', score: 150),
  FakeLeaderboardEntry(name: 'Ece V.', score: 165),
  FakeLeaderboardEntry(name: 'Kaan B.', score: 180),
  FakeLeaderboardEntry(name: 'İrem H.', score: 195),
  FakeLeaderboardEntry(name: 'Arda F.', score: 210),
  FakeLeaderboardEntry(name: 'Sude Y.', score: 225),
  FakeLeaderboardEntry(name: 'Efe C.', score: 240),
  FakeLeaderboardEntry(name: 'Nil Z.', score: 255),
  FakeLeaderboardEntry(name: 'Berk J.', score: 270),
  FakeLeaderboardEntry(name: 'Deren W.', score: 285),
  FakeLeaderboardEntry(name: 'Ela Q.', score: 300),
  FakeLeaderboardEntry(name: 'Koray X.', score: 320),
  FakeLeaderboardEntry(name: 'Melis E.', score: 340),
  FakeLeaderboardEntry(name: 'Tolga U.', score: 360),
  FakeLeaderboardEntry(name: 'Aslı İ.', score: 380),
  FakeLeaderboardEntry(name: 'Onur O.', score: 400),
  FakeLeaderboardEntry(name: 'Burcu Ş.', score: 420),
  FakeLeaderboardEntry(name: 'Volkan Ğ.', score: 440),
  FakeLeaderboardEntry(name: 'Pelin Ü.', score: 460),
  FakeLeaderboardEntry(name: 'Serkan Ö.', score: 480),
  FakeLeaderboardEntry(name: 'Gamze Ç.', score: 500),
  FakeLeaderboardEntry(name: 'Barış A.', score: 530),
  FakeLeaderboardEntry(name: 'Özge S.', score: 560),
  FakeLeaderboardEntry(name: 'Murat D.', score: 590),
  FakeLeaderboardEntry(name: 'Tuğba F.', score: 620),
];
