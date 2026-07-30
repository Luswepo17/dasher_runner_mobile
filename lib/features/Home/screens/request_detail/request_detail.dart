import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dashr_runner_mobile/utils/constants/sizes.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/utils/helpers/helper_functions.dart';
import 'package:dashr_runner_mobile/features/Home/controllers/mechanic_request_controller.dart';

class RequestDetailScreen extends StatefulWidget {
  final Map<String, dynamic> request;

  const RequestDetailScreen({super.key, required this.request});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  LatLng? _currentMechanicLocation;
  late LatLng _userLocation;
  double? _distance;

  @override
  void initState() {
    super.initState();
    _userLocation = LatLng(
      double.parse(widget.request['latitude'] ?? "0.0"),
      double.parse(widget.request['longitude'] ?? "0.0"),
    );
    _calculateDistance();
  }

  Future<void> _calculateDistance() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentMechanicLocation = LatLng(
          position.latitude,
          position.longitude,
        );
        _distance = const Distance().as(
          LengthUnit.Kilometer,
          _currentMechanicLocation!,
          _userLocation,
        );
      });
    } catch (e) {
      debugPrint("Error getting location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = MechanicRequestController.instance;
    final dark = APPHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Request Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(APPSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: dark ? APPColors.darkerGrey : APPColors.softgrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Iconsax.setting_5,
                    size: 40,
                    color: APPColors.primary,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.request['service_name'],
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          "Vehicle: ${widget.request['vehicle_name']}",
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: APPSizes.spaceBtwSections),

            // Description
            Text("Description", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              widget.request['service_description'] ??
                  widget.request['description'] ??
                  "No additional description provided.",
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: APPSizes.spaceBtwSections),

            // Map Section
            Text(
              "User Location",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: APPColors.grey),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: _userLocation,
                    initialZoom: 14,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.dashr_mobile.mechanic',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _userLocation,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                        if (_currentMechanicLocation != null)
                          Marker(
                            point: _currentMechanicLocation!,
                            width: 40,
                            height: 40,
                            child: const Icon(
                              Icons.my_location,
                              color: Colors.blue,
                              size: 30,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_distance != null)
              Row(
                children: [
                  const Icon(
                    Iconsax.routing,
                    size: 18,
                    color: APPColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Distance: ${_distance!.toStringAsFixed(1)} km away from you",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: APPColors.primary,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: APPSizes.spaceBtwSections),

            // Price/Budget
            Card(
              child: ListTile(
                leading: const Icon(Iconsax.money, color: Colors.green),
                title: const Text("User's Budget"),
                trailing: Text(
                  "K${widget.request['price']}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            ),
            const SizedBox(height: APPSizes.spaceBtwSections),

            // Bid Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () =>
                    _showOfferBottomSheet(context, controller, widget.request),
                child: const Text("Place a Bid"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOfferBottomSheet(
    BuildContext context,
    MechanicRequestController controller,
    Map<String, dynamic> request,
  ) {
    final formKey = GlobalKey<FormState>();
    final TextEditingController priceController = TextEditingController(
      text: request['price'].toString(),
    );
    final TextEditingController timeController = TextEditingController(
      text: "15 mins",
    );
    final TextEditingController noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: BoxDecoration(
          color: APPHelperFunctions.isDarkMode(context)
              ? APPColors.darkerGrey
              : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Submit Your Offer",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Your Price (K)",
                  prefixIcon: Icon(Icons.payments),
                ),
                validator: (v) => v!.isEmpty ? "Enter price" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: timeController,
                decoration: const InputDecoration(
                  labelText: "Est. Arrival Time",
                  prefixIcon: Icon(Iconsax.timer),
                ),
                validator: (v) => v!.isEmpty ? "Enter time" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: noteController,
                decoration: const InputDecoration(
                  labelText: "Note (Optional)",
                  prefixIcon: Icon(Icons.note_add),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      controller.submitOffer(
                        requestId: request['request_id'],
                        price: double.parse(priceController.text),
                        estimatedTime: timeController.text,
                        note: noteController.text,
                      );
                      Get.back(); // Close bottom sheet
                      Get.back(); // Close detail screen
                    }
                  },
                  child: const Text("Send Offer"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
