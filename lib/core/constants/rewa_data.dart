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
  static const String appVersion = '1.0.8';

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

  static const Map<String, String> _localitiesHi = {
    'All Rewa': 'पूरा रीवा',
    'Sirmaur Chauraha': 'सिरमौर चौराहा',
    'Civil Lines': 'सिविल लाइंस',
    'University Road': 'यूनिवर्सिटी रोड',
    'Narendra Nagar': 'नरेन्द्र नगर',
    'Nehru Nagar': 'नेहरू नगर',
    'Vindhya Nagar': 'विंध्य नगर',
    'Sanjay Nagar': 'संजय नगर',
    'Shanti Nagar': 'शांति नगर',
    'Adarsh Nagar': 'आदर्श नगर',
    'Boda Bag': 'बोदा बाग',
    'Ratahara': 'रतहरा',
    'Padra': 'पड़रा',
    'Bichhiya / Housing Board': 'बिछिया / हाउसिंग बोर्ड',
    'Kuthulia': 'कुठुलिया',
    'Fort Road / Purana Rewa': 'फोर्ट रोड / पुराना रीवा',
    'Transport Nagar': 'ट्रांसपोर्ट नगर',
    'Chorhat / Gurh Road': 'चोरहट / गुढ़ रोड',
    'Huzur Rural': 'हुजूर ग्रामीण',
    'Gurh': 'गुढ़',
    'Mangawan': 'मनगवां',
    'Sirmour': 'सिरमौर',
    'Semaria': 'सेमरिया',
    'Teonthar': 'त्योंथर',
    'Raipur Karchuliyan': 'रायपुर कर्चुलियान',
    'Jawa': 'जवा',
  };

  static String categoryLabel(String id, bool isHindi) {
    final match = categories.firstWhere(
      (c) => c['id'] == id,
      orElse: () => {'en': id, 'hi': id},
    );
    return isHindi ? match['hi']! : match['en']!;
  }

  static String localityLabel(String area, bool isHindi) {
    if (!isHindi) return area;
    return _localitiesHi[area] ?? area;
  }
}
