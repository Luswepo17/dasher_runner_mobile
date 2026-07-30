import 'package:dashr_runner_mobile/utils/helpers/permission_manager.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dashr_runner_mobile/app.dart';
import 'package:dashr_runner_mobile/bindings/general_bindings.dart';
import 'package:dashr_runner_mobile/utils/helpers/foreground_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Foreground Task
  ForegroundManager.init();

  // Load all storage buckets in parallel to speed up startup
  await Future.wait([GetStorage.init()]);

  GeneralBindings().dependencies();

  // Request all necessary permissions (Location, Camera, Storage) on app start
  APPPermissionManager.requestAllPermissions();

  runApp(const MyApp());
}
