import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; 
import '../../core/notifications/notification_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = NotificationService();
  String? token;

  @override
  void initState() {
    super.initState();
    _getToken();
  }

  Future<void> _getToken() async {
    token = await FirebaseMessaging.instance.getToken();
    debugPrint('================ FCM TOKEN ================');
    debugPrint(token);
    debugPrint('===========================================');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo FCM Flutter')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                // Prueba de notificación local
                _service.showLocal(title: 'Notificación local',
                    body: 'Hola desde Flutter');
              },
              child: const Text('Mostrar notificación local'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Prueba de Big Picture (usa una URL de imagen de prueba)
                _service.showBigPicture(
                  title: '¡Oferta especial!',
                  body: 'Mira esta increíble imagen',
                  imageUrl: 'https://picsum.photos/400/200' // URL de ejemplo
                );
              },
              child: const Text('Mostrar Big Picture (Local)'),
            ),
            const SizedBox(height: 32),
            const Text(
              'Token del Dispositivo:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: token != null
                  ? SelectableText(
                      token!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    )
                  : const CircularProgressIndicator(),
            ),
          ],
        ),
      ),
    );
  } 
}