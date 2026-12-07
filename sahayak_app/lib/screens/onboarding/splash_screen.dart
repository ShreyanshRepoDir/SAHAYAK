import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../state/settings_provider.dart';

/// S01 Splash: logo for 1.5 s, then Language (first run) or Home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      final s = context.read<SettingsProvider>();
      final next = !s.hasLanguage ? Routes.language : (!s.onboardingDone ? Routes.onboarding : Routes.home);
      Navigator.of(context).pushReplacementNamed(next);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SahayakLogo(size: 128),
          const SizedBox(height: 20),
          const Wordmark(size: 44),
          const SizedBox(height: 10),
          Text('Your phone helper\nआपका फ़ोन सहायक', textAlign: TextAlign.center, style: sans(size: 19, color: AppColors.textMuted)),
        ]),
      ),
    );
  }
}

class SahayakLogo extends StatelessWidget {
  final double size;
  const SahayakLogo({super.key, this.size = 96});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.roseChip, shape: BoxShape.circle),
      child: Icon(Icons.volunteer_activism_rounded, size: size * 0.5, color: AppColors.primary),
    );
  }
}

/// "sahayak." with a rose dot.
class Wordmark extends StatelessWidget {
  final double size;
  const Wordmark({super.key, this.size = 24});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Sahayak',
      child: ExcludeSemantics(
        child: Text.rich(TextSpan(children: [
          TextSpan(text: 'sahayak', style: serif(size: size)),
          TextSpan(text: '.', style: serif(size: size, color: AppColors.primary)),
        ])),
      ),
    );
  }
}
