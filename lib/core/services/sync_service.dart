import 'package:airspothealth/core/services/cloud_device_identity.dart';
import 'package:airspothealth/core/services/cloud_sync_access.dart';
import 'package:airspothealth/core/models/device_data.dart';
import 'package:airspothealth/core/services/isar_service.dart';
import 'package:airspothealth/core/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:isar_plus/isar_plus.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final IsarService _isarService = IsarService();
  final SupabaseService _supabaseService = SupabaseService();
  final Set<String> _activeDevices = {};

  // Trigger sync
  Future<void> syncData(
      {required String targetDeviceId, required String sourceDeviceId}) async {
    requireUniqueCloudIdentity(targetDeviceId);
    CloudSyncAccess.requireEnabled();
    final userId = _supabaseService.currentUser?.id;
    if (userId == null) return;

    if (!_activeDevices.add(sourceDeviceId)) {
      throw StateError('This device is already syncing.');
    }
    debugPrint('Starting Cloud Sync...');

    try {
      await _uploadUnsyncedData(
          userId: userId,
          targetDeviceId: targetDeviceId,
          sourceDeviceId: sourceDeviceId);
    } catch (e) {
      debugPrint('Sync failed: $e');
      rethrow; // Rethrow to let the caller know it failed
    } finally {
      _activeDevices.remove(sourceDeviceId);
      debugPrint('Cloud Sync finished.');
    }
  }

  /// Immediately upload a single reading (for real-time dashboard updates)
  Future<void> uploadImmediateReading(DeviceData reading,
      {required String targetDeviceId}) async {
    if (!CloudSyncAccess.enabled) return;
    // Basic checks
    final userId = _supabaseService.currentUser?.id;
    if (userId == null) return;

    try {
      requireUniqueCloudIdentity(targetDeviceId);
      // 1. Upload to Supabase
      await _supabaseService.uploadReadings([reading],
          targetDeviceId: targetDeviceId, expectedUserId: userId);
      if (_supabaseService.currentUser?.id != userId) return;

      await _isarService.writeAsync((isar) {
        final readingToUpdate = isar.deviceDatas.get(reading.id);
        if (readingToUpdate != null) {
          readingToUpdate.synced = true;
          isar.deviceDatas.put(readingToUpdate);
        }
      });

      debugPrint(
          'Real-time upload success for ${reading.deviceId} at ${reading.dateTime}');
    } catch (e) {
      // If it fails, we just log it. The background sync will pick it up later.
      debugPrint('Real-time upload failed (will retry in background): $e');
    }
  }

  Future<void> _uploadUnsyncedData(
      {required String userId,
      required String targetDeviceId,
      required String sourceDeviceId}) async {
    // 1. Get unsynced data from Isar
    // We need to query for synced == false.
    // Note: We need to update DeviceData model first to include 'synced' field.
    // Assuming the field exists and is indexed.

    const int batchSize = 500;
    bool hasMore = true;

    while (hasMore) {
      CloudSyncAccess.requireEnabled();
      List<DeviceData> batch = [];

      batch = await _isarService.readAsync((isar) {
        return pendingReadings(isar,
            sourceDeviceId: sourceDeviceId,
            now: DateTime.now(),
            limit: batchSize);
      });

      if (batch.isEmpty) {
        hasMore = false;
        break;
      }

      // 2. Upload to Supabase
      try {
        await _supabaseService.uploadReadings(batch,
            targetDeviceId: targetDeviceId, expectedUserId: userId);
        if (_supabaseService.currentUser?.id != userId) {
          throw StateError('The signed-in account changed during sync.');
        }

        // 3. Mark as synced locally
        await _isarService.writeAsync((isar) {
          for (var item in batch) {
            final current = isar.deviceDatas.get(item.id);
            if (current != null && !current.synced) {
              current.synced = true;
              isar.deviceDatas.put(current);
            }
          }
        });

        debugPrint('Synced batch of ${batch.length} records.');
      } catch (e) {
        debugPrint('Failed to upload batch: $e');
        rethrow; // Preserve unsynced records and report failure to the caller.
      }
    }
  }

  /// Select only this physical device's history before mapping to a cloud ID.
  static List<DeviceData> pendingReadings(
    Isar isar, {
    required String sourceDeviceId,
    required DateTime now,
    int limit = 500,
  }) =>
      isar.deviceDatas
          .where()
          .deviceIdEqualTo(sourceDeviceId)
          .syncedEqualTo(false)
          .isLiveCo2EqualTo(false)
          .dateTimeBetween(
              DateTime(2024, 1, 1), now.add(const Duration(days: 1)))
          .findAll(limit: limit);

  Future<DateTime?> getLastSyncedDate(String deviceId) async {
    return _supabaseService.getLastSyncedDate(deviceId);
  }
}
