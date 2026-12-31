import 'package:firebase_messaging/firebase_messaging.dart';
import '../../presentation/providers/directory_provider.dart';
import '../router/app_router.dart';
import 'app_logger.dart';
import 'app_toast.dart';
import 'deep_link_handler.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLogger.i('Background push received: ${message.messageId}');
}

class NotificationService {
  static const String defaultTopic = 'rewa_updates';

  static Uri? extractRouteUri(Map<String, dynamic> data) {
    final route = data['route']?.toString().trim();
    if (route != null && route.isNotEmpty) {
      return Uri.tryParse(route);
    }

    final category = data['category']?.toString().trim();
    final area = data['area']?.toString().trim();
    final query = data['q']?.toString().trim();

    if ((category != null && category.isNotEmpty) ||
        (area != null && area.isNotEmpty) ||
        (query != null && query.isNotEmpty)) {
      return Uri(
        scheme: 'rewatech',
        host: 'technicians',
        queryParameters: {
          if (category != null && category.isNotEmpty) 'category': category,
          if (area != null && area.isNotEmpty) 'area': area,
          if (query != null && query.isNotEmpty) 'q': query,
        },
      );
    }
    return null;
  }

  static Future<void> initialize({
    required AppRouter router,
    required DirectoryProvider provider,
  }) async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      AppLogger.i('Notification permission: ${settings.authorizationStatus}');

      await messaging.subscribeToTopic(defaultTopic);
      AppLogger.i('Subscribed to FCM topic: $defaultTopic');

      FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? '';
        final body = message.notification?.body ?? '';
        final text = [title, body].where((s) => s.isNotEmpty).join(': ');
        AppLogger.i('Foreground push: $text');
        if (text.isNotEmpty) {
          AppToast.info(text);
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final uri = extractRouteUri(message.data);
        if (uri != null) {
          DeepLinkHandler.handleUri(uri, router, provider);
        }
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        final uri = extractRouteUri(initialMessage.data);
        if (uri != null) {
          DeepLinkHandler.handleUri(uri, router, provider);
        }
      }
    } catch (e, st) {
      AppLogger.e('NotificationService init failed', e, st);
    }
  }
}
