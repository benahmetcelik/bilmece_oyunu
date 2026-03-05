import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

/// Seriye devam için teşvik mesajları (günlük bildirimde rastgele biri kullanılır).
const List<String> _streakMessages = [
  'Serin kırılmasın! Bugün bir bilmece çöz.',
  'Günlük serin devam etsin. Hadi bir soru çöz!',
  'Seni bekleyen bilmeceler var. Serini sürdür!',
  'Bir bilmece = seri devam. Hadi oyna!',
  'Bugün de oynadın mı? Serini korumak için tıkla!',
  'Bilmeceler seni çağırıyor. Serin kırılmasın!',
  'Günlük alışkanlığını sürdür. Bir bilmece çöz!',
  'Seri rekoruna bir gün daha ekle. Hadi!',
  'Aklını tazele, bir bilmece çöz. Serin devam etsin!',
  'Bugünkü bilmeceni çözdün mü? Seriye devam!',
];

const int _notificationId = 1;
const String _channelId = 'bilmece_daily';
const String _channelName = 'Günlük hatırlatma';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  final Random _random = Random();

  bool get isInitialized => _initialized;

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
    );
    const initSettings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createChannel();
    await _requestPermissions();
    _initialized = true;
  }

  void _onNotificationTap(NotificationResponse response) {
    // Bildirime tıklanınca uygulama zaten açılır (payload ile sayfa yönlendirmesi istenirse eklenebilir).
  }

  Future<void> _createChannel() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: 'Seriye devam etmen için günlük hatırlatma',
          importance: Importance.defaultImportance,
        ),
      );
    }
  }

  Future<void> _requestPermissions() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
    }
    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(alert: true, badge: true);
    }
  }

  /// Ertesi gün [hour]:[minute] (yerel saat) için tek seferlik bildirim planlar.
  /// Önceki planlı bildirimi iptal eder.
  Future<void> scheduleForTomorrowAt(int hour, int minute) async {
    if (!_initialized) await init();
    await _plugin.cancel(_notificationId);

    final now = tz.TZDateTime.now(tz.local);
    final tomorrow = now.add(const Duration(days: 1));
    final scheduled = tz.TZDateTime(tz.local, tomorrow.year, tomorrow.month, tomorrow.day, hour, minute);

    final message = _streakMessages[_random.nextInt(_streakMessages.length)];
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Seriye devam etmen için günlük hatırlatma',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
    );
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _plugin.zonedSchedule(
      _notificationId,
      'Bilmece serin devam etsin!',
      message,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelScheduled() async {
    await _plugin.cancel(_notificationId);
  }
}
