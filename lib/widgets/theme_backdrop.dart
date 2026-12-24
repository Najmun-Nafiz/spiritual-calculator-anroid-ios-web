import 'package:material_ui/material_ui.dart';

import '../models/religion_theme.dart';

/// Displays the active religious theme artwork blended smoothly into a dark
/// lower canvas so calculator buttons remain crisp and legible.
class ThemeBackdrop extends StatelessWidget {
  const ThemeBackdrop({
    super.key,
    required this.theme,
    this.imageOpacity = 0.92,
  });

  final ReligionThemeData theme;
  final double imageOpacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.backgroundMid,
                theme.backgroundDark,
              ],
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 420),
          child: Opacity(
            key: ValueKey(theme.assetPath),
            opacity: imageOpacity,
            child: Image.asset(
              theme.assetPath,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
        // Smooth readability gradient over lower keypad & quote area
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.28, 0.48, 0.85, 1.0],
              colors: [
                theme.backgroundDark.withValues(alpha: 0.12),
                Colors.transparent,
                theme.backgroundDark.withValues(alpha: 0.72),
                theme.backgroundDark.withValues(alpha: 0.95),
                theme.backgroundDark,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
