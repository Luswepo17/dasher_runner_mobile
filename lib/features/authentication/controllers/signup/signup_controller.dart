import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:dashr_runner_mobile/common/widgets/loaders/loaders.dart';
import 'package:dashr_runner_mobile/features/authentication/screens/login/login.dart';
import 'package:dashr_runner_mobile/utils/constants/api_constants.dart';
import 'package:dashr_runner_mobile/utils/helpers/network_manager.dart';
import 'package:dashr_runner_mobile/utils/http/http_client.dart';

class SignupController extends GetxController {
  static SignupController get instance => Get.find();

  GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();
  final deviceStorage = GetStorage("setup");
  final email = TextEditingController();
  final password = TextEditingController();
  final phonenumber = TextEditingController();
  final fullname = TextEditingController();

  final isLoading = false.obs;

  @override
  void onClose() {
    email.dispose();
    super.onClose();
  }

  Future<Map<String, String>> getLocationFromIP() async {
    final response = await http.get(Uri.parse('http://ip-api.com/json'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      var longitude = data['lon']?.toString() ?? "";
      var latitude = data['lat']?.toString() ?? "";
      return {"latitude": latitude, "longitude": longitude};
    } else {
      throw Exception('Failed to get location from IP');
    }
  }

  Future signup() async {
    final isConnected = await NetworkManager.instance.isConnected();
    if (!isConnected) {
      APPLoaders.errorSnackBar(
        title: "No Connection",
        message: "Please check your internet connection.",
      );
      return;
    }

    if (!signupFormKey.currentState!.validate()) {
      APPLoaders.errorSnackBar(
        title: "Invalid Input",
        message: "Please enter a valid email address.",
      );
      return;
    }

    try {
      isLoading.value = true;

      final body = {
        "email": email.text.trim(),
        "password": password.text.trim(),
        "phonenumber": phonenumber.text.trim(),
        "role": "runner",
        "fullname": fullname.text.trim(),
      };

      final res = await APPHttpHelper.post(
        APIConstants.registrationendpoint,
        "",
        body,
      );

      if (res["status"] == "success") {
        APPLoaders.successSnackBar(
          title: "Success",
          message: "Your account has been created successfully",
        );

        Get.offAll(
          transition: Transition.leftToRight,
          duration: const Duration(milliseconds: 300),
          () => const LoginScreen(),
        );
      } else if (res["status"] == "error") {
        isLoading.value = false;
        APPLoaders.errorSnackBar(
          title: "Registration Failed",
          message: res["message"] ?? "Unknown error occurred.",
        );
      } else {
        isLoading.value = false;
        APPLoaders.errorSnackBar(
          title: "Registration Failed",
          message: res["error"] ?? "Unknown error occurred.",
        );
      }
    } catch (exception, stackTrace) {
      isLoading.value = false;
      debugPrint("Signup error: $exception\n$stackTrace");
      APPLoaders.errorSnackBar(
        title: "Oh snap!",
        message: exception.toString(),
      );
    }
  }
}
