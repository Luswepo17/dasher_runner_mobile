import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:get_storage/get_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:dashr_runner_mobile/utils/constants/api_constants.dart';
import 'package:dashr_runner_mobile/utils/http/http_client.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(MyTaskHandler());
}

class MyTaskHandler extends TaskHandler {
  int _tickCount = 0;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    // Initial task on start
    await _performTasks(isInitial: true);
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp) async {
    _tickCount++;
    // Periodic tasks (Every 15 mins if interval is set to 900s)
    await _performTasks(isInitial: false);
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isUserAction) async {
    // Cleanup if needed
  }

  Future<void> _performTasks({required bool isInitial}) async {
    try {
      await GetStorage.init();
      final setup = GetStorage('setup');
      final deviceId = setup.read('posdevice_id') ?? '';

      if (deviceId.isEmpty) return;

      await _sendPingLocation(setup, deviceId);

      if (isInitial || _tickCount % 96 == 0) {
        await _checkUpdate(setup, deviceId);
      }
    } catch (e) {
      debugPrint("Foreground Task Error: $e");
    }
  }

  Future<void> _sendPingLocation(GetStorage setup, String deviceId) async {
    try {
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 15),
          forceAndroidLocationManager: true, // Use native manager directly
        );
      } catch (e) {
        debugPrint("Location retrieval failed in foreground: $e");
        // Fallback to stored
      }

      final lat =
          position?.latitude.toString() ?? setup.read('last_latitude') ?? "0.0";
      final lng =
          position?.longitude.toString() ??
          setup.read('last_longitude') ??
          "0.0";

      final locationData = {
        'posdevice_id': deviceId,
        'latitude': lat,
        'longitude': lng,
        'timestamp': DateTime.now().toIso8601String(),
        'accuracy': "low",
        'region': '',
        'ip_address': '',
        'city': '',
      };

      // await APPHttpHelper.postMaster(
      //   APIConstants.pinglocationendpoint,
      //   '',
      //   locationData,
      // );
    } catch (e) {
      debugPrint("Ping location failed: $e");
    }
  }

  Future<void> _checkUpdate(GetStorage setup, String deviceId) async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final updateData = {
        'posdevice_id': deviceId,
        'app_version': packageInfo.version,
        'build_number': packageInfo.buildNumber,
      };

      // final updateCheck = await APPHttpHelper.postMaster(
      //   APIConstants.checkupdateendpoint,
      //   '',
      //   updateData,
      // );

      // if (updateCheck['status'] == 'success') {
      //   final data = updateCheck['data'] ?? {};
      //   await setup.write('updateAvailable', data['update_available'] == true);
      //   await setup.write('forcedUpdate', data['forced_update'] == true);
      //   await setup.write('downloadUrl', data['download_url'] ?? '');
      //   await setup.write('releaseNotes', data['release_notes'] ?? '');
      // }
    } catch (e) {
      debugPrint("Update check failed: $e");
    }
  }
}

class ForegroundManager {
  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'foreground_service',
        channelName: 'Foreground Service Notification',
        channelDescription:
            'This notification appears when the background service is running.',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(900000),
        autoRunOnBoot: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static Future<void> startService() async {
    if (await FlutterForegroundTask.isRunningService) {
      return;
    }

    await FlutterForegroundTask.startService(
      notificationTitle: 'POS Tracker Active',
      notificationText: 'Tracking performance and location...',
      callback: startCallback,
    );
  }

  static Future<void> stopService() async {
    await FlutterForegroundTask.stopService();
  }
}
