import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _keyUserId = 'firebase_user_id';
const String _keyUsername = 'username';
const String _collectionLeaderboard = 'leaderboard';

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.username,
    required this.score,
    required this.isCurrentUser,
  });
  final int rank;
  final String userId;
  final String username;
  final int score;
  final bool isCurrentUser;
}

/// Firebase Auth (anon) + Firestore ile gerçek sıralama.
/// Varsayılan kullanıcı adı 8–12 karakter rastgele; kullanıcı değiştirebilir.
class FirebaseLeaderboardService {
  FirebaseLeaderboardService._();
  static final FirebaseLeaderboardService instance = FirebaseLeaderboardService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();

  String? _userId;
  String? _username;
  String _usernameLocal = '';
  bool _initialized = false;
  String? _lastError;

  String? get userId => _userId;
  String? get username => _username ?? (_usernameLocal.isNotEmpty ? _usernameLocal : null);
  /// Her zaman gösterilecek isim (Firebase gelmeden de yerel isim var).
  String get displayName => _username ?? (_usernameLocal.isNotEmpty ? _usernameLocal : 'Oyuncu');
  bool get isReady => _initialized && _userId != null;
  String? get lastError => _lastError;

  static const _chars = 'abcdefghijklmnopqrstuvwxyz0123456789';

  /// 8–12 karakter rastgele kullanıcı adı üretir.
  String generateRandomUsername() {
    final length = 8 + _random.nextInt(5);
    return List.generate(length, (_) => _chars[_random.nextInt(_chars.length)]).join();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString(_keyUsername);
    _usernameLocal = (savedUsername != null && savedUsername.isNotEmpty)
        ? savedUsername
        : generateRandomUsername();
    if (savedUsername == null || savedUsername.isEmpty) {
      await prefs.setString(_keyUsername, _usernameLocal);
    }

    if (_initialized) return;
    _lastError = null;
    try {
      User? user = _auth.currentUser;
      if (user == null) {
        final cred = await _auth.signInAnonymously();
        user = cred.user;
      }
      if (user == null) {
        _lastError = 'Anonim giriş başarısız. Authentication → Anonymous açık mı?';
        return;
      }
      _userId = user.uid;
      _username = prefs.getString(_keyUsername) ?? _usernameLocal;

      final doc = await _firestore.collection(_collectionLeaderboard).doc(_userId).get();
      if (doc.exists) {
        _username = doc.data()?['username'] as String? ?? _username;
      } else {
        _username ??= _usernameLocal;
        await prefs.setString(_keyUserId, _userId!);
        await prefs.setString(_keyUsername, _username!);
        await _firestore.collection(_collectionLeaderboard).doc(_userId).set({
          'username': _username,
          'score': 0,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await prefs.setString(_keyUsername, _username!);
      _initialized = true;
      _lastError = null;
      await _syncLocalScore();
    } catch (e) {
      _initialized = false;
      final msg = e.toString();
      if (msg.contains('PERMISSION_DENIED') || msg.contains('permission-denied')) {
        _lastError = 'Firestore izni yok. Console’da Firestore kurallarını kontrol edin.';
      } else if (msg.contains('UNAVAILABLE') || msg.contains('unavailable') || msg.contains('network')) {
        _lastError = 'Ağ hatası. İnternet bağlantısını kontrol edin.';
      } else if (msg.contains('Firebase') && msg.contains('initialize')) {
        _lastError = 'Firebase başlatılamadı. google-services.json / GoogleService-Info.plist doğru mu?';
      } else {
        _lastError = msg.length > 80 ? '${msg.substring(0, 80)}…' : msg;
      }
    }
  }

  /// Uygulama açılışında yerel puanı Firestore ile eşitler.
  Future<void> _syncLocalScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final score = prefs.getInt('total_score') ?? 0;
      await updateScore(score);
    } catch (_) {}
  }

  /// Skoru Firestore'da günceller (yerel puan senkronu için).
  Future<void> updateScore(int score) async {
    if (_userId == null) return;
    try {
      await _firestore.collection(_collectionLeaderboard).doc(_userId).set({
        'username': _username ?? generateRandomUsername(),
        'score': score,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  /// Kullanıcı adını günceller (önce yerel, sonra Firestore varsa senkron).
  Future<bool> updateUsername(String newUsername) async {
    final trimmed = newUsername.trim();
    if (trimmed.isEmpty) return false;
    _username = trimmed;
    _usernameLocal = trimmed;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUsername, trimmed);
    } catch (_) {}
    if (_userId != null) {
      try {
        await _firestore.collection(_collectionLeaderboard).doc(_userId).set({
          'username': trimmed,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
    return true;
  }

  /// Liderlik tablosu stream (puana göre azalan, en üst 100).
  Stream<List<LeaderboardEntry>> leaderboardStream() {
    return _firestore
        .collection(_collectionLeaderboard)
        .orderBy('score', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) {
      int rank = 0;
      return snap.docs.map((doc) {
        rank++;
        final d = doc.data();
        final uid = doc.id;
        return LeaderboardEntry(
          rank: rank,
          userId: uid,
          username: (d['username'] as String?) ?? '?',
          score: (d['score'] as int?) ?? 0,
          isCurrentUser: uid == _userId,
        );
      }).toList();
    });
  }
}
