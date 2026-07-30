import 'dart:async';
import 'dart:convert';
import 'package:dashr_runner_mobile/utils/constants/api_constants.dart';
import 'package:dashr_runner_mobile/utils/http/http_client.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:dashr_runner_mobile/common/widgets/loaders/loaders.dart';

class MechanicRequestController extends GetxController {
  static MechanicRequestController get instance => Get.find();

  final deviceStorage = GetStorage();
  WebSocketChannel? _channel;
  final RxList<Map<String, dynamic>> nearbyRequests =
      <Map<String, dynamic>>[].obs;
  final RxMap<String, dynamic> activeJob = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> jobHistory = <Map<String, dynamic>>[].obs;
  final RxBool isOnline = false.obs;
  final RxBool isLoadingHistory = false.obs;

  @override
  void onInit() {
    super.onInit();

    Future.delayed(Duration.zero, () {
      _loadActiveJob();
      fetchJobHistory();
    });
  }

  void _loadActiveJob() {
    final savedJob = deviceStorage.read("active_job");
    if (savedJob != null) {
      activeJob.value = Map<String, dynamic>.from(savedJob);
    }
  }

  void toggleOnline() {
    isOnline.value = !isOnline.value;
    if (isOnline.value) {
      connectToWebSocket();
    } else {
      disconnectWebSocket();
    }
  }

  void connectToWebSocket() {
    final String? token = deviceStorage.read("token");
    final String? userID = deviceStorage.read("user_id");

    if (token == null || userID == null) {
      APPLoaders.errorSnackBar(
        title: "Error",
        message: "User not authenticated",
      );
      isOnline.value = false;
      return;
    }

    final wsUrl = Uri.parse(
      "${APIConstants.wsUrl}?user_id=$userID&role=mechanic",
    );

    try {
      _channel = WebSocketChannel.connect(wsUrl);

      _channel!.stream.listen(
        (message) {
          final data = json.decode(message);
          handleNotification(data);
        },
        onError: (error) {
          print("WebSocket Error: $error");
          isOnline.value = false;
        },
        onDone: () {
          print("WebSocket Closed");
          isOnline.value = false;
        },
      );
    } catch (e) {
      print("Could not connect to WebSocket: $e");
      isOnline.value = false;
    }
  }

  void disconnectWebSocket() {
    _channel?.sink.close();
    _channel = null;
    nearbyRequests.clear();
  }

  void handleNotification(Map<String, dynamic> notification) {
    final type = notification['type'];
    final payload = notification['payload'];

    if (type == 'new_request') {
      // Add to nearby requests if not already there
      if (!nearbyRequests.any(
        (req) => req['request_id'] == payload['request_id'],
      )) {
        nearbyRequests.add(payload);
        APPLoaders.successSnackBar(
          title: "New Request Nearby!",
          message: "${payload['service_name']} - ${payload['vehicle_name']}",
        );
      }
    } else if (type == 'offer_accepted') {
      // Normalize keys
      final normalizedPayload = {
        'id': payload['id'],
        'service_name': payload['service_name'] ?? payload['serviceName'],
        'vehicle_name': payload['vehicle_name'] ?? payload['vehicleName'],
        'latitude': payload['latitude'],
        'longitude': payload['longitude'],
        'price': payload['price'],
      };
      activeJob.value = normalizedPayload;
      deviceStorage.write("active_job", normalizedPayload);
      APPLoaders.successSnackBar(
        title: "Offer Accepted!",
        message: "A user has accepted your offer. Check your active jobs.",
      );
    }
  }

  Future<void> completeJob(String jobId) async {
    try {
      print("Completing job with ID: $jobId");
      print("Token: ${deviceStorage.read("token")}");
      final token = deviceStorage.read("token") ?? "";
      final response = await APPHttpHelper.post(
        APIConstants.completeJobEndpoint,
        token,
        {"request_id": jobId},
      );

      if (response['status'] == 'success') {
        activeJob.clear();
        deviceStorage.remove("active_job");
        fetchJobHistory(); // Refresh history
        APPLoaders.successSnackBar(
          title: "Success",
          message: "Job marked as completed",
        );
      } else {
        APPLoaders.errorSnackBar(
          title: "Failed",
          message: response['message'] ?? "Could not complete job",
        );
      }
    } catch (e) {
      APPLoaders.errorSnackBar(title: "Error", message: e.toString());
    }
  }

  Future<void> submitOffer({
    required String requestId,
    required double price,
    required String estimatedTime,
    String note = "",
  }) async {
    try {
      final String? token = deviceStorage.read("token");
      final String? mechanicId = deviceStorage.read("user_id");

      final response = await APPHttpHelper.post(
        APIConstants.makeOfferEndpoint,
        token ?? "",
        {
          "request_id": requestId,
          "mechanic_id": mechanicId,
          "price": price,
          "estimated_time": estimatedTime,
          "note": note,
        },
      );

      if (response['status'] == 'success') {
        APPLoaders.successSnackBar(
          title: "Success",
          message: "Offer submitted successfully",
        );
        // Remove from nearby requests since offer is made
        nearbyRequests.removeWhere((req) => req['request_id'] == requestId);
      } else {
        APPLoaders.errorSnackBar(
          title: "Failed",
          message: response['message'] ?? "Could not submit offer",
        );
      }
    } catch (e) {
      APPLoaders.errorSnackBar(title: "Error", message: e.toString());
    }
  }

  Future<void> fetchJobHistory() async {
    try {
      isLoadingHistory.value = true;
      final String? token = deviceStorage.read("token");
      final String? userID = deviceStorage.read("user_id");

      final response = await APPHttpHelper.get(
        "${APIConstants.mechanicHistoryEndpoint}?user_id=$userID",
        token ?? "",
      );

      if (response['status'] == 'success') {
        final List<dynamic> history = response['history'] ?? [];
        jobHistory.assignAll(
          history.map((e) => Map<String, dynamic>.from(e)).toList(),
        );
      }
    } catch (e) {
      print("Error fetching history: $e");
    } finally {
      isLoadingHistory.value = false;
    }
  }

  @override
  void onClose() {
    disconnectWebSocket();
    super.onClose();
  }
}
