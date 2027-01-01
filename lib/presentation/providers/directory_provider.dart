import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/app_analytics.dart';
import '../../core/utils/app_logger.dart';
import '../../data/models/technician.dart';
import '../../data/repositories/technician_repo.dart';

class DirectoryProvider extends ChangeNotifier {
  final TechnicianRepository _repo;
  final SharedPreferences _prefs;

  static const String _favKey = 'saved_favorite_tech_ids_v1';
  static const String _recentKey = 'recent_tech_ids_v1';

  List<Technician> _allTechnicians = [];
  Set<String> _favoriteIds = {};
  List<String> _recentIds = [];
  String _selectedLocality = 'All Rewa';
  String _selectedCategoryId = '';
  String _searchQuery = '';
  bool _verifiedOnly = false;
  bool _favoritesOnly = false;
  bool _isHindi = false;
  bool _isDarkMode = false;
  bool _isLoading = false;
  String? _errorMessage;

  DirectoryProvider({
    required TechnicianRepository repo,
    required SharedPreferences prefs,
  })  : _repo = repo,
        _prefs = prefs {
    _isHindi = _prefs.getBool('is_hindi_ui') ?? false;
    _isDarkMode = _prefs.getBool('is_dark_mode') ?? false;
    _favoriteIds = (_prefs.getStringList(_favKey) ?? []).toSet();
    _recentIds = List<String>.from(_prefs.getStringList(_recentKey) ?? []);
    loadTechnicians();
  }

  bool get isHindi => _isHindi;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedLocality => _selectedLocality;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get verifiedOnly => _verifiedOnly;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _favoriteIds.length;
  DateTime? get lastSyncTime => _repo.lastSyncTime;
  bool get isOfflineFallback => _repo.isUsingCachedFallback;

  List<Technician> get recentTechnicians {
    if (_recentIds.isEmpty || _allTechnicians.isEmpty) return [];
    final byId = {for (final t in _allTechnicians) t.id: t};
    return _recentIds.map((id) => byId[id]).whereType<Technician>().toList();
  }

  bool isFavorite(String techId) => _favoriteIds.contains(techId);

  bool _matchesSelectedLocality(Technician tech) {
    if (_selectedLocality == 'All Rewa') return true;
    final target = _selectedLocality.toLowerCase();
    if (tech.area.toLowerCase() == target) return true;
    return tech.serviceAreas.any(
      (a) => a.toLowerCase() == target || a.toLowerCase() == 'all rewa',
    );
  }

  int countForCategory(String categoryId) {
    return _allTechnicians
        .where((tech) => _matchesSelectedLocality(tech) && tech.categoryId == categoryId)
        .length;
  }

  List<Technician> get filteredTechnicians {
    return _allTechnicians.where((tech) {
      if (_favoritesOnly && !_favoriteIds.contains(tech.id)) return false;
      if (_verifiedOnly && !tech.isVerified) return false;

      final matchesLocality = _matchesSelectedLocality(tech);
      final matchesCategory = _selectedCategoryId.isEmpty ||
          tech.categoryId == _selectedCategoryId;

      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          tech.name.toLowerCase().contains(q) ||
          tech.area.toLowerCase().contains(q) ||
          tech.serviceAreas.any((a) => a.toLowerCase().contains(q)) ||
          tech.note.toLowerCase().contains(q) ||
          tech.searchKeywords.any((kw) => kw.toLowerCase().contains(q));

      return matchesLocality && matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> loadTechnicians({bool forceRefresh = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allTechnicians = await _repo.getTechnicians(forceRefresh: forceRefresh);
      AppLogger.d('DirectoryProvider loaded ${_allTechnicians.length} technicians');
    } catch (e, st) {
      AppLogger.e('DirectoryProvider failed to load technicians', e, st);
      _errorMessage = _isHindi
          ? 'इंटरनेट कनेक्शन जांचें और पुनः प्रयास करें।'
          : 'Unable to load directory. Check internet connection.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String techId) async {
    if (_favoriteIds.contains(techId)) {
      _favoriteIds.remove(techId);
    } else {
      _favoriteIds.add(techId);
    }
    await _prefs.setStringList(_favKey, _favoriteIds.toList());
    AppLogger.d('Toggled favorite $techId (total: ${_favoriteIds.length})');
    notifyListeners();
  }

  Future<void> markViewed(String techId) async {
    _recentIds.remove(techId);
    _recentIds.insert(0, techId);
    if (_recentIds.length > 5) {
      _recentIds = _recentIds.sublist(0, 5);
    }
    await _prefs.setStringList(_recentKey, _recentIds);
    notifyListeners();
  }

  void setLocality(String locality) {
    _selectedLocality = locality;
    notifyListeners();
  }

  void setCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleVerifiedOnly() {
    _verifiedOnly = !_verifiedOnly;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    _favoritesOnly = value;
    notifyListeners();
  }

  void resetFilters({bool favoritesOnly = false}) {
    _selectedCategoryId = '';
    _searchQuery = '';
    _verifiedOnly = false;
    _favoritesOnly = favoritesOnly;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _isHindi = !_isHindi;
    await _prefs.setBool('is_hindi_ui', _isHindi);
    AppLogger.d('Switched language to ${_isHindi ? "Hindi" : "English"}');
    AppAnalytics.logLanguageToggle(_isHindi);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _prefs.setBool('is_dark_mode', _isDarkMode);
    AppLogger.d('Switched theme to ${_isDarkMode ? "Dark" : "Light"}');
    notifyListeners();
  }
}
