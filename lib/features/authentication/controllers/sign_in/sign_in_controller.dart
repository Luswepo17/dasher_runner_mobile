import 'dart:math';

import 'package:dashr_runner_mobile/features/authentication/screens/kyc/kyc_screen.dart';
import 'package:dashr_runner_mobile/individual_nav_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dashr_runner_mobile/common/widgets/loaders/loaders.dart';
import 'package:dashr_runner_mobile/features/authentication/models/authModel.dart';
import 'package:dashr_runner_mobile/utils/constants/api_constants.dart';
import 'package:dashr_runner_mobile/utils/helpers/network_manager.dart';
import 'package:dashr_runner_mobile/utils/http/http_client.dart';
import 'package:dashr_runner_mobile/utils/helpers/foreground_manager.dart';

class SigninController extends GetxController {
  static SigninController get instance => Get.find();

  final hidePassword = true.obs;
  final email = TextEditingController();
  final isLoading = false.obs;
  final password = TextEditingController();
  final emailError = false.obs;
  final passwordError = false.obs;
  final isFormValid = false.obs;

  GlobalKey<FormState> signinFormKey = GlobalKey<FormState>();

  final deviceStorage = GetStorage();

  Future<void> signin() async {
    try {
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) return;
      if (!signinFormKey.currentState!.validate()) return;

      isLoading.value = true;
      emailError.value = false;
      passwordError.value = false;

      LoginModule loginModule = LoginModule(
        email: email.text.trim(),
        password: password.text.trim(),
        portal: "runner",
      );

      var res = await APPHttpHelper.post(
        APIConstants.loginendpoint,
        "",
        loginModule,
      );

      // print(res);
      if (res['status'] == "success") {
        // await Workmanager().cancelAll();

        signinFormKey.currentState!.reset();
        email.clear();
        password.clear();

        isLoading.value = false;
        // Start Foreground Service to handle all background tasks (heartbeat, location, updates)
        // This is more reliable than Workmanager on many POS devices and keeps the process alive.
        // await ForegroundManager.startService();
        final data = res["data"];

        // Show success message
        APPLoaders.successSnackBar(
          title: "Login Successful",
          message: res["message"] ?? "Welcome back!",
        );

        deviceStorage.write(
          "kyc_status",
          data["kyc_status"] ?? "not_submitted",
        );
        deviceStorage.write("token", data["token"] ?? "");
        deviceStorage.write("user_id", data["user_id"] ?? "");

        final kycStatus = deviceStorage.read("kyc_status");
        if (kycStatus == "pending" ||
            kycStatus == "rejected" ||
            kycStatus == "not_submitted") {
          Get.offAll(() => KYCScreen());
        } else {
          Get.offAll(() => IndividualNavigationMenu());
        }
        // deviceStorage.write("user", data["user"]);

        // Navigate to home screen
        // Get.offAll(
        //   transition: Transition.rightToLeft,
        //   duration: const Duration(milliseconds: 500),
        //   () => const IndividualNavigationMenu(),
        // );
        return;
      } else if (res['status'] == "Timeout") {
        isLoading.value = false;
        APPLoaders.errorSnackBar(
          title: "Connection Timeout",
          message:
              "The server is taking too long to respond. Please check your internet connection.",
        );
        return;
      } else if (res['error'] != null) {
        if (res["code"] == "401") {
          emailError.value = true;
          passwordError.value = true;
          isLoading.value = false;
          throw Exception(res["error"]);
        } else if (res["code"] == "403") {
          isLoading.value = false;
          throw Exception(res["message"]);
        } else {
          isLoading.value = false;
          throw Exception(res["error"]);
        }
      }
    } catch (exception) {
      isLoading.value = false;
      //  APPFullScreenLoader.stopLoader();
      APPLoaders.errorSnackBar(
        title: "Oh snap!",
        message: exception.toString().substring(11),
      );
    }
  }
}
