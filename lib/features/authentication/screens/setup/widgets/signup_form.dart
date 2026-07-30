import 'package:dashr_runner_mobile/features/authentication/controllers/signup/signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax/iconsax.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/utils/constants/sizes.dart';
import 'package:dashr_runner_mobile/utils/validators/validation.dart';

class SignupForm extends StatefulWidget {
  const SignupForm({super.key});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final GetStorage storage = GetStorage();
  bool _obscurePassword =
      true; // Added internal visibility handler for cleaner form UX

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SignupController());

    // Helper constructor to avoid heavy code bloat on multiple identical input decorations
    InputDecoration buildPremiumInputDecoration({
      required String label,
      required String hint,
      required IconData prefixIcon,
      Widget? suffix,
    }) {
      return InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: APPColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
        hintText: hint,
        hintStyle: const TextStyle(
          color: APPColors.grey,
          fontSize: APPSizes.md,
        ),
        prefixIcon: Icon(prefixIcon, color: APPColors.darkGrey),
        suffixIcon: suffix,
        filled: true,
        fillColor: APPColors.lightgrey, // Soft interior field backdrop
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: APPColors.borderPrimary,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: APPColors.primary,
            width: 1.5,
          ), // Vibrant Emerald Glow
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: APPColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: APPColors.error, width: 1.5),
        ),
      );
    }

    return Form(
      key: controller.signupFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Runner Credentials",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: APPColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // 1. Full Name Field
          TextFormField(
            controller: controller.fullname,
            validator: (value) =>
                APPValidator.validateEmptyText("Fullname is required", value),
            keyboardType: TextInputType.text,
            style: const TextStyle(
              color: APPColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: buildPremiumInputDecoration(
              label: "Full Name",
              hint: "Ex. John Doe",
              prefixIcon: Iconsax.user,
            ),
          ),
          const SizedBox(height: APPSizes.spaceBtwInputFields),

          // 2. Email Field
          TextFormField(
            controller: controller.email,
            validator: (value) => APPValidator.validateEmail(value),
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(
              color: APPColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: buildPremiumInputDecoration(
              label: "Email Address",
              hint: "johndoe@gmail.com",
              prefixIcon: Iconsax.direct_right,
            ),
          ),
          const SizedBox(height: APPSizes.spaceBtwInputFields),

          // 3. Password Field (With toggleable suffix helper visibility built-in)
          TextFormField(
            controller: controller.password,
            validator: (value) =>
                APPValidator.validateEmptyText("Password is required", value),
            obscureText: _obscurePassword,
            style: const TextStyle(
              color: APPColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: buildPremiumInputDecoration(
              label: "Password",
              hint: "••••••••",
              prefixIcon: Iconsax.password_check,
              suffix: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? Iconsax.eye_slash : Iconsax.eye,
                  color: APPColors.darkGrey,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(height: APPSizes.spaceBtwInputFields),

          // 4. Phone Number Field
          TextFormField(
            controller: controller.phonenumber,
            validator: (value) => APPValidator.validateEmptyText(
              "Phone Number is required",
              value,
            ),
            keyboardType: TextInputType.phone,
            style: const TextStyle(
              color: APPColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: buildPremiumInputDecoration(
              label: "Phone Number",
              hint: "Ex. 0971234567",
              prefixIcon: Iconsax.call,
            ),
          ),
          const SizedBox(height: 28),

          // 5. High-Fidelity Loading Action Button
          Obx(
            () => SizedBox(
              width: double.infinity,
              height:
                  54, // Set structured uniform height matching main CTA look
              child: ElevatedButton(
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.signup(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: APPColors.primary,
                  disabledBackgroundColor: APPColors.primary.withAlpha(
                    (0.7 * 255).toInt(),
                  ),
                  elevation: 2,
                  shadowColor: APPColors.primary.withAlpha((0.4 * 255).toInt()),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: controller.isLoading.value
                    ? LoadingAnimationWidget.threeArchedCircle(
                        color: APPColors.white,
                        size: 26,
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Create Account",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: APPColors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Iconsax.arrow_right_1,
                            size: 18,
                            color: APPColors.white,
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
}
