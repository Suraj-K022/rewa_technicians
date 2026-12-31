import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/app_logger.dart';
import '../models/technician.dart';
import '../models/submission.dart';

class TechnicianRepository {
  final FirebaseFirestore _firestore;
  final SharedPreferences _prefs;

  static const String _cacheKey = 'cached_rewa_technicians_v2';
  static const String _cacheTimeKey = 'cached_rewa_technicians_ts_v2';
  static const String _subCountKey = 'daily_sub_count_';
  static const Duration _cacheTtl = Duration(hours: 24);

  bool _lastFetchUsedCacheFallback = false;

  bool get isUsingCachedFallback => _lastFetchUsedCacheFallback;

  DateTime? get lastSyncTime {
    final ms = _prefs.getInt(_cacheTimeKey);
    if (ms == null || ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  TechnicianRepository({
    FirebaseFirestore? firestore,
    required SharedPreferences prefs,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _prefs = prefs;

  Future<List<Technician>> getTechnicians({bool forceRefresh = false}) async {
    final cachedList = _readFromCache();
    final lastFetchMs = _prefs.getInt(_cacheTimeKey) ?? 0;
    final isCacheFresh = DateTime.now()
            .difference(DateTime.fromMillisecondsSinceEpoch(lastFetchMs)) <
        _cacheTtl;

    if (!forceRefresh && cachedList.isNotEmpty && isCacheFresh) {
      _lastFetchUsedCacheFallback = false;
      AppLogger.d('Returning ${cachedList.length} technicians from 24h cache');
      return cachedList;
    }

    try {
      AppLogger.i('Fetching technicians from Firestore (forceRefresh: $forceRefresh)');
      final snapshot = await _firestore
          .collection('technicians')
          .where('isActive', isEqualTo: true)
          .get()
          .timeout(const Duration(seconds: 8));

      final freshList = snapshot.docs.map((doc) {
        final data = doc.data();
        return Technician.fromJson({...data, 'id': doc.id});
      }).toList();

      freshList.sort((a, b) {
        if (a.isVerified != b.isVerified) return a.isVerified ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

      await _saveToCache(freshList);
      _lastFetchUsedCacheFallback = false;
      AppLogger.i('Fetched and cached ${freshList.length} technicians from Firestore');
      return freshList;
    } catch (e, st) {
      AppLogger.e('Failed to fetch technicians from Firestore', e, st);
      if (cachedList.isNotEmpty) {
        _lastFetchUsedCacheFallback = true;
        AppLogger.w('Falling back to ${cachedList.length} cached technicians');
        return cachedList;
      }
      _lastFetchUsedCacheFallback = false;
      rethrow;
    }
  }

  Future<void> submitTechnician(TechnicianSubmission submission) async {
    final todayKey = '$_subCountKey${_todayDateString()}';
    final count = _prefs.getInt(todayKey) ?? 0;

    if (!kDebugMode && count >= 2) {
      AppLogger.w('Daily submission limit reached ($count/2) for $todayKey');
      throw Exception('Daily limit reached. Please try again tomorrow.');
    }

    final payload = submission.toJson()
      ..['submittedAt'] = FieldValue.serverTimestamp();

    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        payload['fcmToken'] = token;
      }
    } catch (_) {
      // Optional token for approval notification; never block submission
    }

    await _firestore
        .collection('submissions')
        .add(payload)
        .timeout(const Duration(seconds: 10));

    await _prefs.setInt(todayKey, count + 1);
    AppLogger.i('Submitted technician ${submission.name} (${submission.categoryId})');
  }

  Future<void> reportListing({
    required String technicianId,
    required String technicianName,
    required String reason,
  }) async {
    await _firestore.collection('reports').add({
      'technicianId': technicianId,
      'technicianName': technicianName,
      'reason': reason,
      'reportedAt': FieldValue.serverTimestamp(),
    }).timeout(const Duration(seconds: 8));
    AppLogger.w('Reported listing $technicianId ($technicianName): $reason');
  }

  List<Technician> _readFromCache() {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Technician.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveToCache(List<Technician> list) async {
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await _prefs.setString(_cacheKey, encoded);
    await _prefs.setInt(_cacheTimeKey, DateTime.now().millisecondsSinceEpoch);
  }

  String _todayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}
