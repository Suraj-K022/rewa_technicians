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
  static const String appVersion = '1.0.6';

  static const List<Map<String, String>> categories = [
    {'id': 'electrician', 'en': 'Electrician', 'hi': 'इलेक्ट्रीशियन'},
    {'id': 'plumber', 'en': 'Plumber', 'hi': 'प्लंबर'},
    {'id': 'ac_cooler', 'en': 'AC & Cooler', 'hi': 'एसी और कूलर'},
    {'id': 'carpenter', 'en': 'Carpenter', 'hi': 'बढ़ई (कारपेंटर)'},
    {'id': 'mechanic', 'en': 'Tractor & Auto Mechanic', 'hi': 'मैकेनिक'},
    {'id': 'water_tanker', 'en': 'Water Tanker', 'hi': 'वाटर टैंकर'},
    {'id': 'painter', 'en': 'Painter', 'hi': 'पेंटर'},
    {'id': 'mason', 'en': 'Mason & Construction', 'hi': 'राजमिस्त्री'},
    {'id': 'ro_purifier', 'en': 'RO & Water Purifier', 'hi': 'आरओ रिपेयर'},
    {
      'id': 'appliance_repair',
      'en': 'Fridge & Appliance',
      'hi': 'फ्रिज व मशीन रिपेयर',
    },
  ];

  static const List<String> localities = [
    'All Rewa',
    'Sirmaur Chauraha',
    'Civil Lines',
    'University Road',
    'Narendra Nagar',
    'Nehru Nagar',
    'Vindhya Nagar',
    'Sanjay Nagar',
    'Shanti Nagar',
    'Adarsh Nagar',
    'Boda Bag',
    'Ratahara',
    'Padra',
    'Bichhiya / Housing Board',
    'Kuthulia',
    'Fort Road / Purana Rewa',
    'Transport Nagar',
    'Chorhat / Gurh Road',
    'Huzur Rural',
    'Gurh',
    'Mangawan',
    'Sirmour',
    'Semaria',
    'Teonthar',
    'Raipur Karchuliyan',
    'Jawa',
  ];

  static String categoryLabel(String id, bool isHindi) {
    final match = categories.firstWhere(
      (c) => c['id'] == id,
      orElse: () => {'en': id, 'hi': id},
    );
    return isHindi ? match['hi']! : match['en']!;
  }
}
