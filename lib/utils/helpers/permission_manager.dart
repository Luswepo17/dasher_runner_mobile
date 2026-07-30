import 'package:permission_handler/permission_handler.dart';

class APPPermissionManager {
  static Future<void> requestAllPermissions() async {
    // Request multiple permissions at once
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.locationWhenInUse,
      Permission.storage,
      Permission.photos, // For newer Android/iOS
      Permission.notification,
    ].request();

    // Log statuses for debugging
    statuses.forEach((permission, status) {
      print('${permission.toString()}: ${status.toString()}');
    });

    // Handle denied permissions if necessary
    if (statuses[Permission.locationWhenInUse]!.isPermanentlyDenied) {
      // Prompt user to open settings
      openAppSettings();
    }
  }

  static Future<bool> checkPermission(Permission permission) async {
    final status = await permission.status;
    if (status.isGranted) return true;
    
    final result = await permission.request();
    return result.isGranted;
  }
}
