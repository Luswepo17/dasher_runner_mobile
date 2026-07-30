import 'dart:async';

import 'package:dashr_runner_mobile/utils/constants/api_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get_storage/get_storage.dart';
import 'package:latlong2/latlong.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/features/Home/controllers/mechanic_request_controller.dart';

import '../../../../utils/http/http_client.dart';

class ActiveJobScreen extends StatefulWidget {
  final Map<String, dynamic> jobData;

  const ActiveJobScreen({super.key, required this.jobData});

  @override
  State<ActiveJobScreen> createState() => _ActiveJobScreenState();
}

class _ActiveJobScreenState extends State<ActiveJobScreen> {
  LatLng? _currentMechanicLocation;
  late LatLng _userLocation;
  final MapController _mapController = MapController();
  Timer? _locationTimer;

  @override
  void initState() {
    super.initState();
    _userLocation = LatLng(
      double.parse(widget.jobData['latitude'] ?? "0.0"),
      double.parse(widget.jobData['longitude'] ?? "0.0"),
    );
    _getCurrentLocation();

    // Start periodic location updates
    _locationTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _getCurrentLocation();
      _sendLocationToBackend();
    });
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> _sendLocationToBackend() async {
    if (_currentMechanicLocation == null) return;

    try {
      final token = GetStorage().read("token") ?? "";
      final response =
          await APPHttpHelper.post(APIConstants.mechanicTrackLocation, token, {
            "request_id": widget.jobData['id'],
            "latitude": _currentMechanicLocation!.latitude,
            "longitude": _currentMechanicLocation!.longitude,
          });
      debugPrint(response.toString());
      if (response['status'] == "success") {
        debugPrint("Location sent successfully");
      } else {
        debugPrint("Failed to send location");
      }
    } catch (e) {
      debugPrint("Failed to send location: $e");
    }
  }

  Future<void> _getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _currentMechanicLocation = LatLng(position.latitude, position.longitude);
    });
  }

  Future<void> _launchNavigation() async {
    final url =
        'https://www.google.com/maps/dir/?api=1&destination=${_userLocation.latitude},${_userLocation.longitude}&travelmode=driving';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Active Job"),
        actions: [
          IconButton(
            onPressed: _launchNavigation,
            icon: const Icon(Iconsax.map_1, color: APPColors.primary),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map View
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: _userLocation, initialZoom: 14),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.dashr_mobile.mechanic',
              ),
              MarkerLayer(
                markers: [
                  // User Location Marker
                  Marker(
                    point: _userLocation,
                    width: 60,
                    height: 60,
                    child: const Icon(
                      Icons.person_pin_circle,
                      color: Colors.blue,
                      size: 45,
                    ),
                  ),
                  // Mechanic Location Marker
                  if (_currentMechanicLocation != null)
                    Marker(
                      point: _currentMechanicLocation!,
                      width: 60,
                      height: 60,
                      child: const Icon(
                        Icons.car_repair,
                        color: APPColors.primary,
                        size: 40,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Job Info Overlay
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: APPColors.primary,
                          child: Icon(Iconsax.user, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.jobData['service_name'] ?? "Repair Job",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                widget.jobData['vehicle_name'] ??
                                    "Unknown Vehicle",
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "K${widget.jobData['price']}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _launchNavigation,
                            icon: const Icon(Iconsax.routing),
                            label: const Text("Navigate"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Get.defaultDialog(
                                title: "Complete Job",
                                middleText:
                                    "Are you sure you have finished this job?",
                                textConfirm: "Yes",
                                textCancel: "No",
                                confirmTextColor: Colors.white,
                                onConfirm: () {
                                  _completeJob(widget.jobData['id']);
                                  // Close screen
                                },
                              );
                            },
                            child: const Text("Complete"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _completeJob(String requestId) async {
    try {
      await MechanicRequestController.instance.completeJob(requestId);
      Get.back(); // Close dialog
      Get.back(); // Close screen
    } catch (e) {
      debugPrint("Failed to complete job: $e");
    }
  }
}
