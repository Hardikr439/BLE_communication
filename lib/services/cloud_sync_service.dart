import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/cloud_message.dart';
import 'connectivity_service.dart';
import 'local_message_store.dart';

class CloudSyncService {
  CloudSyncService._();
  static final CloudSyncService instance = CloudSyncService._();

  static const String _defaultBaseUrl = 'https://ble-backend-pn2k.onrender.com';

  final Dio _dio = Dio();
  final LocalMessageStore _store = LocalMessageStore.instance;
  final ConnectivityService _connectivity = ConnectivityService.instance;
  final Set<String> _inFlightMessageIds = <String>{};
  StreamSubscription<bool>? _onlineSubscription;

  bool _initialized = false;
  bool _isSyncing = false;

  Future<void> init({String? baseUrl}) async {
    if (_initialized) return;
    _initialized = true;

    await _store.init();
    await _connectivity.init();

    final resolvedBaseUrl = (baseUrl?.trim().isNotEmpty ?? false)
        ? baseUrl!.trim()
        : const String.fromEnvironment(
            'CLOUD_SYNC_BASE_URL',
            defaultValue: _defaultBaseUrl,
          );

    _dio.options = BaseOptions(
      baseUrl: resolvedBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      sendTimeout: const Duration(seconds: 12),
      headers: const {'Content-Type': 'application/json'},
    );

    _onlineSubscription = _connectivity.onlineStatusStream.listen((isOnline) {
      if (isOnline) {
        unawaited(syncPendingMessages());
      }
    });

    if (await _connectivity.checkNow()) {
      await syncPendingMessages();
    }
  }

  Future<void> storeAndMaybeSync(CloudMessage message) async {
    await _store.upsert(message);
    if (_connectivity.isOnline) {
      await syncPendingMessages();
    }
  }

  Future<void> syncPendingMessages() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      var online = _connectivity.isOnline;
      if (!online) {
        online = await _connectivity.checkNow();
      }
      if (!online) return;

      final unsynced = await _store.getUnsyncedMessages();
      for (final msg in unsynced) {
        if (_inFlightMessageIds.contains(msg.messageId)) continue;
        _inFlightMessageIds.add(msg.messageId);
        try {
          await _upload(msg);
          await _store.markSynced(msg.messageId);
        } catch (_) {
          // Keep unsynced for retry when network becomes healthy.
        } finally {
          _inFlightMessageIds.remove(msg.messageId);
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _upload(CloudMessage message) async {
    try {
      await _dio.post('/api/alerts', data: message.toApiPayload());
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        // Already in backend, mark as synced locally.
        return;
      }
      rethrow;
    }
  }

  Future<void> dispose() async {
    await _onlineSubscription?.cancel();
    _initialized = false;
  }
}
