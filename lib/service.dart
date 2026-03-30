import 'package:flutter_foreground_task/flutter_foreground_task.dart';

// ── STEP 1: Task Handler (runs in background isolate) ─────────────────────
// This class is called every 30 seconds by the foreground service

@pragma('vm:entry-point')
class MyTaskHandler extends TaskHandler {

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    print('✅ Background Service Started: $timestamp');
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp) async {
    // 🔁 Called every 30 seconds
    print('🔔 Hello! Background service called at: $timestamp');

    // You can add your logic here:
    // - API call
    // - Location fetch
    // - Database update
    // etc.
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    print('❌ Background Service Destroyed: $timestamp');
  }
}


// ── STEP 2: Service Manager (call from Flutter UI) ────────────────────────

class BackgroundService {

  // Initialize service config
  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'background_service_channel',
        channelName: 'Background Service',
        channelDescription: 'Running background task every 30 seconds',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5000), // every 30s
        autoRunOnBoot: true,       // start on device boot
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,       // keep CPU awake
        allowWifiLock: true,
      ),
    );
  }

  // Start the service
  static Future<ServiceRequestResult> start() async {
    if (await FlutterForegroundTask.isRunningService) {
      return FlutterForegroundTask.restartService();
    }
    return FlutterForegroundTask.startService(
      serviceId: 1000,
      notificationTitle: 'Background Service',
      notificationText: 'Running every 30 seconds...',
      notificationIcon: null,
      callback: startCallback,
    );
  }

  // Stop the service
  static Future<ServiceRequestResult> stop() async {
    return FlutterForegroundTask.stopService();
  }
}

// ── STEP 3: Entry point for background isolate ────────────────────────────
// Must be top-level function

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(MyTaskHandler());
}