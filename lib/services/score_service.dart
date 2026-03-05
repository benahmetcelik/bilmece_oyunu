import 'package:shared_preferences/shared_preferences.dart';

const String _keyTotalScore = 'total_score';
const String _keyCorrectCount = 'correct_count';
const String _keyLastPlayDate = 'last_play_date';
const String _keyStreakDays = 'streak_days';

/// Bugünün tarihini yyyy-MM-dd olarak döndürür (yerel).
String _todayString() {
  final n = DateTime.now();
  return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

/// [dateStr] yyyy-MM-dd formatında; dün mü kontrol eder.
bool _isYesterday(String dateStr, String today) {
  final t = DateTime.parse(today);
  final y = t.subtract(const Duration(days: 1));
  final yesterday = '${y.year}-${y.month.toString().padLeft(2, '0')}-${y.day.toString().padLeft(2, '0')}';
  return dateStr == yesterday;
}

class ScoreService {
  ScoreService._();
  static final ScoreService instance = ScoreService._();

  int _totalScore = 0;
  int _correctCount = 0;
  String? _lastPlayDate;
  int _streakDays = 0;
  bool _loaded = false;

  int get totalScore => _totalScore;
  int get correctCount => _correctCount;
  int get streakDays => _streakDays;
  String? get lastPlayDate => _lastPlayDate;

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _totalScore = prefs.getInt(_keyTotalScore) ?? 0;
    _correctCount = prefs.getInt(_keyCorrectCount) ?? 0;
    _lastPlayDate = prefs.getString(_keyLastPlayDate);
    _streakDays = prefs.getInt(_keyStreakDays) ?? 0;
    _loaded = true;
  }

  /// Doğru cevap: 10 puan. Günlük seri varsa (dün de oynadıysa) ekstra +10 puan.
  /// [addScore] sonrası bu günde seri bonusu verildiyse true döner (UI'da göstermek için).
  Future<bool> addScore({int points = 10}) async {
    final today = _todayString();
    int toAdd = points;
    bool streakBonusGiven = false;

    if (_lastPlayDate == today) {
      // Bugün zaten oynanmış, sadece normal puan (seri bonusu günde bir kez)
      // Aynı gün içinde tekrar doğru cevap: sadece 10
    } else if (_lastPlayDate != null && _isYesterday(_lastPlayDate!, today)) {
      // Dün oynanmış → seri devam, +10 seri bonusu
      _streakDays += 1;
      toAdd += 10;
      streakBonusGiven = true;
      _lastPlayDate = today;
    } else {
      // İlk gün veya seri kırıldı
      _streakDays = 1;
      _lastPlayDate = today;
    }

    _totalScore += toAdd;
    _correctCount += 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTotalScore, _totalScore);
    await prefs.setInt(_keyCorrectCount, _correctCount);
    await prefs.setString(_keyLastPlayDate, _lastPlayDate!);
    await prefs.setInt(_keyStreakDays, _streakDays);
    return streakBonusGiven;
  }

  Future<void> reset() async {
    _totalScore = 0;
    _correctCount = 0;
    _lastPlayDate = null;
    _streakDays = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyTotalScore);
    await prefs.remove(_keyCorrectCount);
    await prefs.remove(_keyLastPlayDate);
    await prefs.remove(_keyStreakDays);
  }
}
