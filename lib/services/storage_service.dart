import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Storage Service - Handles all local storage operations
class StorageService {
  static SharedPreferences? _prefs;

  // Storage keys
  static const String _keyUser = 'user';
  static const String _keyToken = 'auth_token';
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyPhoneNumber = 'phoneNumber';
  static const String _keyUserName = 'userName';
  static const String _keySavedPlaces = 'saved_places';
  static const String _keySavedRoutes = 'saved_routes';
  static const String _keySavedPassengers = 'saved_passengers';
  static const String _keyPaymentMethods = 'payment_methods';
  static const String _keyWalletBalance = 'wallet_balance';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyLanguage = 'language';
  static const String _keyNotificationsEnabled = 'notifications_enabled';
  static const String _keyRecentSearches = 'recent_searches';
  static const String _keyFcmToken = 'fcm_token';

  /// Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get SharedPreferences instance
  static Future<SharedPreferences> get _instance async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ===== GENERIC OPERATIONS =====

  /// Save string value
  static Future<bool> saveString(String key, String value) async {
    final prefs = await _instance;
    return prefs.setString(key, value);
  }

  /// Get string value
  static Future<String?> getString(String key) async {
    final prefs = await _instance;
    return prefs.getString(key);
  }

  /// Save int value
  static Future<bool> saveInt(String key, int value) async {
    final prefs = await _instance;
    return prefs.setInt(key, value);
  }

  /// Get int value
  static Future<int?> getInt(String key) async {
    final prefs = await _instance;
    return prefs.getInt(key);
  }

  /// Save double value
  static Future<bool> saveDouble(String key, double value) async {
    final prefs = await _instance;
    return prefs.setDouble(key, value);
  }

  /// Get double value
  static Future<double?> getDouble(String key) async {
    final prefs = await _instance;
    return prefs.getDouble(key);
  }

  /// Save bool value
  static Future<bool> saveBool(String key, bool value) async {
    final prefs = await _instance;
    return prefs.setBool(key, value);
  }

  /// Get bool value
  static Future<bool?> getBool(String key) async {
    final prefs = await _instance;
    return prefs.getBool(key);
  }

  /// Save JSON object
  static Future<bool> saveJson(String key, Map<String, dynamic> json) async {
    return saveString(key, jsonEncode(json));
  }

  /// Get JSON object
  static Future<Map<String, dynamic>?> getJson(String key) async {
    final jsonString = await getString(key);
    if (jsonString == null) return null;
    try {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Save JSON list
  static Future<bool> saveJsonList(String key, List<Map<String, dynamic>> list) async {
    return saveString(key, jsonEncode(list));
  }

  /// Get JSON list
  static Future<List<Map<String, dynamic>>?> getJsonList(String key) async {
    final jsonString = await getString(key);
    if (jsonString == null) return null;
    try {
      final decoded = jsonDecode(jsonString) as List;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      return null;
    }
  }

  /// Delete value
  static Future<bool> delete(String key) async {
    final prefs = await _instance;
    return prefs.remove(key);
  }

  /// Clear all data
  static Future<bool> clearAll() async {
    final prefs = await _instance;
    return prefs.clear();
  }

  /// Check if key exists
  static Future<bool> containsKey(String key) async {
    final prefs = await _instance;
    return prefs.containsKey(key);
  }

  // ===== USER OPERATIONS =====

  /// Save user
  static Future<bool> saveUser(UserModel user) async {
    return saveJson(_keyUser, user.toJson());
  }

  /// Get user
  static Future<UserModel?> getUser() async {
    final json = await getJson(_keyUser);
    if (json == null) return null;
    return UserModel.fromJson(json);
  }

  /// Delete user
  static Future<bool> deleteUser() async {
    return delete(_keyUser);
  }

  // ===== AUTH OPERATIONS =====

  /// Save login state
  static Future<void> saveLoginState({
    required String phoneNumber,
    String? userName,
    String? token,
  }) async {
    await saveBool(_keyIsLoggedIn, true);
    await saveString(_keyPhoneNumber, phoneNumber);
    if (userName != null) {
      await saveString(_keyUserName, userName);
    }
    if (token != null) {
      await saveString(_keyToken, token);
    }
  }

  /// Check if logged in
  static Future<bool> isLoggedIn() async {
    return await getBool(_keyIsLoggedIn) ?? false;
  }

  /// Get saved phone number
  static Future<String?> getPhoneNumber() async {
    return getString(_keyPhoneNumber);
  }

  /// Get saved user name
  static Future<String?> getUserName() async {
    return getString(_keyUserName);
  }

  /// Get auth token
  static Future<String?> getAuthToken() async {
    return getString(_keyToken);
  }

  /// Clear login state (logout)
  static Future<void> logout() async {
    await delete(_keyIsLoggedIn);
    await delete(_keyPhoneNumber);
    await delete(_keyUserName);
    await delete(_keyToken);
    await delete(_keyUser);
  }

  // ===== SAVED PLACES =====

  /// Save places
  static Future<bool> savePlaces(List<LocationModel> places) async {
    final jsonList = places.map((p) => p.toJson()).toList();
    return saveString(_keySavedPlaces, jsonEncode(jsonList));
  }

  /// Get saved places
  static Future<List<LocationModel>> getSavedPlaces() async {
    final jsonString = await getString(_keySavedPlaces);
    if (jsonString == null) return [];
    try {
      final List decoded = jsonDecode(jsonString);
      return decoded.map((json) => LocationModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Add saved place
  static Future<bool> addSavedPlace(LocationModel place) async {
    final places = await getSavedPlaces();
    // Check if already exists
    if (places.any((p) => p.placeId == place.placeId)) {
      return false;
    }
    places.insert(0, place);
    return savePlaces(places);
  }

  /// Remove saved place
  static Future<bool> removeSavedPlace(String placeId) async {
    final places = await getSavedPlaces();
    places.removeWhere((p) => p.placeId == placeId);
    return savePlaces(places);
  }

  // ===== SAVED ROUTES =====

  /// Save routes
  static Future<bool> saveRoutes(List<SavedRouteModel> routes) async {
    final jsonList = routes.map((r) => r.toJson()).toList();
    return saveString(_keySavedRoutes, jsonEncode(jsonList));
  }

  /// Get saved routes
  static Future<List<SavedRouteModel>> getSavedRoutes() async {
    final jsonString = await getString(_keySavedRoutes);
    if (jsonString == null) return [];
    try {
      final List decoded = jsonDecode(jsonString);
      return decoded.map((json) => SavedRouteModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Add saved route
  static Future<bool> addSavedRoute(SavedRouteModel route) async {
    final routes = await getSavedRoutes();
    routes.insert(0, route);
    // Keep only last 20 routes
    if (routes.length > 20) {
      routes.removeRange(20, routes.length);
    }
    return saveRoutes(routes);
  }

  /// Remove saved route
  static Future<bool> removeSavedRoute(int index) async {
    final routes = await getSavedRoutes();
    if (index >= 0 && index < routes.length) {
      routes.removeAt(index);
      return saveRoutes(routes);
    }
    return false;
  }

  // ===== SAVED PASSENGERS =====

  /// Save passengers
  static Future<bool> savePassengers(List<Map<String, String>> passengers) async {
    return saveString(_keySavedPassengers, jsonEncode(passengers));
  }

  /// Get saved passengers
  static Future<List<Map<String, String>>> getSavedPassengers() async {
    final jsonString = await getString(_keySavedPassengers);
    if (jsonString == null) return [];
    try {
      final List decoded = jsonDecode(jsonString);
      return decoded.map((item) => Map<String, String>.from(item)).toList();
    } catch (e) {
      return [];
    }
  }

  // ===== WALLET =====

  /// Save wallet balance
  static Future<bool> saveWalletBalance(double balance) async {
    return saveDouble(_keyWalletBalance, balance);
  }

  /// Get wallet balance
  static Future<double> getWalletBalance() async {
    return await getDouble(_keyWalletBalance) ?? 0;
  }

  // ===== SETTINGS =====

  /// Save theme mode (0: system, 1: light, 2: dark)
  static Future<bool> saveThemeMode(int mode) async {
    return saveInt(_keyThemeMode, mode);
  }

  /// Get theme mode
  static Future<int> getThemeMode() async {
    return await getInt(_keyThemeMode) ?? 0;
  }

  /// Save language
  static Future<bool> saveLanguage(String language) async {
    return saveString(_keyLanguage, language);
  }

  /// Get language
  static Future<String> getLanguage() async {
    return await getString(_keyLanguage) ?? 'en';
  }

  /// Save notifications enabled
  static Future<bool> saveNotificationsEnabled(bool enabled) async {
    return saveBool(_keyNotificationsEnabled, enabled);
  }

  /// Get notifications enabled
  static Future<bool> getNotificationsEnabled() async {
    return await getBool(_keyNotificationsEnabled) ?? true;
  }

  // ===== RECENT SEARCHES =====

  /// Save recent searches
  static Future<bool> saveRecentSearches(List<String> searches) async {
    final prefs = await _instance;
    return prefs.setStringList(_keyRecentSearches, searches);
  }

  /// Get recent searches
  static Future<List<String>> getRecentSearches() async {
    final prefs = await _instance;
    return prefs.getStringList(_keyRecentSearches) ?? [];
  }

  /// Add recent search
  static Future<bool> addRecentSearch(String search) async {
    final searches = await getRecentSearches();
    searches.remove(search); // Remove if exists
    searches.insert(0, search);
    // Keep only last 10
    if (searches.length > 10) {
      searches.removeRange(10, searches.length);
    }
    return saveRecentSearches(searches);
  }

  /// Clear recent searches
  static Future<bool> clearRecentSearches() async {
    return delete(_keyRecentSearches);
  }

  // ===== FCM TOKEN =====

  /// Save FCM token
  static Future<bool> saveFcmToken(String token) async {
    return saveString(_keyFcmToken, token);
  }

  /// Get FCM token
  static Future<String?> getFcmToken() async {
    return getString(_keyFcmToken);
  }
}

