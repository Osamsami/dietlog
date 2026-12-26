import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/utils/ownership.dart';

import 'package:hive_flutter/hive_flutter.dart';

import '../../core/utils/logger.dart';
import '../local/hive_boxes.dart';
import '../models/nutrition_log.dart';
import '../models/user_profile.dart';

final _log = AppLogger('LocalCacheRepository');

/// Repository for managing Hive local cache operations.
///
/// Provides a clean API for caching and retrieving data from Hive boxes.
/// Used as a fallback data source when Supabase is unreachable and for
/// instant UI rendering before network responses arrive.
class LocalCacheRepository {
  final String? Function() _activeUser;

  LocalCacheRepository({String? Function()? activeUser})
    : _activeUser = activeUser ?? (() => Supabase.instance.client.auth.currentUser?.id);

  // ── Nutrition Logs ──────────────────────────────────────────────────────

  /// Cache a list of nutrition logs to Hive.
  Future<void> cacheNutritionLogs(List<NutritionLog> logs) async {
    final box = Hive.box<NutritionLog>(HiveBoxes.nutritionLogs);

    for (final log in logs) {
      if (!ownsRecord(_activeUser(), log.userId)) {
        throw StateError('Invalid meal owner');
      }
      await box.put(log.logId, log);
    }

    _log.debug('Cached');
  }

  /// Retrieve the active user's cached nutrition logs.
  List<NutritionLog> getCachedLogs() {
    final box = Hive.box<NutritionLog>(HiveBoxes.nutritionLogs);
    final owner = _activeUser();
    final logs = box.values.where((l) => ownsRecord(owner, l.userId)).toList();

    // Sort by loggedAt descending (most recent first)
    logs.sort((a, b) => b.loggedAt.compareTo(a.loggedAt));

    _log.debug('Retrieved');
    return logs;
  }

  /// Remove a single cached log by ID.
  Future<void> removeCachedLog(String logId) async {
    final box = Hive.box<NutritionLog>(HiveBoxes.nutritionLogs);
    final owner = _activeUser();
    if (ownsRecord(owner, box.get(logId)?.userId)) await box.delete(logId);
    _log.debug('Removed cached log');
  }

  /// Get the count of cached logs.
  int get cachedLogCount =>
      getCachedLogs().length;

  // ── User Profile ────────────────────────────────────────────────────────

  /// Cache the current user's profile.
  Future<void> cacheUserProfile(UserProfile profile) async {
    final box = Hive.box<UserProfile>(HiveBoxes.userProfile);
    if (!ownsRecord(_activeUser(), profile.id)) {
      throw StateError('Invalid profile owner');
    }
    await box.put('current', profile);
    _log.debug('User profile cached');
  }

  /// Retrieve the cached user profile, or `null` if not cached.
  UserProfile? getCachedProfile() {
    final box = Hive.box<UserProfile>(HiveBoxes.userProfile);
    final profile = box.get('current');
    final owner = _activeUser();
    if (!ownsRecord(owner, profile?.id)) return null;
    _log.debug(
      profile != null
          ? 'Cached profile found'
          : 'No cached profile found',
    );
    return profile;
  }

  // ── App Settings ────────────────────────────────────────────────────────

  /// Save a setting value to the app settings box.
  Future<void> saveSetting(String key, dynamic value) async {
    final box = Hive.box(HiveBoxes.appSettings);
    await box.put(key, value);
    _log.debug('Setting saved');
  }

  /// Read a setting value from the app settings box.
  T? getSetting<T>(String key, {T? defaultValue}) {
    final box = Hive.box(HiveBoxes.appSettings);
    return box.get(key, defaultValue: defaultValue) as T?;
  }

  // ── Cache Management ────────────────────────────────────────────────────

  /// Clear all cached data across all Hive boxes.
  Future<void> clearAllCache() async {
    await Hive.box<NutritionLog>(HiveBoxes.nutritionLogs).clear();
    await Hive.box<UserProfile>(HiveBoxes.userProfile).clear();
    await Hive.box(HiveBoxes.appSettings).clear();
    _log.info('All local caches cleared');
  }

  /// Clear only the nutrition logs cache.
  Future<void> clearLogsCache() async {
    await Hive.box<NutritionLog>(HiveBoxes.nutritionLogs).clear();
    _log.debug('Nutrition logs cache cleared');
  }

  /// Get total cache size info (number of entries per box).
  Map<String, int> get cacheStats => {
    'nutritionLogs': getCachedLogs().length,
    'userProfile': getCachedProfile() == null ? 0 : 1,
    'appSettings': Hive.box(HiveBoxes.appSettings).length,
  };
}
