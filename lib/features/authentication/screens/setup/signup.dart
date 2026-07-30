import 'package:dashr_runner_mobile/common/appbar/appbar.dart';
import 'package:dashr_runner_mobile/features/authentication/screens/setup/widgets/signup_form.dart';
import 'package:flutter/material.dart';
import 'package:dashr_runner_mobile/utils/constants/sizes.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          APPColors.primaryBackground, // Use your new soft grey back-canvas
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(
            color: APPColors.white,
            border: Border(
              bottom: BorderSide(color: APPColors.borderPrimary, width: 1),
            ),
          ),
          child: APPAPPBar(
            showBackArrow: true,
            title: Text(
              "Create Runner Account",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: APPColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            // Structural Top Info Badge
            Container(
              width: double.infinity,
              color: APPColors.secondary, // Deep Midnight Slate bar
              padding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: APPSizes.defaultSpace,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.flash_on,
                    color: APPColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Complete setup to access high-demand delivery zones.",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: APPColors.white.withAlpha((0.9 * 255).toInt()),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(APPSizes.defaultSpace),
              child: Container(
                decoration: BoxDecoration(
                  color: APPColors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: APPColors.secondary.withAlpha(
                        (0.04 * 255).toInt(),
                      ),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: const SignupForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
