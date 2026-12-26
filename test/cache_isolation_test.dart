import 'dart:io';

import 'package:diet_log/data/local/hive_boxes.dart';
import 'package:diet_log/data/models/nutrition_log.dart';
import 'package:diet_log/data/models/user_profile.dart';
import 'package:diet_log/data/repositories/local_cache_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

NutritionLog meal(String id) => NutritionLog(
  logId: 'meal-$id',
  userId: id,
  foodName: 'Rice',
  calories: 210,
  proteinG: 4,
  carbsG: 45,
  fatsG: 1,
  loggedAt: DateTime.utc(2026),
);

void main() {
  test('Changing accounts isolates meals, counts, profiles and deletions', () async {
    final dir = await Directory.systemTemp.createTemp('dietlog-test-');
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    Hive.init(dir.path);
    Hive.registerAdapter(NutritionLogAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    await Hive.openBox<NutritionLog>(HiveBoxes.nutritionLogs);
    await Hive.openBox<UserProfile>(HiveBoxes.userProfile);
    String? active = 'one';
    final cache = LocalCacheRepository(activeUser: () => active);
    await cache.cacheNutritionLogs([meal('one')]);
    await cache.cacheUserProfile(UserProfile(
      id: 'one', fullName: 'Example One', email: 'one@example.invalid',
    ));
    expect(cache.getCachedProfile()?.id, 'one');
    active = 'two';
    expect(cache.getCachedProfile(), isNull);
    expect(cache.getCachedLogs(), isEmpty);
    await expectLater(cache.cacheNutritionLogs([meal('one')]), throwsStateError);
    await cache.cacheNutritionLogs([meal('two')]);
    expect(cache.cachedLogCount, 1);
    expect(cache.getCachedLogs().single.userId, 'two');
    await cache.removeCachedLog('meal-one');
    active = null;
    expect(cache.getCachedLogs(), isEmpty);
    expect(cache.getCachedProfile(), isNull);
    active = 'one';
    expect(cache.getCachedLogs().single.logId, 'meal-one');
    await cache.removeCachedLog('meal-one');
    expect(cache.getCachedLogs(), isEmpty);
  });
}
