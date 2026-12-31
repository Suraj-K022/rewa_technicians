import 'package:firebase_analytics/firebase_analytics.dart';
import 'app_logger.dart';

class AppAnalytics {
  static Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: name,
        parameters: parameters,
      );
      AppLogger.d('Analytics event: $name ${parameters ?? ''}');
    } catch (e) {
      AppLogger.w('Analytics skipped ($name): $e');
    }
  }

  static Future<void> logCall(String categoryId, String area) => logEvent(
        'call_technician',
        parameters: {'category_id': categoryId, 'area': area},
      );

  static Future<void> logWhatsApp(String categoryId, String area) => logEvent(
        'whatsapp_technician',
        parameters: {'category_id': categoryId, 'area': area},
      );

  static Future<void> logShareTechnician(String categoryId, String area) =>
      logEvent(
        'share_technician',
        parameters: {'category_id': categoryId, 'area': area},
      );

  static Future<void> logCategorySelect(String categoryId) => logEvent(
        'select_category',
        parameters: {'category_id': categoryId},
      );

  static Future<void> logSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return Future.value();
    return logEvent('search_directory', parameters: {'search_term': trimmed});
  }

  static Future<void> logSubmitTechnician(String categoryId, String area) =>
      logEvent(
        'submit_technician',
        parameters: {'category_id': categoryId, 'area': area},
      );

  static Future<void> logLanguageToggle(bool isHindi) => logEvent(
        'toggle_language',
        parameters: {'language': isHindi ? 'hi' : 'en'},
      );
}
