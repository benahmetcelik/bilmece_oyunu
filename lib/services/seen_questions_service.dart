import 'package:shared_preferences/shared_preferences.dart';

const String _keySeenIds = 'seen_question_ids';
const int _maxSeenCount = 500;

/// Kullanıcının daha önce gördüğü soru id'lerini saklar.
class SeenQuestionsService {
  SeenQuestionsService._();
  static final SeenQuestionsService instance = SeenQuestionsService._();

  List<String> _seenIds = [];
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _seenIds = prefs.getStringList(_keySeenIds) ?? [];
    _loaded = true;
  }

  /// Soruyu görüldü olarak işaretler.
  Future<void> markSeen(String questionId) async {
    await _ensureLoaded();
    if (_seenIds.contains(questionId)) return;
    _seenIds.add(questionId);
    if (_seenIds.length > _maxSeenCount) {
      _seenIds = _seenIds.sublist(_seenIds.length - _maxSeenCount ~/ 2);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keySeenIds, _seenIds);
  }

  /// Görülen id'lerin kümesini döndürür (soru seçerken hariç tutulacak).
  Future<Set<String>> getSeenIds() async {
    await _ensureLoaded();
    return _seenIds.toSet();
  }

  /// Tüm görülenleri temizler (tüm sorular görüldüğünde otomatik veya puan sıfırlanınca).
  Future<void> clear() async {
    _seenIds = [];
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySeenIds);
  }
}
