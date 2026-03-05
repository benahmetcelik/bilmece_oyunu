import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/score_service.dart';
import '../services/firebase_leaderboard_service.dart';
import '../services/seen_questions_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    ScoreService.instance.load();
  }

  Future<void> _changeUsername() async {
    final fb = FirebaseLeaderboardService.instance;
    final current = fb.username ?? '';
    final controller = TextEditingController(text: current);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusNav)),
        title: const Text('Kullanıcı adını değiştir'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Kullanıcı adı',
            hintText: '8-20 karakter',
          ),
          maxLength: 20,
          autofocus: true,
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: FilledButton.styleFrom(backgroundColor: kPrimary),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty && mounted) {
      final ok = await fb.updateUsername(newName);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok ? 'Kullanıcı adı güncellendi.' : 'Güncellenemedi, tekrar dene.'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        setState(() {});
      }
    }
  }

  Future<void> _resetScore() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusNav)),
        title: const Text('Puanı sıfırla'),
        content: const Text(
          'Toplam puanın, doğru cevap sayın, günlük serin ve görülen sorular listesi sıfırlanacak. Sıralamadaki puanın da sıfırlanır. Emin misin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: kError),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await ScoreService.instance.reset();
      await SeenQuestionsService.instance.clear();
      await FirebaseLeaderboardService.instance.updateScore(0);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final fb = FirebaseLeaderboardService.instance;
    return Scaffold(
      body: FutureBuilder<void>(
        future: ScoreService.instance.load(),
        builder: (context, _) {
          final score = ScoreService.instance.totalScore;
          final correctCount = ScoreService.instance.correctCount;
          final username = fb.displayName;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Profil',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: kDarkBlue,
                  ),
                ),
                const SizedBox(height: 24),
                _ProfileCard(
                  onTap: _changeUsername,
                  title: username,
                  subtitle: 'Kullanıcı adı (değiştirmek için dokun)',
                  trailing: const Icon(Icons.edit_rounded, color: kPrimary, size: 22),
                ),
                const SizedBox(height: 14),
                _StatCard(value: '$score', label: 'Toplam puan', color: kPrimary),
                const SizedBox(height: 14),
                _StatCard(value: '$correctCount', label: 'Doğru bilmece', color: kDarkBlue),
                const SizedBox(height: 14),
                _StatCard(
                  value: '${ScoreService.instance.streakDays}',
                  label: 'Günlük seri',
                  color: kSuccess,
                ),
                const SizedBox(height: 14),
                _StatCard(
                  value: '-',
                  label: 'Sıralamadaki yerin',
                  color: kDarkBlue,
                  child: StreamBuilder<List<LeaderboardEntry>>(
                    stream: fb.leaderboardStream(),
                    builder: (context, snap) {
                      int myRank = 0;
                      if (snap.hasData) {
                        for (final e in snap.data!) {
                          if (e.isCurrentUser) {
                            myRank = e.rank;
                            break;
                          }
                        }
                      }
                      return Text(
                        myRank > 0 ? '#$myRank' : '-',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: kDarkBlue,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _resetScore,
                    icon: const Icon(Icons.restart_alt_rounded, size: 20),
                    label: const Text('Puanı sıfırla'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kError,
                      side: const BorderSide(color: kError),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.onTap,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(kRadiusCard),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(kRadiusCard),
            boxShadow: [
              BoxShadow(
                color: kShadowLight.withOpacity(0.08),
                offset: const Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: kDarkBlue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: kTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.color,
    this.value,
    this.child,
  });

  final String label;
  final Color color;
  final String? value;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: [
          BoxShadow(
            color: kShadowLight.withOpacity(0.08),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          if (child != null)
            child!
          else
            Text(
              value ?? '-',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: kTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}
