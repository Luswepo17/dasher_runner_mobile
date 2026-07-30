import 'package:dashr_runner_mobile/common/containers/app_rounded_container.dart';
import 'package:dashr_runner_mobile/features/authentication/controllers/sign_in/sign_in_controller.dart';
import 'package:dashr_runner_mobile/features/authentication/screens/login/login.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/utils/constants/sizes.dart';
import 'package:dashr_runner_mobile/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Settings",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: APPSizes.defaultSpace,
          ),
          child: Column(
            children: [
              _SettingTile(icon: Icons.person, title: "Profile", onTap: () {}),
              SizedBox(height: APPSizes.spaceBtwItem),
              _SettingTile(
                icon: Icons.location_on,
                title: "My Location",
                onTap: () {},
              ),
              SizedBox(height: APPSizes.spaceBtwItem),
              _SettingTile(
                icon: Icons.notifications,
                title: "Notifications",
                onTap: () {},
              ),
              SizedBox(height: APPSizes.spaceBtwItem),
              _SettingTile(
                icon: Icons.settings,
                title: "Settings",
                onTap: () {},
              ),
              SizedBox(height: APPSizes.spaceBtwItem),
              _SettingTile(
                icon: Icons.logout,
                title: "Logout",
                onTap: () {
                  _showLogoutConfirmationDialog();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutConfirmationDialog() {
    showGeneralDialog(
      context: Get.context!,
      barrierDismissible: true,
      barrierLabel: 'Logout Confirmation',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(APPSizes.defaultSpace),
              margin: const EdgeInsets.symmetric(
                horizontal: APPSizes.spaceBtwItem,
              ),
              decoration: BoxDecoration(
                color: APPHelperFunctions.isDarkMode(context)
                    ? APPColors.dark
                    : Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Confirm Logout',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: APPSizes.spaceBtwSections),
                  Text(
                    'Are you sure you want to logout?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: APPSizes.spaceBtwSections),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SizedBox(
                        height: 55,
                        width: 100,
                        child: ElevatedButton(
                          onPressed: () => Get.back(),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            side: const BorderSide(
                              width: 0,
                              color: Colors.transparent,
                            ),
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('No'),
                        ),
                      ),
                      SizedBox(
                        height: 55,
                        width: 100,
                        child: ElevatedButton(
                          onPressed: () {
                            Get.back();
                            _handleLogout();
                          },
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            side: const BorderSide(
                              width: 0,
                              color: Colors.transparent,
                            ),
                            backgroundColor: Colors.green,
                          ),
                          child: const Text('Yes'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1), // Start the animation from the bottom
            end: Offset.zero, // Slide to the center
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  void _handleLogout() {
    final deviceStorage = GetStorage();
    final signinController = SigninController.instance;

    deviceStorage.erase();
    signinController.email.clear();
    signinController.password.clear();
    signinController.isLoading.value = false;
    // Workmanager().cancelAll();
    // Display a snackbar or any success message here
    Get.offAll(() => const LoginScreen());
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _SettingTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return APPRoundedContainer(
      showBorder: true,
      child: ListTile(onTap: onTap, leading: Icon(icon), title: Text(title)),
    );
  }
}
