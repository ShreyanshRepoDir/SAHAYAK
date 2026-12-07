import 'package:material_ui/material_ui.dart';

/// "Soft blush" palette approved in the UI/UX review.
/// Pastel tints are only used as backgrounds; text colours stay dark for contrast.
class AppColors {
  AppColors._();

  static const primary = Color(0xFFB8475B); // rose
  static const background = Color(0xFFFBF5F2); // blush cream
  static const surface = Colors.white;
  static const border = Color(0xFFF1E2DC);
  static const borderStrong = Color(0xFFEAD6CF);
  static const text = Color(0xFF3B2B2F);
  static const textMuted = Color(0xFF725F62);
  static const textSoft = Color(0xFF4E3C40);

  static const danger = Color(0xFFC2362F);
  static const dangerDark = Color(0xFF8C1D18);
  static const dangerTint = Color(0xFFFBE1E1);
  static const safe = Color(0xFF2E7550);

  static const demoBg = Color(0xFFFFF0CC);
  static const demoText = Color(0xFF6E4E00);

  // Module tints: card background, icon chip background, icon colour.
  static const roseTint = Color(0xFFFDEBEC), roseChip = Color(0xFFF9D9DC), rose = primary;
  static const peachTint = Color(0xFFFEEFE6), peachChip = Color(0xFFFCDCC8), peach = Color(0xFFB05A26);
  static const lavTint = Color(0xFFF3EDF8), lavChip = Color(0xFFE6DCF3), lav = Color(0xFF6A4A9E);
  static const sageTint = Color(0xFFEEF6F0), sageChip = Color(0xFFD5EBDD), sage = safe;

  static const shadow = [BoxShadow(color: Color(0x14965A50), blurRadius: 10, offset: Offset(0, 2))];
}

/// One colour family used by a module (cards, chips, icons).
class Tint {
  final Color background;
  final Color chip;
  final Color icon;
  const Tint(this.background, this.chip, this.icon);

  static const rose = Tint(AppColors.roseTint, AppColors.roseChip, AppColors.rose);
  static const peach = Tint(AppColors.peachTint, AppColors.peachChip, AppColors.peach);
  static const lavender = Tint(AppColors.lavTint, AppColors.lavChip, AppColors.lav);
  static const sage = Tint(AppColors.sageTint, AppColors.sageChip, AppColors.sage);

  static const all = [sage, rose, lavender, peach];
}
