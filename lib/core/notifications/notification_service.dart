import 'package:flutter_local_notifications/flutter_local_notifications.dart'; // [cite: 161]

class NotificationService { 
  final FlutterLocalNotificationsPlugin local = FlutterLocalNotificationsPlugin();

  static const _channelId = 'default_channel_v2'; 
  static const _channelName = 'General';
  static const _channelDesc = 'Canal de notificaciones generales';

  Future<void> init() async { 

    const androidInit = AndroidInitializationSettings('@drawable/ic_stat_notify'); 

    // Configuración de inicialización para iOS
    const iosInit = DarwinInitializationSettings( 
      requestAlertPermission: true, 
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(android: androidInit, iOS: iosInit);
    await local.initialize(settings);

    // Crear el canal de notificación local
    await _createLocalChannel();
  } 

  Future<void> _createLocalChannel() async {
    const channel = AndroidNotificationChannel( 
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.high,
      playSound: true,
    );

    await local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Muestra una notificación local simple
  Future<void> showLocal({required String title, required String body}) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );
    const iosDetails = DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true);

    await local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }

  /// Muestra notificación con imagen remota (Big Picture)
  Future<void> showBigPicture({required String title, required String body, required String imageUrl}) async {
    // Define el estilo Big Picture
    final bigPicture = BigPictureStyleInformation(
      FilePathAndroidBitmap(imageUrl), // Usa URI remota
      contentTitle: title,
      summaryText: body,
      hideExpandedLargeIcon: false, 
    );

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      styleInformation: bigPicture,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );
    const iosDetails = DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true);

    await local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }
}