import 'package:material_ui/material_ui.dart';

import '../models/religion_theme.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({
    super.key,
    required this.currentTheme,
    required this.autoTheme,
    required this.hapticsEnabled,
    required this.historyCount,
    required this.onSelectReligion,
    required this.onToggleAutoTheme,
    required this.onToggleHaptics,
    required this.onClearHistory,
  });

  final ReligionThemeData currentTheme;
  final bool autoTheme;
  final bool hapticsEnabled;
  final int historyCount;
  final ValueChanged<ReligionType> onSelectReligion;
  final ValueChanged<bool> onToggleAutoTheme;
  final ValueChanged<bool> onToggleHaptics;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            currentTheme.backgroundMid,
            currentTheme.backgroundDark,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            // Hero companion card matching concept footer
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.34),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: currentTheme.quoteColor.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'More Than a Calculator...',
                    style: TextStyle(
                      color: currentTheme.quoteColor,
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'A Spiritual Companion',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FeatureChip(
                        icon: Icons.calculate_rounded,
                        label: 'Smart Calculator',
                        color: currentTheme.equalsButtonColor,
                      ),
                      _FeatureChip(
                        icon: currentTheme.badgeIcon,
                        label: 'Beautiful Themes',
                        color: currentTheme.equalsButtonColor,
                      ),
                      _FeatureChip(
                        icon: Icons.bolt_rounded,
                        label: 'Fast & Smooth',
                        color: currentTheme.equalsButtonColor,
                      ),
                      _FeatureChip(
                        icon: Icons.verified_user_rounded,
                        label: 'Privacy Focused',
                        color: currentTheme.equalsButtonColor,
                      ),
                      _FeatureChip(
                        icon: Icons.favorite_rounded,
                        label: 'Peaceful Experience',
                        color: currentTheme.equalsButtonColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            Text(
              'RELIGION & THEME PREFERENCE',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),

            // Quick religion selector
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selected Religion',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ReligionThemeData.all.map((t) {
                      final selected = t.id == currentTheme.id;
                      return ChoiceChip(
                        avatar: Icon(
                          t.badgeIcon,
                          size: 16,
                          color: selected ? Colors.black : t.quoteColor,
                        ),
                        label: Text(t.name),
                        selected: selected,
                        selectedColor: currentTheme.equalsButtonColor,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        labelStyle: TextStyle(
                          color: selected ? Colors.black : Colors.white,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: selected
                              ? currentTheme.equalsButtonColor
                              : Colors.white.withValues(alpha: 0.18),
                        ),
                        onSelected: (_) => onSelectReligion(t.id),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            _SettingTile(
              icon: Icons.auto_awesome_rounded,
              accent: currentTheme.accentColor,
              title: 'Auto Theme',
              subtitle: 'Remember and apply theme for selected religion',
              trailing: Switch(
                value: autoTheme,
                activeThumbColor: Colors.white,
                activeTrackColor: currentTheme.accentColor,
                onChanged: onToggleAutoTheme,
              ),
            ),
            const SizedBox(height: 10),
            _SettingTile(
              icon: Icons.vibration_rounded,
              accent: currentTheme.accentColor,
              title: 'Touch Feedback',
              subtitle: 'Subtle haptic feedback when pressing calculator keys',
              trailing: Switch(
                value: hapticsEnabled,
                activeThumbColor: Colors.white,
                activeTrackColor: currentTheme.accentColor,
                onChanged: onToggleHaptics,
              ),
            ),
            const SizedBox(height: 10),
            _SettingTile(
              icon: Icons.delete_outline_rounded,
              accent: const Color(0xFFFF8A80),
              title: 'Clear Calculation History',
              subtitle: '$historyCount saved calculation(s)',
              onTap: historyCount > 0 ? onClearHistory : null,
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.28),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
