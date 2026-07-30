import 'package:dashr_runner_mobile/features/authentication/screens/login/login.dart';
import 'package:flutter/material.dart';
// import 'package:dashr_runner_mobile/common/images/app_rounded_image.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';
import 'package:dashr_runner_mobile/utils/constants/image_strings.dart';
import 'package:dashr_runner_mobile/utils/constants/sizes.dart';
import 'package:dashr_runner_mobile/utils/constants/text_string.dart';
import 'package:dashr_runner_mobile/utils/helpers/helper_functions.dart';

class APPLoginHeader extends StatelessWidget {
  const APPLoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = APPHelperFunctions.isDarkMode(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // const UpdateAvailable(),
        DashrRunnerLogo(),
        SizedBox(height: APPSizes.spaceBtwItem),

        // Text("Dashr Runner", style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: APPSizes.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              APPTexts.loginSubTitle,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.apply(color: APPColors.white),
            ),
            Text(
              APPTexts.loginSubtitle2,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.apply(color: APPColors.white),
            ),
          ],
        ),
      ],
    );
  }
}
