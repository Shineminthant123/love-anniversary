import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/love_config.dart';

class SupabaseSyncService {
  static const String bucketName = 'love-photos';
  static bool _initialized = false;
  static String? _activeUrl;
  static String? _activeKey;

  RealtimeChannel? _channel;

  bool get isReady => _initialized;

  Future<bool> ensureInitialized(String url, String anonKey) async {
    var cleanUrl = url.trim();
    cleanUrl = cleanUrl.replaceFirst(RegExp(r'/rest/v1/?$'), '');
    cleanUrl = cleanUrl.replaceFirst(RegExp(r'/+$'), '');
    final cleanKey = anonKey.trim();
    if (!cleanUrl.startsWith('https://') || cleanKey.isEmpty) {
      return false;
    }
    if (_initialized && _activeUrl == cleanUrl && _activeKey == cleanKey) {
      return true;
    }
    if (_initialized) {
      // Supabase.initialize can only run once per app launch.
      return true;
    }
    try {
      await Supabase.initialize(
        url: cleanUrl,
        publishableKey: cleanKey,
      );
      _initialized = true;
      _activeUrl = cleanUrl;
      _activeKey = cleanKey;
      return true;
    } catch (_) {
      return false;
    }
  }

  SupabaseClient? get _client => _initialized ? Supabase.instance.client : null;

  Future<Map<String, dynamic>?> fetchOrCreateRoom({
    required String roomCode,
    required Map<String, dynamic> seedPayload,
  }) async {
    final client = _client;
    if (client == null) return null;

    final existing = await client
        .from('couple_rooms')
        .select()
        .eq('room_code', roomCode)
        .maybeSingle();

    if (existing != null) {
      return existing;
    }

    final inserted = await client
        .from('couple_rooms')
        .upsert({'room_code': roomCode, ...seedPayload})
        .select()
        .single();
    return inserted;
  }

  Future<void> updateRoom(String roomCode, Map<String, dynamic> fields) async {
    final client = _client;
    if (client == null) return;
    await client.from('couple_rooms').update({
      ...fields,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('room_code', roomCode);
  }

  Future<List<MemoryItem>> fetchMemories(String roomCode) async {
    final client = _client;
    if (client == null) return [];

    final rows = await client
        .from('couple_memories')
        .select()
        .eq('room_code', roomCode)
        .order('created_at', ascending: false);

    return rows.map((row) {
      return MemoryItem(
        id: row['id'] as String,
        title: row['title'] as String,
        dateText: row['date_text'] as String,
        story: row['story'] as String,
        emoji: (row['emoji'] as String?) ?? '📸',
        imageUrl: row['image_url'] as String?,
      );
    }).toList();
  }

  Future<void> upsertMemory(String roomCode, MemoryItem item) async {
    final client = _client;
    if (client == null) return;
    await client.from('couple_memories').upsert({
      'id': item.id,
      'room_code': roomCode,
      'title': item.title,
      'date_text': item.dateText,
      'story': item.story,
      'emoji': item.emoji,
      'image_url': item.imageUrl,
    });
  }

  Future<void> deleteMemory(String id) async {
    final client = _client;
    if (client == null) return;
    await client.from('couple_memories').delete().eq('id', id);
  }

  Future<String?> uploadPhoto({
    required String roomCode,
    required String folder,
    required String localPath,
  }) async {
    final client = _client;
    if (client == null) return null;

    final file = File(localPath);
    if (!file.existsSync()) return null;

    final ext = localPath.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final objectPath =
        'rooms/$roomCode/$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await client.storage.from(bucketName).upload(
          objectPath,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    return client.storage.from(bucketName).getPublicUrl(objectPath);
  }

  void subscribeRoom({
    required String roomCode,
    required void Function(Map<String, dynamic> room) onRoomChange,
    required void Function() onMemoriesChange,
  }) {
    final client = _client;
    if (client == null) return;

    unsubscribe();

    _channel = client
        .channel('room_$roomCode')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'couple_rooms',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_code',
            value: roomCode,
          ),
          callback: (payload) {
            if (payload.newRecord.isNotEmpty) {
              onRoomChange(payload.newRecord);
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'couple_memories',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_code',
            value: roomCode,
          ),
          callback: (_) => onMemoriesChange(),
        )
        .subscribe();
  }

  void unsubscribe() {
    if (_channel != null) {
      _client?.removeChannel(_channel!);
      _channel = null;
    }
  }
}
