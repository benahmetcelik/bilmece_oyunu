// Proje kökünden: dart run tool/generate_sounds.dart
// assets/sounds/ içine correct.wav ve wrong.wav üretir.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

void main() {
  final dir = Directory('assets/sounds');
  if (!dir.existsSync()) dir.createSync(recursive: true);

  // Doğru cevap: kısa yükselen 2 ton (iyimser)
  writeWav('assets/sounds/correct.wav', 0.25, 523.25, 659.25);
  // Yanlış cevap: tek düşük ton (uyarı)
  writeWav('assets/sounds/wrong.wav', 0.2, 200.0, null);
  print('Ses dosyaları oluşturuldu: assets/sounds/correct.wav, wrong.wav');
}

void writeWav(String path, double sec, double freq1, double? freq2) {
  const sampleRate = 44100;
  final numSamples = (sampleRate * sec).round();
  final dataSize = numSamples * 2;
  final data = ByteData(dataSize);

  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    double sample;
    if (freq2 != null && t > sec * 0.5) {
      sample = sin(2 * pi * freq2 * t) * 0.3;
    } else {
      sample = sin(2 * pi * freq1 * t) * 0.3;
    }
    final s = (sample * 32767).round().clamp(-32768, 32767);
    data.setInt16(i * 2, s, Endian.little);
  }

  void addU32(IOSink out, int v) {
    final b = ByteData(4);
    b.setUint32(0, v, Endian.little);
    out.add(b.buffer.asUint8List());
  }

  final file = File(path);
  final out = file.openWrite();
  out.add('RIFF'.codeUnits);
  addU32(out, 36 + dataSize);
  out.add('WAVE'.codeUnits);
  out.add('fmt '.codeUnits);
  addU32(out, 16);
  out.add([1, 0]); // PCM
  out.add([1, 0]); // mono
  addU32(out, sampleRate);
  addU32(out, sampleRate * 2);
  out.add([2, 0]); // block align
  out.add([16, 0]); // bits per sample
  out.add('data'.codeUnits);
  addU32(out, dataSize);
  out.add(data.buffer.asUint8List(0, dataSize));
  out.close();
}
