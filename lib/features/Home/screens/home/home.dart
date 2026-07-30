import 'package:dashr_runner_mobile/features/Home/screens/job_detail/job_detail.dart';
import 'package:dashr_runner_mobile/features/Home/screens/request_detail/request_detail.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:dashr_runner_mobile/utils/constants/sizes.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/utils/helpers/helper_functions.dart';
import 'package:dashr_runner_mobile/features/Home/controllers/mechanic_request_controller.dart';
import 'package:dashr_runner_mobile/features/Home/screens/active_job/active_job.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MechanicRequestController());
    final dark = APPHelperFunctions.isDarkMode(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("dashr_mobile Mechanic"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Nearby Requests", icon: Icon(Iconsax.radar)),
              Tab(text: "Job History", icon: Icon(Iconsax.task)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildNearbyTab(context, controller),
            _buildHistoryTab(context, controller),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyTab(
    BuildContext context,
    MechanicRequestController controller,
  ) {
    return RefreshIndicator(
      onRefresh: () async =>
          controller.isOnline.value ? controller.connectToWebSocket() : null,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(APPSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Active Job Card
            Obx(() {
              if (controller.activeJob.isEmpty) return const SizedBox.shrink();
              return Card(
                color: APPColors.primary.withOpacity(0.1),
                child: ListTile(
                  leading: const Icon(Iconsax.car, color: APPColors.primary),
                  title: const Text(
                    "Current Active Job",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "${controller.activeJob['service_name']} - ${controller.activeJob['vehicle_name']}",
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => Get.to(
                      () => ActiveJobScreen(jobData: controller.activeJob),
                    ),
                    child: const Text("Track"),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            // Online Toggle
            Obx(
              () => Card(
                color: controller.isOnline.value
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                child: ListTile(
                  leading: Icon(
                    controller.isOnline.value
                        ? Iconsax.status
                        : Iconsax.status5,
                    color: controller.isOnline.value
                        ? Colors.green
                        : Colors.red,
                  ),
                  title: Text(
                    controller.isOnline.value
                        ? "You are Online"
                        : "You are Offline",
                  ),
                  trailing: Switch(
                    value: controller.isOnline.value,
                    onChanged: (v) => controller.toggleOnline(),
                    activeColor: Colors.green,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              "Nearby Requests",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),

            Obx(() {
              if (!controller.isOnline.value) {
                return const Center(child: Text("Go online to see requests"));
              }
              if (controller.nearbyRequests.isEmpty) {
                return const Center(
                  child: Text("No requests nearby at the moment"),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.nearbyRequests.length,
                itemBuilder: (_, index) {
                  final request = controller.nearbyRequests[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        request['service_name'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "${request['vehicle_name']} - K${request['price']}",
                      ),
                      trailing: const Icon(Iconsax.arrow_right_3),
                      onTap: () =>
                          Get.to(() => RequestDetailScreen(request: request)),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTab(
    BuildContext context,
    MechanicRequestController controller,
  ) {
    return Obx(() {
      if (controller.isLoadingHistory.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.jobHistory.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Iconsax.task, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                "No past jobs found",
                style: TextStyle(color: Colors.grey),
              ),
              TextButton(
                onPressed: () => controller.fetchJobHistory(),
                child: const Text("Refresh"),
              ),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.jobHistory.length,
        itemBuilder: (_, index) {
          final job = controller.jobHistory[index];

          final status = job['status'];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              onTap: () {
                // navigate to job details
                status == "accepted"
                    ? Get.to(
                        () => ActiveJobScreen(
                          jobData: {
                            'latitude': job['latitude'],
                            'longitude': job['longitude'],
                            'service_name': job['service_name'],
                            'vehicle_name': job['vehicle_name'],
                            'price': job['price'],
                          },
                        ),
                      )
                    : Get.to(
                        () => JobDetailScreen(
                          jobData: {
                            'service_name': job['service_name'],
                            'vehicle_name': job['vehicle_name'],
                            'price': job['price'],
                            'status': job['status'],
                            'latitude': job['latitude'],
                            'longitude': job['longitude'],
                          },
                        ),
                      );
              },
              tileColor: APPHelperFunctions.isDarkMode(context)
                  ? APPColors.dark
                  : Colors.white,
              leading: Icon(
                status == 'completed'
                    ? Iconsax.tick_circle
                    : status == 'accepted'
                    ? Iconsax.note_2
                    : Iconsax.close_circle,
                color: status == 'completed'
                    ? Colors.green
                    : status == 'accepted'
                    ? Colors.blue
                    : Colors.orange,
              ),
              title: Text(
                job['service_name'] ?? "Repair",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("${job['vehicle_name']} • K${job['price']}"),
              trailing: Text(
                job['status'].toString().capitalizeFirst!,
                style: TextStyle(
                  color: status == 'completed'
                      ? Colors.green
                      : status == 'accepted'
                      ? Colors.blue
                      : Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      );
    });
  }
}
