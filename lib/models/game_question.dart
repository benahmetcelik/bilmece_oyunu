/// Oyun ekranında kullanılan tek tip soru (Firestore veya gömülü kaynaktan).
class GameQuestion {
  const GameQuestion({
    required this.id,
    required this.questionText,
    required this.choices,
    required this.correctAnswerText,
  });

  /// Benzersiz kimlik (Firestore doc id veya gömülü soru için üretilen).
  final String id;
  final String questionText;
  /// Gösterilecek 4 şık (zaten karıştırılmış).
  final List<String> choices;
  /// Doğru cevabın metni (choices içinden biri).
  final String correctAnswerText;

  bool isCorrect(String selectedText) {
    return selectedText.trim().toLowerCase() == correctAnswerText.trim().toLowerCase();
  }
}
