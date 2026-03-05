import 'package:flutter/material.dart';
import '../models/game_question.dart';
import '../theme/app_theme.dart';
import '../services/score_service.dart';
import '../services/sound_service.dart';
import '../services/firebase_leaderboard_service.dart';
import '../services/questions_service.dart';
import '../services/seen_questions_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameQuestion? _currentQuestion;
  String? _feedback;
  bool _answered = false;
  String? _selectedChoice;
  bool _questionsLoading = true;

  @override
  void initState() {
    super.initState();
    SoundService.instance.preload();
    _loadQuestionsAndPick();
  }

  Future<void> _loadQuestionsAndPick() async {
    setState(() => _questionsLoading = true);
    await QuestionsService.instance.loadFromFirestore();
    if (mounted) {
      setState(() => _questionsLoading = false);
      _pickNewQuestion();
    }
  }

  Future<void> _pickNewQuestion() async {
    final question = await QuestionsService.instance.pickRandom();
    if (question != null) {
      await SeenQuestionsService.instance.markSeen(question.id);
    }
    if (mounted) {
      setState(() {
        _currentQuestion = question;
        _feedback = null;
        _answered = false;
        _selectedChoice = null;
      });
    }
  }

  Future<void> _onChoiceTap(String choice) async {
    if (_currentQuestion == null || _answered) return;
    setState(() {
      _answered = true;
      _selectedChoice = choice;
    });

    final correct = _currentQuestion!.isCorrect(choice);
    if (correct) {
      SoundService.instance.playCorrect();
      final streakBonus = await ScoreService.instance.addScore(points: 10);
      await FirebaseLeaderboardService.instance.updateScore(ScoreService.instance.totalScore);
      setState(() => _feedback = streakBonus
          ? 'Doğru! +10 puan +10 seri bonusu'
          : 'Doğru! +10 puan');
      await Future.delayed(const Duration(milliseconds: 1200));
      if (mounted) _pickNewQuestion();
    } else {
      SoundService.instance.playWrong();
      setState(() => _feedback = 'Yanlış. Doğru cevap: ${_currentQuestion!.correctAnswerText}');
      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) _pickNewQuestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _questionsLoading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: kPrimary),
                    SizedBox(height: 16),
                    Text('Sorular yükleniyor...', style: TextStyle(color: kTextMuted)),
                  ],
                ),
              )
            : _currentQuestion == null
                ? const Center(
                    child: Text(
                      'Yüklenecek bilmece yok.',
                      style: TextStyle(color: kTextMuted, fontSize: 16),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        // Puan ve seri rozetleri
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: kPrimary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                '${ScoreService.instance.totalScore} puan',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: kPrimary,
                                ),
                              ),
                            ),
                            if (ScoreService.instance.streakDays > 0) ...[
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: kSuccess.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.local_fire_department_rounded, color: kSuccess, size: 20),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${ScoreService.instance.streakDays} gün seri',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: kSuccess,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 28),
                        // Soru kartı (ui-kit CourseCard tarzı, yuvarlak mor kart)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: kPrimary,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: kPrimary.withOpacity(0.35),
                                offset: const Offset(0, 10),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: Text(
                            _currentQuestion!.questionText,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              height: 1.35,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Text(
                            'Cevabı seç',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: kTextMuted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._currentQuestion!.choices.map((choice) {
                          final isCorrect = _currentQuestion!.isCorrect(choice);
                          final isSelected = _selectedChoice == choice;
                          Color bgColor = Colors.white;
                          Color textColor = kDarkBlue;
                          if (_answered) {
                            if (isCorrect) {
                              bgColor = kSuccess;
                              textColor = Colors.white;
                            } else if (isSelected && !isCorrect) {
                              bgColor = kError.withOpacity(0.9);
                              textColor = Colors.white;
                            }
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _answered ? null : () => _onChoiceTap(choice),
                                borderRadius: BorderRadius.circular(kRadiusCard),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(kRadiusCard),
                                    border: Border.all(
                                      color: _answered
                                          ? Colors.transparent
                                          : kBorderLight,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: kShadowLight.withOpacity(0.08),
                                        offset: const Offset(0, 4),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    choice,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        if (_feedback != null) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                            decoration: BoxDecoration(
                              color: _currentQuestion!.isCorrect(_selectedChoice ?? '')
                                  ? kSuccess.withOpacity(0.12)
                                  : kError.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(kRadiusButton),
                            ),
                            child: Text(
                              _feedback!,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _currentQuestion!.isCorrect(_selectedChoice ?? '')
                                    ? kSuccess
                                    : kError,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
      ),
    );
  }
}
