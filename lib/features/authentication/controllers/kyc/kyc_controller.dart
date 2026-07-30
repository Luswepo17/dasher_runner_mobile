import 'dart:convert';
import 'dart:io';
import 'package:dashr_runner_mobile/utils/constants/api_constants.dart';
import 'package:dashr_runner_mobile/common/widgets/loaders/loaders.dart';
import 'package:dashr_runner_mobile/utils/helpers/permission_manager.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dashr_runner_mobile/individual_nav_menu.dart';
import 'package:permission_handler/permission_handler.dart';

class KYCDocument {
  String documentType;
  String expiryDate;
  String documentNumber;
  File? file;

  KYCDocument({
    required this.documentType,
    required this.expiryDate,
    required this.documentNumber,
    this.file,
  });

  Map<String, dynamic> toJson() => {
    "document_type": documentType,
    "expiry_date": expiryDate,
    "document_number": documentNumber,
  };
}

class KYCController extends GetxController {
  static KYCController get instance => Get.find();

  final deviceStorage = GetStorage();
  final isLoading = false.obs;
  final kycStatus = "".obs;

  @override
  void onInit() {
    super.onInit();
    kycStatus.value = deviceStorage.read("kyc_status") ?? "not_submitted";
  }

  // Form Fields
  final dobController = TextEditingController();
  final nationalityController = TextEditingController();
  final addressController = TextEditingController();

  // Files
  final selfieImage = Rx<File?>(null);
  final kycDocuments = <KYCDocument>[].obs;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickSelfie() async {
    final hasPermission = await APPPermissionManager.checkPermission(
      Permission.camera,
    );
    if (!hasPermission) {
      APPLoaders.errorSnackBar(
        title: "Permission Denied",
        message: "Camera permission is required to take a selfie.",
      );
      return;
    }

    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        selfieImage.value = File(image.path);
      }
    } catch (e) {
      APPLoaders.errorSnackBar(
        title: "Error",
        message: "Could not open camera: $e",
      );
    }
  }

  Future<void> addDocument() async {
    // Check permissions based on Android version
    Permission permissionToRequest = Permission.storage;
    if (Platform.isAndroid) {
      // Check for Android 13+ (API 33+)
      // In Dart, we can't easily check API level without a plugin, but we can try to request both or use the manager
      bool hasPhotos = await APPPermissionManager.checkPermission(
        Permission.photos,
      );
      bool hasStorage = await APPPermissionManager.checkPermission(
        Permission.storage,
      );

      if (!hasPhotos && !hasStorage) {
        APPLoaders.errorSnackBar(
          title: "Permission Denied",
          message: "Storage permission is required to select documents.",
        );
        return;
      }
    } else {
      bool hasPermission = await APPPermissionManager.checkPermission(
        Permission.storage,
      );
      if (!hasPermission) {
        APPLoaders.errorSnackBar(
          title: "Permission Denied",
          message: "Storage permission is required to select documents.",
        );
        return;
      }
    }

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        kycDocuments.add(
          KYCDocument(
            documentType: "passport",
            expiryDate: "2030-01-01",
            documentNumber: "A${DateTime.now().millisecond}",
            file: File(result.files.single.path!),
          ),
        );
      }
    } catch (e) {
      print("FilePicker Error: $e");
      APPLoaders.errorSnackBar(
        title: "Picker Error",
        message:
            "Could not open file picker. Please ensure permissions are granted.",
      );
    }
  }

  Future<void> submitKYC() async {
    if (dobController.text.isEmpty ||
        nationalityController.text.isEmpty ||
        addressController.text.isEmpty) {
      APPLoaders.errorSnackBar(
        title: "Error",
        message: "Please fill in all fields.",
      );
      return;
    }

    if (selfieImage.value == null) {
      APPLoaders.errorSnackBar(
        title: "Error",
        message: "Please take a selfie for verification.",
      );
      return;
    }

    if (kycDocuments.isEmpty) {
      APPLoaders.errorSnackBar(
        title: "Error",
        message: "Please add at least one identification document.",
      );
      return;
    }

    try {
      isLoading.value = true;
      final String token = deviceStorage.read("token") ?? "";
      final String userId = deviceStorage.read("user_id") ?? "";

      if (userId.isEmpty) {
        APPLoaders.errorSnackBar(
          title: "Error",
          message: "User ID not found. Please log in again.",
        );
        return;
      }

      // Prepare KYC JSON
      final kycData = {
        "user_id": userId,
        "date_of_birth": dobController.text.trim(),
        "nationality": nationalityController.text.trim(),
        "address": addressController.text.trim(),
        "documents": kycDocuments.map((doc) => doc.toJson()).toList(),
      };

      dio.Dio httpClient = dio.Dio();

      // Prepare Multipart Form Data
      dio.FormData formData = dio.FormData.fromMap({
        "kyc": json.encode(kycData),
      });

      // Add Selfie Image
      formData.files.add(
        MapEntry(
          "image",
          await dio.MultipartFile.fromFile(
            selfieImage.value!.path,
            filename: "selfie.png",
          ),
        ),
      );

      // Add Documents
      for (var doc in kycDocuments) {
        if (doc.file != null) {
          formData.files.add(
            MapEntry(
              "documents",
              await dio.MultipartFile.fromFile(
                doc.file!.path,
                filename: "${doc.documentType}.png",
              ),
            ),
          );
        }
      }

      final response = await httpClient.post(
        "${APIConstants.baseUrl}/${APIConstants.kycEndpoint}",
        data: formData,
        options: dio.Options(
          headers: {
            "Authorization": "Bearer $token",
            "Accept": "application/json",
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        deviceStorage.write("kyc_status", "pending");
        kycStatus.value = "pending";
        APPLoaders.successSnackBar(
          title: "Success",
          message: "KYC submitted successfully!",
        );
      } else {
        APPLoaders.errorSnackBar(
          title: "Failed",
          message: response.data["message"] ?? "Submission failed",
        );
      }
    } catch (e) {
      APPLoaders.errorSnackBar(title: "Error", message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
