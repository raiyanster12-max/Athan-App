import 'package:flutter/material.dart';

class PermissionService {
  // We use a static method so you can call it anywhere without "newing" the class
  static Future<bool> handleAppPermissions(BuildContext context) async {
    
    // 1. Define the list of permissions needed for an Athan app
    // Note: Permission.audio is for Android 13+; Permission.storage is for older versions
    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,      // For Prayer Time calculation
      Permission.notification,  // To show the Athan alert
      Permission.audio,         // To access user's MP3/MIDI files
      Permission.scheduleExactAlarm, // CRITICAL for 2026 Athan timing
    ].request();

    // 2. Error Handling Logic
    if (statuses[Permission.location]!.isPermanentlyDenied) {
      // If user said "Never ask again", we must send them to Settings
      if (context.mounted) {
        _showSettingsDialog(context, "Location Access");
      }
      return false;
    }

    if (statuses[Permission.location]!.isGranted && 
        statuses[Permission.notification]!.isGranted) {
      return true; // App is ready to function
    }

    return false; // Permissions were denied
  }

  // Helper to guide user to System Settings
  static void _showSettingsDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("$feature Required"),
        content: Text("Please enable $feature in system settings to use this app."),
        actions: [
          TextButton(
            onPressed: () => openAppSettings(), 
            child: const Text("Open Settings"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }
  
  static void openAppSettings() {}
}

extension on List<dynamic> {
  Future<Map<Permission, PermissionStatus>> request() async {
    return {};
  }
}

class PermissionStatus {
  bool get isGranted => false;
  bool get isPermanentlyDenied => false;
}

class Permission {
  static get notification => null;
  
  static get location => null;
  
  static get audio => null;
  
  static get scheduleExactAlarm => null;
}