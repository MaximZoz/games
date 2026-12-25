import 'dart:convert';
import 'dart:typed_data';

import 'package:multigames_client/achievements/achievements_repository.dart';
import 'package:multigames_client/profile/profile_photos.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/pets/pets_repository.dart';
import 'package:multigames_client/season/season_models.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Дисковый + memory-снимок данных для офлайна.
///
/// Memory нужен на ту же сессию: при переключении офлайн FutureProvider
/// пересобирается и без last-known каталог на миг/насовсем становится пустым,
/// если диск ещё не успел записаться или localStorage недоступен.
class OfflineDiskCache {
  OfflineDiskCache._();

  static final Map<String, List<ShopItem>> _memShop = {};
  static final Map<String, List<InventoryItem>> _memInventory = {};
  static final Map<String, InventoryCapabilities> _memCapabilities = {};
  static final Map<String, UserGameSettings> _memGameSettings = {};
  static final Map<String, List<AchievementItem>> _memAchievements = {};
  static final Map<String, List<AchievementItem>> _memTasks = {};
  static final Map<String, CollectionIncomeInfo> _memCollectionIncome = {};
  static final Map<String, DailyRewardStatus> _memDailyReward = {};
  static final Map<String, PetSnapshot> _memPet = {};
  static final Map<String, PetPublicSnapshot> _memPeerPet = {};
  static final Map<String, SeasonState> _memSeason = {};
  static final Map<String, GameStats> _memGameStats = {};
  static final Map<String, GameStats> _memPeerGameStats = {};
  static final Map<String, HeadToHead> _memPeerHeadToHead = {};
  static final Map<String, List<InventoryItem>> _memPeerShowcase = {};
  static final Map<String, List<ProfilePhotoMeta>> _memPeerPhotos = {};
  static final Map<String, Uint8List> _memProfilePhotoBytes = {};

  static String _k(String userId, String name) =>
      'offline_cache_${userId}_$name';

  static String _settingsCacheKey(String userId, String gameType) {
    final gt = gameType.trim().isEmpty ? 'tictactoe' : gameType.trim();
    return '${userId}__$gt';
  }

  static Future<void> saveShop(String userId, List<ShopItem> items) async {
    // Не затираем хороший кэш пустым ответом API.
    if (items.isEmpty && (_memShop[userId]?.isNotEmpty ?? false)) return;
    _memShop[userId] = List<ShopItem>.from(items);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'shop'),
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  static Future<List<ShopItem>?> loadShop(String userId) async {
    final mem = _memShop[userId];
    if (mem != null && mem.isNotEmpty) return List<ShopItem>.from(mem);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'shop'));
      if (raw == null || raw.isEmpty) return mem;
      final list = jsonDecode(raw);
      if (list is! List) return mem;
      final loaded = list
          .whereType<Map>()
          .map((e) => ShopItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loaded.isNotEmpty) _memShop[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<void> saveInventory(
    String userId,
    List<InventoryItem> items,
  ) async {
    _memInventory[userId] = List<InventoryItem>.from(items);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'inventory'),
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  static Future<List<InventoryItem>?> loadInventory(String userId) async {
    final mem = _memInventory[userId];
    if (mem != null && mem.isNotEmpty) {
      return List<InventoryItem>.from(mem);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'inventory'));
      if (raw == null || raw.isEmpty) return mem;
      final list = jsonDecode(raw);
      if (list is! List) return mem;
      final loaded = list
          .whereType<Map>()
          .map((e) => InventoryItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loaded.isNotEmpty) _memInventory[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<void> saveCapabilities(
    String userId,
    InventoryCapabilities caps,
  ) async {
    _memCapabilities[userId] = caps;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'capabilities'),
        jsonEncode(caps.toJson()),
      );
    } catch (_) {}
  }

  static Future<InventoryCapabilities?> loadCapabilities(String userId) async {
    final mem = _memCapabilities[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'capabilities'));
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final loaded =
          InventoryCapabilities.fromJson(Map<String, dynamic>.from(map));
      _memCapabilities[userId] = loaded;
      return loaded;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveGameSettings(
    String userId,
    UserGameSettings settings, {
    String? gameType,
  }) async {
    final gt = (gameType ?? settings.gameType).trim().isEmpty
        ? 'tictactoe'
        : (gameType ?? settings.gameType).trim();
    final key = _settingsCacheKey(userId, gt);
    _memGameSettings[key] = settings;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'game_settings_$gt'),
        jsonEncode(settings.toJson()),
      );
      // Legacy-ключ: для tictactoe пишем и старый слот (миграция кэша).
      if (gt == 'tictactoe') {
        await prefs.setString(
          _k(userId, 'game_settings'),
          jsonEncode(settings.toJson()),
        );
      }
    } catch (_) {}
  }

  static Future<UserGameSettings?> loadGameSettings(
    String userId, {
    String gameType = 'tictactoe',
  }) async {
    final gt = gameType.trim().isEmpty ? 'tictactoe' : gameType.trim();
    final key = _settingsCacheKey(userId, gt);
    final mem = _memGameSettings[key];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      var raw = prefs.getString(_k(userId, 'game_settings_$gt'));
      // Fallback на старый единый ключ только для крестиков.
      if ((raw == null || raw.isEmpty) && gt == 'tictactoe') {
        raw = prefs.getString(_k(userId, 'game_settings'));
      }
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final loaded = UserGameSettings.fromJson(Map<String, dynamic>.from(map));
      _memGameSettings[key] = loaded;
      return loaded;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveAchievements(
    String userId,
    List<AchievementItem> items,
  ) async {
    final frames = filterAchievementItems(items);
    _memAchievements[userId] = List<AchievementItem>.from(frames);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'achievements'),
        jsonEncode(frames.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  static List<AchievementItem>? _decodeRewardList(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final list = jsonDecode(raw);
    if (list is! List) return null;
    return list
        .whereType<Map>()
        .map((e) => AchievementItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<List<AchievementItem>?> loadAchievements(String userId) async {
    final mem = _memAchievements[userId];
    if (mem != null && mem.isNotEmpty) {
      return filterAchievementItems(mem);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final loaded =
          _decodeRewardList(prefs.getString(_k(userId, 'achievements')));
      if (loaded == null) {
        return mem == null ? null : filterAchievementItems(mem);
      }
      final frames = filterAchievementItems(loaded);
      if (frames.isNotEmpty) _memAchievements[userId] = frames;
      return frames;
    } catch (_) {
      return mem == null ? null : filterAchievementItems(mem);
    }
  }

  static Future<void> saveTasks(
    String userId,
    List<AchievementItem> items,
  ) async {
    final tasks = filterTaskItems(items);
    _memTasks[userId] = List<AchievementItem>.from(tasks);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'tasks'),
        jsonEncode(tasks.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  static Future<List<AchievementItem>?> loadTasks(String userId) async {
    final mem = _memTasks[userId];
    if (mem != null && mem.isNotEmpty) {
      return filterTaskItems(mem);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final loaded = _decodeRewardList(prefs.getString(_k(userId, 'tasks')));
      if (loaded != null) {
        final tasks = filterTaskItems(loaded);
        if (tasks.isNotEmpty) _memTasks[userId] = tasks;
        return tasks;
      }
      // Старый кэш держал задания вместе с достижениями.
      final legacy =
          _decodeRewardList(prefs.getString(_k(userId, 'achievements')));
      if (legacy == null) return mem;
      final extracted = filterTaskItems(legacy);
      if (extracted.isNotEmpty) _memTasks[userId] = extracted;
      return extracted.isEmpty ? mem : extracted;
    } catch (_) {
      return mem == null ? null : filterTaskItems(mem);
    }
  }

  static Future<void> saveCollectionIncome(
    String userId,
    CollectionIncomeInfo info,
  ) async {
    _memCollectionIncome[userId] = info;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'collection_income'),
        jsonEncode(info.toJson()),
      );
    } catch (_) {}
  }

  static Future<CollectionIncomeInfo?> loadCollectionIncome(
    String userId,
  ) async {
    final mem = _memCollectionIncome[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'collection_income'));
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final loaded =
          CollectionIncomeInfo.fromJson(Map<String, dynamic>.from(map));
      _memCollectionIncome[userId] = loaded;
      return loaded;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveDailyReward(
    String userId,
    DailyRewardStatus status,
  ) async {
    _memDailyReward[userId] = status;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'daily_reward'),
        jsonEncode(status.toJson()),
      );
    } catch (_) {}
  }

  static Future<DailyRewardStatus?> loadDailyReward(String userId) async {
    final mem = _memDailyReward[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'daily_reward'));
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final loaded = DailyRewardStatus.fromJson(Map<String, dynamic>.from(map));
      _memDailyReward[userId] = loaded;
      return loaded;
    } catch (_) {
      return null;
    }
  }

  static Future<void> savePet(String userId, PetSnapshot pet) async {
    if (userId.trim().isEmpty) return;
    _memPet[userId] = pet;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_k(userId, 'pet'), jsonEncode(pet.toJson()));
    } catch (_) {}
  }

  static Future<PetSnapshot?> loadPet(String userId) async {
    final mem = _memPet[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'pet'));
      if (raw == null || raw.isEmpty) return mem;
      final map = jsonDecode(raw);
      if (map is! Map) return mem;
      final loaded = PetSnapshot.fromJson(Map<String, dynamic>.from(map));
      _memPet[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<void> savePeerPet(String userId, PetPublicSnapshot pet) async {
    if (userId.trim().isEmpty) return;
    _memPeerPet[userId] = pet;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_k(userId, 'peer_pet'), jsonEncode(pet.toJson()));
    } catch (_) {}
  }

  static Future<PetPublicSnapshot?> loadPeerPet(String userId) async {
    final mem = _memPeerPet[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'peer_pet'));
      if (raw == null || raw.isEmpty) return mem;
      final map = jsonDecode(raw);
      if (map is! Map) return mem;
      final loaded =
          PetPublicSnapshot.fromJson(Map<String, dynamic>.from(map));
      _memPeerPet[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<void> saveSeasonProgress(
    String userId,
    SeasonState state,
  ) async {
    _memSeason[userId] = state;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'season_progress'),
        jsonEncode(state.toJson()),
      );
    } catch (_) {}
  }

  static Future<void> saveGameStats(String userId, GameStats stats) async {
    if (userId.trim().isEmpty) return;
    _memGameStats[userId] = stats;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'game_stats'),
        jsonEncode(OfflineDiskCache._statsJson(stats)),
      );
    } catch (_) {}
  }

  static Future<GameStats?> loadGameStats(String userId) async {
    final mem = _memGameStats[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'game_stats'));
      if (raw == null || raw.isEmpty) return mem;
      final map = jsonDecode(raw);
      if (map is! Map) return mem;
      final loaded = GameStats.fromJson(Map<String, dynamic>.from(map));
      _memGameStats[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<void> savePeerGameStats(String userId, GameStats stats) async {
    if (userId.trim().isEmpty) return;
    _memPeerGameStats[userId] = stats;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'peer_game_stats'),
        jsonEncode(OfflineDiskCache._statsJson(stats)),
      );
    } catch (_) {}
  }

  static Future<GameStats?> loadPeerGameStats(String userId) async {
    final mem = _memPeerGameStats[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'peer_game_stats'));
      if (raw == null || raw.isEmpty) return mem;
      final map = jsonDecode(raw);
      if (map is! Map) return mem;
      final loaded = GameStats.fromJson(Map<String, dynamic>.from(map));
      _memPeerGameStats[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<void> savePeerHeadToHead(String userId, HeadToHead h2h) async {
    if (userId.trim().isEmpty) return;
    _memPeerHeadToHead[userId] = h2h;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'peer_h2h'),
        jsonEncode(OfflineDiskCache._h2hJson(h2h)),
      );
    } catch (_) {}
  }

  static Future<HeadToHead?> loadPeerHeadToHead(String userId) async {
    final mem = _memPeerHeadToHead[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'peer_h2h'));
      if (raw == null || raw.isEmpty) return mem;
      final map = jsonDecode(raw);
      if (map is! Map) return mem;
      final loaded = HeadToHead.fromJson(Map<String, dynamic>.from(map));
      _memPeerHeadToHead[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Map<String, dynamic> _statsJson(GameStats stats) => {
        'wins': stats.wins,
        'draws': stats.draws,
        'losses': stats.losses,
        'total_played': stats.totalPlayed,
        'win_rate': stats.winRate,
        'total_duration_sec': stats.totalDurationSec,
      };

  static Map<String, dynamic> _h2hJson(HeadToHead h2h) => {
        'opponent_id': h2h.opponentId,
        'display_name': h2h.displayName,
        'won': h2h.won,
        'drawn': h2h.drawn,
        'lost': h2h.lost,
        'show_stats_to_others': h2h.showStatsToOthers,
      };

  static Future<void> savePeerShowcase(
    String userId,
    List<InventoryItem> items,
  ) async {
    if (userId.trim().isEmpty) return;
    _memPeerShowcase[userId] = List<InventoryItem>.from(items);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'peer_showcase'),
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  static Future<List<InventoryItem>?> loadPeerShowcase(String userId) async {
    final mem = _memPeerShowcase[userId];
    if (mem != null && mem.isNotEmpty) {
      return List<InventoryItem>.from(mem);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'peer_showcase'));
      if (raw == null || raw.isEmpty) return mem;
      final list = jsonDecode(raw);
      if (list is! List) return mem;
      final loaded = list
          .whereType<Map>()
          .map((e) => InventoryItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loaded.isNotEmpty) _memPeerShowcase[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<void> savePeerProfilePhotos(
    String userId,
    List<ProfilePhotoMeta> photos,
  ) async {
    if (userId.trim().isEmpty) return;
    _memPeerPhotos[userId] = List<ProfilePhotoMeta>.from(photos);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _k(userId, 'peer_profile_photos'),
        jsonEncode(photos
            .map((e) => {
                  'id': e.id,
                  'user_id': e.userId,
                  'slot': e.slot,
                  'image_mime': e.imageMime,
                })
            .toList()),
      );
    } catch (_) {}
  }

  static String _photoBytesKey(String photoId) =>
      'offline_photo_b64_${photoId.trim()}';

  static Future<void> saveProfilePhotoBytes(
    String photoId,
    List<int> bytes,
  ) async {
    final id = photoId.trim();
    if (id.isEmpty || bytes.isEmpty) return;
    final data = Uint8List.fromList(bytes);
    _memProfilePhotoBytes[id] = data;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_photoBytesKey(id), base64Encode(data));
    } catch (_) {}
  }

  static Future<Uint8List?> loadProfilePhotoBytes(String photoId) async {
    final id = photoId.trim();
    if (id.isEmpty) return null;
    final mem = _memProfilePhotoBytes[id];
    if (mem != null && mem.isNotEmpty) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_photoBytesKey(id));
      if (raw == null || raw.isEmpty) return null;
      final decoded = base64Decode(raw);
      final data = Uint8List.fromList(decoded);
      _memProfilePhotoBytes[id] = data;
      return data;
    } catch (_) {
      return null;
    }
  }

  static Future<List<ProfilePhotoMeta>?> loadPeerProfilePhotos(
    String userId,
  ) async {
    final mem = _memPeerPhotos[userId];
    if (mem != null && mem.isNotEmpty) {
      return List<ProfilePhotoMeta>.from(mem);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'peer_profile_photos'));
      if (raw == null || raw.isEmpty) return mem;
      final list = jsonDecode(raw);
      if (list is! List) return mem;
      final loaded = list
          .whereType<Map>()
          .map((e) => ProfilePhotoMeta.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (loaded.isNotEmpty) _memPeerPhotos[userId] = loaded;
      return loaded;
    } catch (_) {
      return mem;
    }
  }

  static Future<SeasonState?> loadSeasonProgress(String userId) async {
    final mem = _memSeason[userId];
    if (mem != null) return mem;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_k(userId, 'season_progress'));
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final loaded = SeasonState.fromJson(Map<String, dynamic>.from(map));
      _memSeason[userId] = loaded;
      return loaded;
    } catch (_) {
      return null;
    }
  }
}
