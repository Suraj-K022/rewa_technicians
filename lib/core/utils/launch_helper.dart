import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/technician.dart';
import '../constants/rewa_data.dart';
import 'app_logger.dart';

class LaunchHelper {
  static Future<void> callNumber(String phone) async {
    final clean = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri(scheme: 'tel', path: clean);
    AppLogger.d('Launching dialer for $clean');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      AppLogger.w('Could not launch dialer for $clean');
    }
  }

  static Future<void> openWhatsApp(String phone, {String message = ''}) async {
    final clean = phone.replaceAll(RegExp(r'\D'), '');
    final fullPhone = clean.length == 10 ? '91$clean' : clean;
    final uri = Uri.parse(
      'https://wa.me/$fullPhone?text=${Uri.encodeComponent(message)}',
    );
    AppLogger.d('Launching WhatsApp for $fullPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppLogger.w('Could not launch WhatsApp for $fullPhone');
    }
  }

  static Future<void> shareTechnician(Technician tech, bool isHindi) async {
    final skill = RewaData.categoryLabel(tech.categoryId, isHindi);
    final text = isHindi
        ? '${tech.name} ($skill - ${tech.area}, रीवा)\nमोबाइल: ${tech.phone}\n\nरीवा मिस्त्री ऐप से साझा किया गया: ${RewaData.playStoreUrl}'
        : '${tech.name} ($skill - ${tech.area}, Rewa)\nPhone: ${tech.phone}\n\nShared via Rewa Technicians App: ${RewaData.playStoreUrl}';
    await Share.share(text);
  }

  static Future<void> shareApp(bool isHindi) async {
    final text = isHindi
        ? 'रीवा में इलेक्ट्रीशियन, प्लंबर, एसी और मैकेनिक के नंबर तुरंत पाएं: ${RewaData.playStoreUrl}'
        : 'Find trusted Electricians, Plumbers, AC & Mechanics in Rewa: ${RewaData.playStoreUrl}';
    await Share.share(text);
  }

  static Future<void> registerViaWhatsApp() async {
    const template =
        'Namaste! Mujhe Rewa Technician App me apna naam jodna hai:\n'
        'Naam: \n'
        'Kaam (Electrician/Plumber/etc.): \n'
        'Area (Rewa): \n'
        'Mobile No.: ';
    await openWhatsApp(RewaData.adminWhatsApp, message: template);
  }
}
