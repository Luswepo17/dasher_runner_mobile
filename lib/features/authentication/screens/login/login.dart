import 'package:flutter/material.dart';
import 'package:dashr_runner_mobile/common/styles/spacing_styles.dart';
import 'package:dashr_runner_mobile/features/authentication/screens/login/widgets/login_form.dart';
import 'package:dashr_runner_mobile/features/authentication/screens/login/widgets/login_header.dart';
import 'package:dashr_runner_mobile/utils/constants/image_strings.dart';
import 'package:dashr_runner_mobile/utils/constants/colors.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: APPColors.secondary, // Deep Midnight Slate as foundation
      body: Stack(
        children: [
          // 1. Dynamic Background Aesthetic (Vibrant Gradient Top Accent)
          Positioned(
            top: -size.height * 0.15,
            left: -size.width * 0.2,
            child: Container(
              width: size.width * 1.4,
              height: size.height * 0.45,
              decoration: const BoxDecoration(
                gradient: APPColors.linerGradient,
                borderRadius: BorderRadius.all(Radius.elliptical(500, 250)),
              ),
            ),
          ),

          // Subtle Overlay to keep text perfectly legible over the gradient
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.35,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withAlpha((0.2 * 255).toInt()),
                    APPColors.secondary.withAlpha((0.0 * 255).toInt()),
                  ],
                ),
              ),
            ),
          ),

          // 2. Main Content Layer
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Generous spacing at the top to let the brand breath over the gradient Background
                          const SizedBox(height: 40),

                          // Header Layer (Welcome Back Text, logo etc.)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24.0,
                            ),
                            child: Theme(
                              // Overriding text context to look sharp against dark/gradient top values
                              data: Theme.of(context).copyWith(
                                textTheme: Theme.of(context).textTheme.apply(
                                  displayColor: APPColors.white,
                                  bodyColor: APPColors.white.withAlpha(
                                    (0.9 * 255).toInt(),
                                  ),
                                ),
                              ),
                              child: const APPLoginHeader(),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 3. The Frosted Interactive Panel (Floating Card Style)
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: const BoxDecoration(
                                color: APPColors
                                    .white, // Snaps into clean stark white container layout
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(36),
                                  topRight: Radius.circular(36),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 20,
                                    offset: Offset(0, -10),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  28.0,
                                  36.0,
                                  28.0,
                                  16.0,
                                ),
                                child: Column(
                                  children: [
                                    // Soft handle layout bar to mimic premium bottom-sheets
                                    Container(
                                      width: 40,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: APPColors.softgrey,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    const SizedBox(height: 32),

                                    // Form fields wrapper
                                    const APPLoginForm(),

                                    const Spacer(),
                                    const SizedBox(height: 24),

                                    // 4. Redesigned Premium Footer
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              width: 16,
                                              height: 1,
                                              color: APPColors.grey,
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                  ),
                                              child: Text(
                                                "DASHR RUNNER PLATFORM",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: APPColors
                                                          .textSecondary,
                                                      letterSpacing: 1.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                            Container(
                                              width: 16,
                                              height: 1,
                                              color: APPColors.grey,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        // Image(
                                        //   height: 35,
                                        //   image: AssetImage(
                                        //     APPImages.poweredBy,
                                        //   ),
                                        //   fit: BoxFit.contain,
                                        // ),
                                        Text(
                                          "© 2026 Dashr. All rights reserved.",
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: APPColors.textSecondary,
                                                fontSize: 11,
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
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DashrRunnerLogo extends StatelessWidget {
  final double height;

  const DashrRunnerLogo({super.key, this.height = 60.0});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. The Vector Dynamic Icon Mark
        // SizedBox(
        //   width: height * 0.9,
        //   height: height,
        //   child: CustomPainterWidget(height: height),
        // ),
        Image.asset(APPImages.mainLogo, height: height / 2),
        const SizedBox(width: 12),

        // 2. The Custom Typography Stack
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "dashr",
              style: TextStyle(
                fontFamily: 'Montserrat', // Or your custom brand font
                fontSize: height * 0.55,
                fontWeight: FontWeight.w900,
                color: APPColors
                    .white, // Colors adapt perfectly to your new top gradient
                letterSpacing: -1.0,
                height: 1.0,
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: APPColors.primary, // Your brilliant Emerald Green
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                "RUNNER",
                style: TextStyle(
                  fontSize: height * 0.18,
                  fontWeight: FontWeight.w800,
                  color: APPColors
                      .secondary, // Deep Midnight Slate text inside the badge
                  letterSpacing: 2.0,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Custom Painter to cleanly draw the premium geometric "D-Arrow" icon mark
class CustomPainterWidget extends StatelessWidget {
  final double height;
  const CustomPainterWidget({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DashrMarkPainter());
  }
}

class _DashrMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Left Wing (The Sleek Midnight Slate shadow pillar)
    final Paint leftPaint = Paint()
      ..color = APPColors.secondary.withAlpha((0.4 * 255).toInt())
      ..style = PaintingStyle.fill;

    final Path leftPath = Path()
      ..moveTo(size.width * 0.1, size.height * 0.25)
      ..lineTo(size.width * 0.4, size.height * 0.1)
      ..lineTo(size.width * 0.25, size.height * 0.85)
      ..lineTo(size.width * 0.0, size.height * 0.7)
      ..close();

    canvas.drawPath(leftPath, leftPaint);

    // Main Arrow Wing (The Aggressive, Forward-Leaning Vibrant Emerald 'D')
    final Paint mainPaint = Paint()
      ..color = APPColors.primary
      ..style = PaintingStyle.fill;

    final Path mainPath = Path()
      ..moveTo(size.width * 0.35, size.height * 0.1) // Top point
      ..lineTo(size.width * 0.95, size.height * 0.45) // Forward Arrow peak
      ..lineTo(size.width * 0.50, size.height * 0.9) // Bottom point
      ..lineTo(size.width * 0.40, size.height * 0.6) // Inner notch back
      ..lineTo(size.width * 0.20, size.height * 0.5) // Inner notch deep
      ..close();

    canvas.drawPath(mainPath, mainPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
