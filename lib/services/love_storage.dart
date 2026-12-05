import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/love_config.dart';
import '../theme/love_theme.dart';
import 'supabase_sync_service.dart';

class LoveState extends ChangeNotifier {
  static const _kPartnerOne = 'partner_one';
  static const _kPartnerTwo = 'partner_two';
  static const _kPartnerOnePhoto = 'partner_one_photo';
  static const _kPartnerTwoPhoto = 'partner_two_photo';
  static const _kPartnerOnePhotoUrl = 'partner_one_photo_url';
  static const _kPartnerTwoPhotoUrl = 'partner_two_photo_url';
  static const _kAnniversaryMs = 'anniversary_ms';
  static const _kHugCount = 'hug_count';
  static const _kKissCount = 'kiss_count';
  static const _kMissYouCount = 'miss_you_count';
  static const _kPartnerOneMood = 'partner_one_mood';
  static const _kPartnerTwoMood = 'partner_two_mood';
  static const _kLoveLetter = 'love_letter';
  static const _kOpenWhen = 'open_when_json';
  static const _kBucketList = 'bucket_list_json';
  static const _kMemories = 'memories_json';
  static const _kRedeemedCoupons = 'redeemed_coupons';
  static const _kPasscodeEnabled = 'passcode_enabled';
  static const _kPasscode = 'passcode';
  static const _kPaletteIndex = 'palette_index';
  static const _kRoomCode = 'room_code';
  static const _kMyRole = 'my_role';
  static const _kSupabaseUrl = 'supabase_url';
  static const _kSupabaseKey = 'supabase_anon_key';

  SharedPreferences? _prefs;
  final SupabaseSyncService _sync = SupabaseSyncService();

  String partnerOne = LoveConfig.partnerOneName;
  String partnerTwo = LoveConfig.partnerTwoName;
  String? partnerOnePhotoPath;
  String? partnerTwoPhotoPath;
  String? partnerOnePhotoUrl;
  String? partnerTwoPhotoUrl;
  DateTime anniversaryDate = LoveConfig.defaultAnniversaryDate;

  int hugCount = 0;
  int kissCount = 0;
  int missYouCount = 0;
  String partnerOneMood = LoveConfig.moodOptions.first;
  String partnerTwoMood = LoveConfig.moodOptions.first;

  String loveLetter = LoveConfig.defaultLoveLetter;
  List<OpenWhenLetter> openWhenLetters =
      List.of(LoveConfig.defaultOpenWhenLetters);
  List<BucketItem> bucketList = List.of(LoveConfig.defaultBucketList);
  List<MemoryItem> memories = List.of(LoveConfig.defaultMemories);
  Map<String, String> redeemedCoupons = {};

  bool passcodeEnabled = false;
  String passcode = LoveConfig.defaultPasscode;
  LovePalette palette = LovePalette.rose;

  String roomCode = LoveConfig.defaultRoomCode;
  int myRole = 1; // 1 = ပါးပါး, 2 = ခလေးလေး
  String supabaseUrl = LoveConfig.supabaseUrl;
  String supabaseAnonKey = LoveConfig.supabaseAnonKey;
  bool isOnlineConnected = false;
  String? syncError;

  Future<void> init({bool enableOnlineSync = true}) async {
    _prefs = await SharedPreferences.getInstance();
    partnerOne = _prefs?.getString(_kPartnerOne) ?? LoveConfig.partnerOneName;
    partnerTwo = _prefs?.getString(_kPartnerTwo) ?? LoveConfig.partnerTwoName;
    partnerOnePhotoPath = _prefs?.getString(_kPartnerOnePhoto);
    partnerTwoPhotoPath = _prefs?.getString(_kPartnerTwoPhoto);
    partnerOnePhotoUrl = _prefs?.getString(_kPartnerOnePhotoUrl);
    partnerTwoPhotoUrl = _prefs?.getString(_kPartnerTwoPhotoUrl);

    final ms = _prefs?.getInt(_kAnniversaryMs);
    if (ms != null) {
      anniversaryDate = DateTime.fromMillisecondsSinceEpoch(ms);
    }

    hugCount = _prefs?.getInt(_kHugCount) ?? 0;
    kissCount = _prefs?.getInt(_kKissCount) ?? 0;
    missYouCount = _prefs?.getInt(_kMissYouCount) ?? 0;
    partnerOneMood =
        _prefs?.getString(_kPartnerOneMood) ?? LoveConfig.moodOptions.first;
    partnerTwoMood =
        _prefs?.getString(_kPartnerTwoMood) ?? LoveConfig.moodOptions.first;

    loveLetter = _prefs?.getString(_kLoveLetter) ?? LoveConfig.defaultLoveLetter;

    openWhenLetters = _decodeList(
      _prefs?.getString(_kOpenWhen),
      OpenWhenLetter.fromJson,
      LoveConfig.defaultOpenWhenLetters,
    );
    bucketList = _decodeList(
      _prefs?.getString(_kBucketList),
      BucketItem.fromJson,
      LoveConfig.defaultBucketList,
    );
    memories = _decodeList(
      _prefs?.getString(_kMemories),
      MemoryItem.fromJson,
      LoveConfig.defaultMemories,
    );

    final redeemedRaw = _prefs?.getString(_kRedeemedCoupons);
    if (redeemedRaw != null && redeemedRaw.isNotEmpty) {
      try {
        final map = jsonDecode(redeemedRaw) as Map<String, dynamic>;
        redeemedCoupons = map.map((k, v) => MapEntry(k, v.toString()));
      } catch (_) {
        redeemedCoupons = {};
      }
    }

    passcodeEnabled = _prefs?.getBool(_kPasscodeEnabled) ?? false;
    passcode = _prefs?.getString(_kPasscode) ?? LoveConfig.defaultPasscode;

    final pIdx = _prefs?.getInt(_kPaletteIndex) ?? 0;
    palette = LovePalette.values[pIdx.clamp(0, LovePalette.values.length - 1)];

    roomCode = _prefs?.getString(_kRoomCode) ?? LoveConfig.defaultRoomCode;
    myRole = _prefs?.getInt(_kMyRole) ?? 1;

    final savedUrl = _prefs?.getString(_kSupabaseUrl) ?? '';
    final savedKey = _prefs?.getString(_kSupabaseKey) ?? '';
    if (savedUrl.isNotEmpty && savedKey.isNotEmpty) {
      supabaseUrl = savedUrl;
      supabaseAnonKey = savedKey;
    }

    notifyListeners();
    if (enableOnlineSync) {
      await connectOnline();
    }
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
    List<T> fallback,
  ) {
    if (raw == null || raw.isEmpty) return List.of(fallback);
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return List.of(fallback);
    }
  }

  Future<bool> connectOnline({
    String? url,
    String? anonKey,
    String? newRoomCode,
  }) async {
    if (url != null) {
      supabaseUrl = url.trim();
      await _prefs?.setString(_kSupabaseUrl, supabaseUrl);
    }
    if (anonKey != null) {
      supabaseAnonKey = anonKey.trim();
      await _prefs?.setString(_kSupabaseKey, supabaseAnonKey);
    }
    if (newRoomCode != null && newRoomCode.trim().isNotEmpty) {
      roomCode = newRoomCode.trim().toUpperCase();
      await _prefs?.setString(_kRoomCode, roomCode);
    }

    if (!supabaseUrl.startsWith('https://') || supabaseAnonKey.isEmpty) {
      isOnlineConnected = false;
      syncError = null;
      notifyListeners();
      return false;
    }

    try {
      final ready = await _sync.ensureInitialized(supabaseUrl, supabaseAnonKey);
      if (!ready) {
        isOnlineConnected = false;
        syncError = 'Supabase URL သို့မဟုတ် Key မမှန်ပါ';
        notifyListeners();
        return false;
      }

      final room = await _sync.fetchOrCreateRoom(
        roomCode: roomCode,
        seedPayload: {
          'partner_one': partnerOne,
          'partner_two': partnerTwo,
          'partner_one_photo_url': partnerOnePhotoUrl,
          'partner_two_photo_url': partnerTwoPhotoUrl,
          'anniversary_ms': anniversaryDate.millisecondsSinceEpoch,
          'hug_count': hugCount,
          'kiss_count': kissCount,
          'miss_you_count': missYouCount,
          'partner_one_mood': partnerOneMood,
          'partner_two_mood': partnerTwoMood,
          'love_letter': loveLetter,
          'open_when_json': openWhenLetters.map((e) => e.toJson()).toList(),
          'bucket_list_json': bucketList.map((e) => e.toJson()).toList(),
          'redeemed_coupons': redeemedCoupons,
        },
      );

      if (room != null) {
        await _applyRemoteRoom(room);
      }

      final remoteMemories = await _sync.fetchMemories(roomCode);
      if (remoteMemories.isNotEmpty) {
        memories = remoteMemories;
        await _saveMemories();
      } else if (memories.isNotEmpty) {
        for (final m in memories.reversed) {
          await _sync.upsertMemory(roomCode, m);
        }
      }

      _sync.subscribeRoom(
        roomCode: roomCode,
        onRoomChange: (updatedRoom) => _applyRemoteRoom(updatedRoom),
        onMemoriesChange: () async {
          final latest = await _sync.fetchMemories(roomCode);
          if (latest.isNotEmpty) {
            memories = latest;
            await _saveMemories();
            notifyListeners();
          }
        },
      );

      isOnlineConnected = true;
      syncError = null;
      notifyListeners();
      return true;
    } catch (e) {
      isOnlineConnected = false;
      syncError = 'Online ချိတ်ဆက်ရာတွင် အဆင်မပြေပါ';
      notifyListeners();
      return false;
    }
  }

  Future<void> _applyRemoteRoom(Map<String, dynamic> room) async {
    partnerOne = (room['partner_one'] as String?) ?? partnerOne;
    partnerTwo = (room['partner_two'] as String?) ?? partnerTwo;
    partnerOnePhotoUrl = room['partner_one_photo_url'] as String?;
    partnerTwoPhotoUrl = room['partner_two_photo_url'] as String?;

    final ms = room['anniversary_ms'];
    if (ms is int) {
      anniversaryDate = DateTime.fromMillisecondsSinceEpoch(ms);
      await _prefs?.setInt(_kAnniversaryMs, ms);
    }

    hugCount = (room['hug_count'] as int?) ?? hugCount;
    kissCount = (room['kiss_count'] as int?) ?? kissCount;
    missYouCount = (room['miss_you_count'] as int?) ?? missYouCount;
    partnerOneMood = (room['partner_one_mood'] as String?) ?? partnerOneMood;
    partnerTwoMood = (room['partner_two_mood'] as String?) ?? partnerTwoMood;
    loveLetter = (room['love_letter'] as String?) ?? loveLetter;

    final owRaw = room['open_when_json'];
    if (owRaw is List) {
      openWhenLetters = owRaw
          .map((e) => OpenWhenLetter.fromJson(e as Map<String, dynamic>))
          .toList();
      await _saveOpenWhen();
    }

    final bkRaw = room['bucket_list_json'];
    if (bkRaw is List) {
      bucketList = bkRaw
          .map((e) => BucketItem.fromJson(e as Map<String, dynamic>))
          .toList();
      await _saveBucketList();
    }

    final cpRaw = room['redeemed_coupons'];
    if (cpRaw is Map) {
      redeemedCoupons = cpRaw.map((k, v) => MapEntry(k.toString(), v.toString()));
      await _prefs?.setString(_kRedeemedCoupons, jsonEncode(redeemedCoupons));
    }

    await _prefs?.setString(_kPartnerOne, partnerOne);
    await _prefs?.setString(_kPartnerTwo, partnerTwo);
    if (partnerOnePhotoUrl != null) {
      await _prefs?.setString(_kPartnerOnePhotoUrl, partnerOnePhotoUrl!);
    }
    if (partnerTwoPhotoUrl != null) {
      await _prefs?.setString(_kPartnerTwoPhotoUrl, partnerTwoPhotoUrl!);
    }
    await _prefs?.setInt(_kHugCount, hugCount);
    await _prefs?.setInt(_kKissCount, kissCount);
    await _prefs?.setInt(_kMissYouCount, missYouCount);
    await _prefs?.setString(_kPartnerOneMood, partnerOneMood);
    await _prefs?.setString(_kPartnerTwoMood, partnerTwoMood);
    await _prefs?.setString(_kLoveLetter, loveLetter);
    notifyListeners();
  }

  Future<void> _pushRoomFields(Map<String, dynamic> fields) async {
    if (!isOnlineConnected) return;
    try {
      await _sync.updateRoom(roomCode, fields);
    } catch (_) {}
  }

  Future<void> setMyRole(int role) async {
    myRole = role == 2 ? 2 : 1;
    await _prefs?.setInt(_kMyRole, myRole);
    notifyListeners();
  }

  Future<void> updateCoupleInfo({
    required String p1,
    required String p2,
    required DateTime date,
  }) async {
    partnerOne = p1.trim().isEmpty ? LoveConfig.partnerOneName : p1.trim();
    partnerTwo = p2.trim().isEmpty ? LoveConfig.partnerTwoName : p2.trim();
    anniversaryDate = date;
    await _prefs?.setString(_kPartnerOne, partnerOne);
    await _prefs?.setString(_kPartnerTwo, partnerTwo);
    await _prefs?.setInt(_kAnniversaryMs, date.millisecondsSinceEpoch);
    notifyListeners();
    await _pushRoomFields({
      'partner_one': partnerOne,
      'partner_two': partnerTwo,
      'anniversary_ms': date.millisecondsSinceEpoch,
    });
  }

  Future<void> updatePartnerPhoto({
    required int partnerNumber,
    required String? path,
  }) async {
    final localKey =
        partnerNumber == 1 ? _kPartnerOnePhoto : _kPartnerTwoPhoto;
    final urlKey =
        partnerNumber == 1 ? _kPartnerOnePhotoUrl : _kPartnerTwoPhotoUrl;

    String? uploadedUrl;
    if (path != null && path.isNotEmpty && isOnlineConnected) {
      try {
        uploadedUrl = await _sync.uploadPhoto(
          roomCode: roomCode,
          folder: 'avatars',
          localPath: path,
        );
      } catch (_) {}
    }

    if (partnerNumber == 1) {
      partnerOnePhotoPath = path;
      partnerOnePhotoUrl = path == null ? null : (uploadedUrl ?? partnerOnePhotoUrl);
    } else {
      partnerTwoPhotoPath = path;
      partnerTwoPhotoUrl = path == null ? null : (uploadedUrl ?? partnerTwoPhotoUrl);
    }

    if (path == null || path.isEmpty) {
      await _prefs?.remove(localKey);
      await _prefs?.remove(urlKey);
    } else {
      await _prefs?.setString(localKey, path);
      if (uploadedUrl != null) {
        await _prefs?.setString(urlKey, uploadedUrl);
      }
    }
    notifyListeners();

    await _pushRoomFields({
      if (partnerNumber == 1) 'partner_one_photo_url': partnerOnePhotoUrl,
      if (partnerNumber == 2) 'partner_two_photo_url': partnerTwoPhotoUrl,
    });
  }

  Future<void> addHug() async {
    hugCount++;
    await _prefs?.setInt(_kHugCount, hugCount);
    notifyListeners();
    await _pushRoomFields({'hug_count': hugCount});
  }

  Future<void> addKiss() async {
    kissCount++;
    await _prefs?.setInt(_kKissCount, kissCount);
    notifyListeners();
    await _pushRoomFields({'kiss_count': kissCount});
  }

  Future<void> addMissYou() async {
    missYouCount++;
    await _prefs?.setInt(_kMissYouCount, missYouCount);
    notifyListeners();
    await _pushRoomFields({'miss_you_count': missYouCount});
  }

  Future<void> updateMyMood(String mood) async {
    if (myRole == 1) {
      partnerOneMood = mood;
      await _prefs?.setString(_kPartnerOneMood, mood);
      notifyListeners();
      await _pushRoomFields({'partner_one_mood': mood});
    } else {
      partnerTwoMood = mood;
      await _prefs?.setString(_kPartnerTwoMood, mood);
      notifyListeners();
      await _pushRoomFields({'partner_two_mood': mood});
    }
  }

  Future<void> updateLoveLetter(String letter) async {
    loveLetter = letter;
    await _prefs?.setString(_kLoveLetter, letter);
    notifyListeners();
    await _pushRoomFields({'love_letter': letter});
  }

  Future<void> updateOpenWhenBody(String id, String body) async {
    final idx = openWhenLetters.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final old = openWhenLetters[idx];
    openWhenLetters[idx] = OpenWhenLetter(
      id: old.id,
      title: old.title,
      emoji: old.emoji,
      body: body,
    );
    await _saveOpenWhen();
    notifyListeners();
    await _pushRoomFields({
      'open_when_json': openWhenLetters.map((e) => e.toJson()).toList(),
    });
  }

  Future<void> _saveOpenWhen() async {
    await _prefs?.setString(
      _kOpenWhen,
      jsonEncode(openWhenLetters.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> toggleBucketItem(String id) async {
    final idx = bucketList.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final old = bucketList[idx];
    bucketList[idx] = BucketItem(id: old.id, title: old.title, done: !old.done);
    await _saveBucketList();
    notifyListeners();
    await _pushRoomFields({
      'bucket_list_json': bucketList.map((e) => e.toJson()).toList(),
    });
  }

  Future<void> addBucketItem(String title) async {
    bucketList.insert(
      0,
      BucketItem(
        id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        done: false,
      ),
    );
    await _saveBucketList();
    notifyListeners();
    await _pushRoomFields({
      'bucket_list_json': bucketList.map((e) => e.toJson()).toList(),
    });
  }

  Future<void> deleteBucketItem(String id) async {
    bucketList.removeWhere((e) => e.id == id);
    await _saveBucketList();
    notifyListeners();
    await _pushRoomFields({
      'bucket_list_json': bucketList.map((e) => e.toJson()).toList(),
    });
  }

  Future<void> _saveBucketList() async {
    await _prefs?.setString(
      _kBucketList,
      jsonEncode(bucketList.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addMemory(MemoryItem item) async {
    MemoryItem toSave = item;
    if (item.imagePath != null && isOnlineConnected) {
      try {
        final url = await _sync.uploadPhoto(
          roomCode: roomCode,
          folder: 'memories',
          localPath: item.imagePath!,
        );
        if (url != null) {
          toSave = MemoryItem(
            id: item.id,
            title: item.title,
            dateText: item.dateText,
            story: item.story,
            emoji: item.emoji,
            imagePath: item.imagePath,
            imageUrl: url,
          );
        }
      } catch (_) {}
    }

    memories.insert(0, toSave);
    await _saveMemories();
    notifyListeners();

    if (isOnlineConnected) {
      try {
        await _sync.upsertMemory(roomCode, toSave);
      } catch (_) {}
    }
  }

  Future<void> updateMemoryPhoto(String id, String? imagePath) async {
    final idx = memories.indexWhere((m) => m.id == id);
    if (idx == -1) return;
    final old = memories[idx];

    String? imageUrl = old.imageUrl;
    if (imagePath != null && isOnlineConnected) {
      try {
        imageUrl = await _sync.uploadPhoto(
          roomCode: roomCode,
          folder: 'memories',
          localPath: imagePath,
        );
      } catch (_) {}
    } else if (imagePath == null) {
      imageUrl = null;
    }

    final updated = MemoryItem(
      id: old.id,
      title: old.title,
      dateText: old.dateText,
      story: old.story,
      emoji: old.emoji,
      imagePath: imagePath,
      imageUrl: imageUrl,
    );
    memories[idx] = updated;
    await _saveMemories();
    notifyListeners();

    if (isOnlineConnected) {
      try {
        await _sync.upsertMemory(roomCode, updated);
      } catch (_) {}
    }
  }

  Future<void> deleteMemory(String id) async {
    memories.removeWhere((m) => m.id == id);
    await _saveMemories();
    notifyListeners();
    if (isOnlineConnected) {
      try {
        await _sync.deleteMemory(id);
      } catch (_) {}
    }
  }

  Future<void> _saveMemories() async {
    final encoded = jsonEncode(memories.map((m) => m.toJson()).toList());
    await _prefs?.setString(_kMemories, encoded);
  }

  Future<void> redeemCoupon(String id, String dateLabel) async {
    redeemedCoupons[id] = dateLabel;
    await _prefs?.setString(_kRedeemedCoupons, jsonEncode(redeemedCoupons));
    notifyListeners();
    await _pushRoomFields({'redeemed_coupons': redeemedCoupons});
  }

  Future<void> resetCoupons() async {
    redeemedCoupons.clear();
    await _prefs?.setString(_kRedeemedCoupons, '{}');
    notifyListeners();
    await _pushRoomFields({'redeemed_coupons': redeemedCoupons});
  }

  Future<void> setPasscodeSettings({
    required bool enabled,
    required String code,
  }) async {
    passcodeEnabled = enabled;
    if (code.length == 4) {
      passcode = code;
      await _prefs?.setString(_kPasscode, passcode);
    }
    await _prefs?.setBool(_kPasscodeEnabled, enabled);
    notifyListeners();
  }

  Future<void> setPalette(LovePalette next) async {
    palette = next;
    await _prefs?.setInt(_kPaletteIndex, next.index);
    notifyListeners();
  }

  @override
  void dispose() {
    _sync.unsubscribe();
    super.dispose();
  }
}
