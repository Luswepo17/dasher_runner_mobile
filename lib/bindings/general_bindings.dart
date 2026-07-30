import 'package:get/get.dart';
import 'package:dashr_runner_mobile/features/authentication/controllers/sign_in/sign_in_controller.dart';
import 'package:dashr_runner_mobile/features/Home/controllers/mechanic_request_controller.dart';
import 'package:dashr_runner_mobile/utils/helpers/network_manager.dart';

import 'package:dashr_runner_mobile/utils/helpers/permission_manager.dart';

class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    APPPermissionManager.requestAllPermissions();
    Get.put(NetworkManager());
    Get.lazyPut(() => SigninController(), fenix: true);
    Get.lazyPut(() => MechanicRequestController(), fenix: true);
  }
}
