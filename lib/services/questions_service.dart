import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/game_question.dart';
import '../data/riddles_data.dart';
import '../data/seed_questions_data.dart';
import '../models/riddle.dart';
import 'seen_questions_service.dart';

const String _collectionQuestions = 'questions';

/// Soruları Firestore 'questions' koleksiyonundan alır; boş/hata durumunda gömülü listeyi kullanır.
class QuestionsService {
  QuestionsService._();
  static final QuestionsService instance = QuestionsService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();

  List<GameQuestion>? _cachedFirestoreQuestions;
  bool _loading = false;
  String? _lastError;

  bool get isLoading => _loading;
  String? get lastError => _lastError;

  /// Firestore'dan soruları yükler. Hata veya boşsa cache temizlenir.
  Future<void> loadFromFirestore() async {
    if (_loading) return;
    _loading = true;
    _lastError = null;
    try {
      final snap = await _firestore
          .collection(_collectionQuestions)
          .orderBy('level')
          .get();
      final list = <GameQuestion>[];
      for (final doc in snap.docs) {
        final q = _docToGameQuestion(doc);
        if (q != null) list.add(q);
      }
      _cachedFirestoreQuestions = list.isEmpty ? null : list;
    } catch (e) {
      _lastError = e.toString();
      _cachedFirestoreQuestions = null;
    } finally {
      _loading = false;
    }
  }

  GameQuestion? _docToGameQuestion(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>?;
    if (d == null) return null;
    final question = d['question'] as String?;
    final a = d['a'] as String?;
    final b = d['b'] as String?;
    final c = d['c'] as String?;
    final dVal = d['d'] as String?;
    final answerKey = (d['answer'] as String?)?.toLowerCase().trim();
    if (question == null || answerKey == null) return null;
    final options = <String>[];
    if (a != null && a.isNotEmpty) options.add(a);
    if (b != null && b.isNotEmpty) options.add(b);
    if (c != null && c.isNotEmpty) options.add(c);
    if (dVal != null && dVal.isNotEmpty) options.add(dVal);
    if (options.length < 2) return null;
    String? correctText;
    if (answerKey == 'a') correctText = a;
    else if (answerKey == 'b') correctText = b;
    else if (answerKey == 'c') correctText = c;
    else if (answerKey == 'd') correctText = dVal;
    if (correctText == null || !options.contains(correctText)) correctText = options.first;
    final choices = List<String>.from(options)..shuffle(_random);
    return GameQuestion(
      id: doc.id,
      questionText: question,
      choices: choices,
      correctAnswerText: correctText,
    );
  }

  /// Kullanılacak soru listesi: önce Firestore cache, yoksa gömülü liste.
  List<GameQuestion> getQuestions() {
    if (_cachedFirestoreQuestions != null && _cachedFirestoreQuestions!.isNotEmpty) {
      return _cachedFirestoreQuestions!;
    }
    return _embeddedAsGameQuestions();
  }

  List<GameQuestion> _embeddedAsGameQuestions() {
    final result = <GameQuestion>[];
    for (var i = 0; i < turkishRiddles.length; i++) {
      final r = turkishRiddles[i];
      final ch = List<String>.from(r.allChoices)..shuffle(_random);
      result.add(GameQuestion(
        id: 'emb_${i}_${r.question.hashCode.abs()}',
        questionText: r.question,
        choices: ch,
        correctAnswerText: r.answer,
      ));
    }
    return result;
  }

  /// Görülmemiş sorulardan rastgele birini seçer. Hepsi görüldüyse listeyi sıfırlayıp seçer.
  Future<GameQuestion?> pickRandom() async {
    final list = getQuestions();
    if (list.isEmpty) return null;
    final seen = await SeenQuestionsService.instance.getSeenIds();
    var available = list.where((q) => !seen.contains(q.id)).toList();
    if (available.isEmpty) {
      await SeenQuestionsService.instance.clear();
      available = list;
    }
    return available[_random.nextInt(available.length)];
  }

  /// 30 örnek soruyu Firestore 'questions' koleksiyonuna yazar.
  /// Firestore kurallarında questions için geçici olarak create izni gerekir.
  Future<String> seedQuestionsToFirestore() async {
    try {
      final col = _firestore.collection(_collectionQuestions);
      for (final data in seedQuestionsData) {
        await col.add(data);
      }
      _cachedFirestoreQuestions = null;
      return '${seedQuestionsData.length} soru eklendi.';
    } catch (e) {
      return 'Hata: $e';
    }
  }
}
