class RewaData {
  // Replace with your admin WhatsApp number (with 91 country code, no +)
  static const String adminWhatsApp = '919109895293';
  static const String privacyPolicyUrl =
      'https://suraj-k022.github.io/rewa_technicians/privacy_policy.html';
  static const String termsUrl =
      'https://suraj-k022.github.io/rewa_technicians/terms_and_conditions.html';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.rewa.technicians';
  static const String releasesUrl =
      'https://github.com/Suraj-K022/rewa_technicians/releases/latest';
  static const String appVersion = '1.0.2';

  static const List<Map<String, String>> categories = [
    {'id': 'electrician', 'en': 'Electrician', 'hi': 'इलेक्ट्रीशियन'},
    {'id': 'plumber', 'en': 'Plumber', 'hi': 'प्लंबर'},
    {'id': 'ac_cooler', 'en': 'AC & Cooler', 'hi': 'एसी और कूलर'},
    {'id': 'carpenter', 'en': 'Carpenter', 'hi': 'बढ़ई (कारपेंटर)'},
    {'id': 'mechanic', 'en': 'Tractor & Auto Mechanic', 'hi': 'मैकेनिक'},
    {'id': 'water_tanker', 'en': 'Water Tanker', 'hi': 'वाटर टैंकर'},
  ];

  static const List<String> localities = [
    'All Rewa',
    'Sirmaur Chauraha',
    'Civil Lines',
    'University Road',
    'Narendra Nagar',
    'Ratahara',
    'Boda Bag',
    'Padra',
    'Chorhat / Gurh Road',
    'Huzur Rural',
  ];

  static String categoryLabel(String id, bool isHindi) {
    final match = categories.firstWhere(
      (c) => c['id'] == id,
      orElse: () => {'en': id, 'hi': id},
    );
    return isHindi ? match['hi']! : match['en']!;
  }
}
