import 'dart:io';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'core/notifications/notification_service.dart';
import 'firebase_messaging_handler.dart';
import 'app.dart'; 
import 'firebase_options.dart';

Future<void> main() async { 
  // 1. Asegurar inicialización de Flutter
  WidgetsFlutterBinding.ensureInitialized();
  // 2. Inicializar Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Configurar handler de background
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // 4. Inicializar servicio de notificaciones locales
  final notificationService = NotificationService();
  await notificationService.init();

  // 5. Crear canal por defecto para FCM (el de AndroidManifest)
  await _ensureFcmDefaultChannel();

  // 6. Solicitar permisos (iOS y Android 13+)
  await _requestPermissions();

  // 7. Configurar handlers de foreground (cuando la app está abierta)
  _configureForegroundHandlers(notificationService);

  // 8. Correr la App (envuelta en ProviderScope de Riverpod)
  runApp(const ProviderScope(child: MyApp())); 
}

Future<void> _requestPermissions() async {
  final messaging = FirebaseMessaging.instance;

  if (Platform.isIOS) {
    await messaging.requestPermission(alert: true, badge: true, sound: true);
  } else if (Platform.isAndroid) {
    // En Android 13+, usamos flutter_local_notifications para pedir el permiso POST_NOTIFICATIONS
    final androidImpl = FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
  }
}

void _configureForegroundHandlers(NotificationService local) {
  // 1. Handler para cuando llega un mensaje CON LA APP ABIERTA (Foreground)
  FirebaseMessaging.onMessage.listen((message) {
    log('¡Mensaje recibido en Foreground!');
    final title = message.notification?.title ?? 'Mensaje';
    final body = message.notification?.body ?? 'Tienes una notificación';

    // Mostramos la notificación manualmente usando el servicio local
    local.showLocal(title: title, body: body);
  });

  // 2. Handler para cuando el usuario TOCA la notificación (y la app estaba en background)
  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    log('onMessageOpenedApp: ${message.data}');
    // TODO: Aquí va la lógica de Deep Link para navegar a una pantalla específica
  });
} 

/// Crea el canal que usa FCM por defecto (el de AndroidManifest)
Future<void> _ensureFcmDefaultChannel() async {
  const channel = AndroidNotificationChannel(
    'default_channel_fcm', //(Debe coincidir con AndroidManifest)
    'General (FCM)', 
    description: 'Canal por defecto para mensajes FCM', 
    importance: Importance.high,
    playSound: true,
  );

  final plugin = FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  await plugin?.createNotificationChannel(channel);
}