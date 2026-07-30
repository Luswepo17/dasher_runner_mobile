import 'package:dashr_runner_mobile/features/authentication/screens/login/login.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dashr_runner_mobile/features/authentication/controllers/kyc/kyc_controller.dart';
import 'package:dashr_runner_mobile/utils/constants/sizes.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/utils/helpers/helper_functions.dart';
import 'package:iconsax/iconsax.dart';

class KYCScreen extends StatelessWidget {
  const KYCScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(KYCController());
    final dark = APPHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Verify Identity"), centerTitle: true),
      body: Obx(() {
        if (controller.kycStatus.value == "pending") {
          return _buildPendingView(context);
        }

        return _buildFormView(context, controller, dark);
      }),
    );
  }

  Widget _buildPendingView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(APPSizes.defaultSpace),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Iconsax.clock, size: 80, color: APPColors.primary),
          const SizedBox(height: APPSizes.spaceBtwSections),
          Text(
            "Verification Pending",
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: APPSizes.spaceBtwItem),
          Text(
            "Your identity verification is currently being reviewed by our team. This process usually takes 24-48 hours.",
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: APPSizes.spaceBtwSections),
          const Card(
            color: APPColors.softgrey,
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Iconsax.info_circle, color: APPColors.primary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "You will be notified once your account is verified. You'll then be able to start receiving requests.",
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: APPSizes.spaceBtwSections),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Get.offAll(() => LoginScreen()),
              child: const Text("Go Back"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView(
    BuildContext context,
    KYCController controller,
    bool dark,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(APPSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Identity Verification",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: APPSizes.sm),

          // Show rejection message if applicable
          if (controller.kycStatus.value == "rejected")
            Container(
              margin: const EdgeInsets.only(bottom: APPSizes.spaceBtwItem),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red),
              ),
              child: const Row(
                children: [
                  Icon(Iconsax.danger, color: Colors.red),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Your previous verification was rejected. Please review your details and resubmit.",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Text(
            "To ensure the safety of our users, we need to verify your identity before you can start receiving mechanic requests.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: APPSizes.spaceBtwSections),

          // Form Fields
          Form(
            child: Column(
              children: [
                TextFormField(
                  controller: controller.dobController,
                  decoration: const InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    labelText: "Date of Birth (YYYY-MM-DD)",
                    prefixIcon: Icon(Iconsax.calendar),
                  ),
                ),
                const SizedBox(height: APPSizes.spaceBtwInputFields),
                TextFormField(
                  controller: controller.nationalityController,
                  decoration: const InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    labelText: "Nationality",
                    prefixIcon: Icon(Iconsax.global),
                  ),
                ),
                const SizedBox(height: APPSizes.spaceBtwInputFields),
                TextFormField(
                  controller: controller.addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    labelText: "Residential Address",
                    prefixIcon: Icon(Iconsax.location),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: APPSizes.spaceBtwSections),

          // Selfie Section
          Text("Profile Photo", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: APPSizes.spaceBtwItem),
          Obx(
            () => GestureDetector(
              onTap: controller.pickSelfie,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: dark ? APPColors.darkerGrey : APPColors.softgrey,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: APPColors.grey),
                ),
                child: controller.selfieImage.value == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.camera, size: 40),
                          Text("Tap to take a selfie"),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          controller.selfieImage.value!,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: APPSizes.spaceBtwSections),

          // Documents Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Verification Documents",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: controller.addDocument,
                icon: const Icon(Iconsax.add_square, color: APPColors.primary),
              ),
            ],
          ),
          const SizedBox(height: APPSizes.spaceBtwItem),
          Obx(
            () => controller.kycDocuments.isEmpty
                ? Center(
                    child: Text(
                      "No documents added yet.",
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.kycDocuments.length,
                    itemBuilder: (context, index) {
                      final doc = controller.kycDocuments[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Iconsax.document_text),
                          title: Text(doc.documentType.toUpperCase()),
                          subtitle: Text(doc.documentNumber),
                          trailing: IconButton(
                            icon: const Icon(
                              Iconsax.trash,
                              color: Colors.red,
                              size: 20,
                            ),
                            onPressed: () =>
                                controller.kycDocuments.removeAt(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          const SizedBox(height: APPSizes.spaceBtwSections),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: Obx(
              () => ElevatedButton(
                onPressed: controller.isLoading.value
                    ? null
                    : controller.submitKYC,
                child: controller.isLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text("Submit Verification"),
              ),
            ),
          ),
          const SizedBox(height: APPSizes.spaceBtwSections),
        ],
      ),
    );
  }
}
