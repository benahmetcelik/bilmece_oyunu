import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Doğru / yanlış cevap ses efektleri. Önceden yüklenir, tıklanınca gecikmesiz çalar.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _playerCorrect = AudioPlayer();
  final AudioPlayer _playerWrong = AudioPlayer();
  bool _preloaded = false;

  static const String _correct = 'sounds/correct.wav';
  static const String _wrong = 'sounds/wrong.wav';

  /// Oyun ekranı açıldığında çağrılır; sesler belleğe yüklenir.
  Future<void> preload() async {
    if (_preloaded) return;
    try {
      await _playerCorrect.setSource(AssetSource(_correct));
      await _playerCorrect.setReleaseMode(ReleaseMode.stop);
      await _playerWrong.setSource(AssetSource(_wrong));
      await _playerWrong.setReleaseMode(ReleaseMode.stop);
      _preloaded = true;
    } catch (_) {}
  }

  void playCorrect() {
    try {
      _playerCorrect.seek(Duration.zero);
      _playerCorrect.resume();
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  void playWrong() {
    try {
      _playerWrong.seek(Duration.zero);
      _playerWrong.resume();
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }
}
