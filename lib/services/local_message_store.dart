import 'package:hive_flutter/hive_flutter.dart';

import '../models/cloud_message.dart';

class LocalMessageStore {
  LocalMessageStore._();
  static final LocalMessageStore instance = LocalMessageStore._();

  static const String _boxName = 'cloud_messages_v1';
  Box<dynamic>? _box;

  Future<void> init() async {
    if (!Hive.isAdapterRegistered(0)) {
      // No typed adapter used. Keeping check to avoid accidental adapter collisions later.
    }
    if (!Hive.isBoxOpen(_boxName)) {
      _box = await Hive.openBox<dynamic>(_boxName);
    } else {
      _box = Hive.box<dynamic>(_boxName);
    }
  }

  Future<void> upsert(CloudMessage message) async {
    final box = _requireBox();
    await box.put(message.messageId, message.toMap());
  }

  Future<void> markSynced(String messageId) async {
    final box = _requireBox();
    final existing = box.get(messageId);
    if (existing is Map) {
      final cloud = CloudMessage.fromMap(existing).copyWith(syncedToCloud: true);
      await box.put(messageId, cloud.toMap());
    }
  }

  Future<List<CloudMessage>> getUnsyncedMessages() async {
    final box = _requireBox();
    final rows = box.values.whereType<Map>().map(CloudMessage.fromMap).toList();
    rows.sort((a, b) => a.receivedAt.compareTo(b.receivedAt));
    return rows.where((m) => !m.syncedToCloud).toList(growable: false);
  }

  Box<dynamic> _requireBox() {
    final box = _box;
    if (box == null) {
      throw StateError('LocalMessageStore not initialized');
    }
    return box;
  }
}
