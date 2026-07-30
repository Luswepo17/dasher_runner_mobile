import 'package:dashr_runner_mobile/features/Home/screens/home/home.dart';
import 'package:dashr_runner_mobile/features/Home/screens/home/settings/settings.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax/iconsax.dart';

class IndividualNavigationMenu extends StatefulWidget {
  const IndividualNavigationMenu({super.key});

  @override
  State<IndividualNavigationMenu> createState() =>
      _IndividualNavigationMenuState();
}

class _IndividualNavigationMenuState extends State<IndividualNavigationMenu> {
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(IndividualNavigationController());
    final darkMode = APPHelperFunctions.isDarkMode(context);

    return Scaffold(
      bottomNavigationBar: Obx(
        () => NavigationBar(
          height: 80,
          elevation: 0,
          backgroundColor: darkMode ? APPColors.black : Colors.white,
          indicatorColor: darkMode
              ? APPColors.white.withValues(alpha: 0.1)
              : APPColors.black.withValues(alpha: 0.1),
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) =>
              controller.selectedIndex.value = index,
          destinations: controller.destinations,
        ),
      ),
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
    );
  }
}

class IndividualNavigationController extends GetxController {
  final Rx<int> selectedIndex = 0.obs;
  void resetIndex() => selectedIndex.value = 0;
  final deviceStorage = GetStorage();

  late List<Widget> screens;
  late List<NavigationDestination> destinations;

  @override
  void onInit() {
    super.onInit();

    // final userType = deviceStorage.read("userType");

    // Initialize screens list
    screens = [const HomeScreen(), const SettingsScreen()];

    // // Initialize destinations list
    destinations = [
      const NavigationDestination(icon: Icon(Iconsax.home), label: 'Home'),
      const NavigationDestination(
        icon: Icon(Icons.settings_rounded),
        label: 'Settings',
      ),
    ];
  }
}
