import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/colors.dart';
import '../app/strings.dart';
import '../app/theme.dart';

/// Screen header: round white back button + serif title (no coloured app bar).
class SahayakHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget> actions;
  final bool showBack;
  const SahayakHeader({super.key, required this.title, this.actions = const [], this.showBack = true});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 72,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            if (showBack) ...[
              RoundIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                label: context.tr('back'),
                onTap: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(title, style: serif(size: 24), maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
            ...actions,
          ]),
        ),
      ),
    );
  }
}

/// 48 dp white circle with an icon (back, settings, new chat…).
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;
  const RoundIconButton({super.key, required this.icon, required this.label, required this.onTap, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(side: BorderSide(color: AppColors.borderStrong)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: size, height: size, child: Icon(icon, size: size * 0.46, color: AppColors.text)),
          ),
        ),
      ),
    );
  }
}

/// Full-width pill button, 64 dp tall.
class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool secondary;
  final Color? color;
  final bool compact; // for 2–3 buttons in one row
  const PillButton({super.key, required this.label, this.onPressed, this.icon, this.secondary = false, this.color, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final bg = secondary ? Colors.white : (color ?? AppColors.primary);
    final fg = secondary ? (color ?? AppColors.primary) : Colors.white;
    final text = Text(label,
        textAlign: TextAlign.center,
        maxLines: compact ? 1 : 3,
        style: sans(size: compact ? 17 : 20, weight: FontWeight.w700, color: fg, height: 1.2));
    final child = Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 26), const SizedBox(width: 10)],
      Flexible(child: compact ? FittedBox(fit: BoxFit.scaleDown, child: text) : text),
    ]);
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            disabledBackgroundColor: AppColors.roseChip,
            disabledForegroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 20, vertical: 12),
            shape: StadiumBorder(side: secondary ? const BorderSide(color: AppColors.borderStrong) : BorderSide.none),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// White card with soft border and shadow.
class SoftCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  const SoftCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderColor = AppColors.border,
    this.padding = const EdgeInsets.all(14),
    this.radius = 22,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: AppColors.shadow,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: box),
    );
  }
}

/// Round tinted circle holding an icon.
class IconChip extends StatelessWidget {
  final IconData icon;
  final Tint tint;
  final double size;
  const IconChip({super.key, required this.icon, required this.tint, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: tint.chip, shape: BoxShape.circle),
      child: Icon(icon, color: tint.icon, size: size * 0.52),
    );
  }
}

/// Small round arrow shown on tappable cards.
class ChevronDot extends StatelessWidget {
  const ChevronDot({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.borderStrong)),
      child: const Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.textMuted),
    );
  }
}

/// Small amber "DEMO" tag.
class DemoTag extends StatelessWidget {
  const DemoTag({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: AppColors.demoBg, borderRadius: BorderRadius.circular(10)),
      child: Text(context.tr('demo_label'), style: sans(size: 12, weight: FontWeight.w700, color: AppColors.demoText, height: 1.2)),
    );
  }
}

/// Amber pill under the header on every demonstration screen.
/// Tapping it explains that the screen is a demonstration.
class DemoBanner extends StatelessWidget {
  final String textKey;
  const DemoBanner({super.key, required this.textKey});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
      child: Material(
        color: AppColors.demoBg,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => showDemoInfo(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              const Icon(Icons.info_outline_rounded, size: 20, color: AppColors.demoText),
              const SizedBox(width: 8),
              Expanded(child: Text(context.tr(textKey), style: sans(size: 15, weight: FontWeight.w700, color: AppColors.demoText, height: 1.25))),
            ]),
          ),
        ),
      ),
    );
  }
}

void showDemoInfo(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.trNow('demo_sheet_title'), style: serif(size: 26)),
        const SizedBox(height: 12),
        Text(context.trNow('demo_sheet_body'), style: sans(size: 19, color: AppColors.textSoft)),
        const SizedBox(height: 20),
        PillButton(label: context.trNow('ok'), onPressed: () => Navigator.pop(sheetContext)),
      ]),
    ),
  );
}

/// Pill-shaped choice used for options (language, dose, days…).
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Tint tint;
  final TextStyle? style;
  final double height;
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tint = Tint.rose,
    this.style,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? tint.background : Colors.white,
        shape: StadiumBorder(side: BorderSide(color: selected ? tint.icon : AppColors.borderStrong, width: selected ? 2 : 1)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(label,
                    textAlign: TextAlign.center,
                    style: style ?? sans(size: 18, weight: FontWeight.w600, color: selected ? AppColors.text : AppColors.text, height: 1.2)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 4)));
}

/// Yes/No dialog with plain words.
Future<bool> confirm(BuildContext context, String question, String yesLabel) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text(question, style: serif(size: 24)),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        Row(children: [
          Expanded(child: PillButton(label: context.trNow('cancel'), secondary: true, onPressed: () => Navigator.pop(dialogContext, false))),
          const SizedBox(width: 10),
          Expanded(child: PillButton(label: yesLabel, onPressed: () => Navigator.pop(dialogContext, true))),
        ]),
      ],
    ),
  );
  return result ?? false;
}
