/// Tek bir bilmece. Cevap şıklar arasından seçilir.
class Riddle {
  const Riddle({
    required this.question,
    required this.answer,
    required this.wrongChoices,
  });

  final String question;
  final String answer;
  /// Doğru cevaba eklenecek 3 yanlış şık (toplam 4 seçenek olur).
  final List<String> wrongChoices;

  /// Tüm şıkları döndürür (doğru + yanlışlar), karıştırılmış sırada kullanılacak.
  List<String> get allChoices {
    return [answer, ...wrongChoices];
  }

  /// Seçilen şığın doğru olup olmadığını kontrol eder.
  bool isCorrectChoice(String chosen) {
    return chosen.trim().toLowerCase() == answer.trim().toLowerCase();
  }
}
