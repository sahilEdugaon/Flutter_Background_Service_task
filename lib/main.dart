import 'dart:async';
import 'dart:io';
import 'package:background_location/service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await initializeService();
  FlutterForegroundTask.initCommunicationPort();

  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    // Initialize service config
    BackgroundService.init();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final running = await FlutterForegroundTask.isRunningService;
    setState(() => _isRunning = running);
  }

  Future<void> _toggleService() async {
    // Request permissions first
    // final permissionResult = await FlutterForegroundTask.requestNotificationPermission();
    // if (permissionResult != NotificationPermission.granted) return;

    if (_isRunning) {
      await BackgroundService.stop();
    } else {
      await BackgroundService.start();
    }

    await _checkStatus();
  }

  @override
  Widget build(BuildContext context) {
    return WithForegroundTask(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Background Service'),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status indicator
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRunning
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                ),
                child: Icon(
                  _isRunning
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                  size: 60,
                  color: _isRunning
                      ? Colors.green.shade600
                      : Colors.red.shade400,
                ),
              ),
              const SizedBox(height: 24),

              Text(
                _isRunning ? 'Service Running' : 'Service Stopped',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _isRunning
                      ? Colors.green.shade700
                      : Colors.red.shade400,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isRunning
                    ? 'Printing logs every 30 seconds'
                    : 'Press start to run background service',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 40),

              // Toggle button
              SizedBox(
                width: 200,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _toggleService,
                  icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
                  label: Text(_isRunning ? 'Stop Service' : 'Start Service'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRunning
                        ? Colors.red.shade500
                        : Colors.green.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {

  @override
  void initState() {
    // TODO: implement initState
    startListeningLocation();
    super.initState();
  }

  Position? currentLocation;
  StreamSubscription? subscription;

  Future<void> locationPermission({VoidCallback? inSuccess}) async {
    // this function is responsible for asking permission and checking whether user have granted or not

    bool serviceEnabled;
    LocationPermission permission;

    // Check if location service is enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
    }

    // Check permission
    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        await Geolocator.openAppSettings();
      }
    }

    // Handle permanently denied
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    // Success callback
    inSuccess?.call();
  }

  void startListeningLocation() {
    locationPermission(
      inSuccess: () async {
        subscription = Geolocator.getPositionStream(
          locationSettings: Platform.isAndroid
              ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            foregroundNotificationConfig: ForegroundNotificationConfig(
              notificationTitle: "Location fetching in background",
              notificationText: "Your current location is listened in background",
              enableWakeLock: true,
            ),
          )
              : AppleSettings(
            accuracy: LocationAccuracy.high,
            activityType: ActivityType.fitness,
            pauseLocationUpdatesAutomatically: true,
            showBackgroundLocationIndicator: false,
          ),
        ).listen((Position event) async {
          currentLocation = event;

          print("📍 Current Location: ${currentLocation!.latitude.toString()}");
          print("📍 Current Location: ${currentLocation!.longitude.toString()}");

          // 👉 You can call API here
          // callApi(currentLocation);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(child: Text("Start Tracking"),);
  }
}
