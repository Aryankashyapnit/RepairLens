import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Three-destination consumer AI bottom navigation:
/// Home | Scan (prominent central action) | History.
class RepairLensBottomNav extends StatelessWidget {
  const RepairLensBottomNav({
    required this.currentIndex,
    required this.onTap,
    this.isDarkOverlay = false,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDarkOverlay;

  @override
  Widget build(BuildContext context) {
    final palette = isDarkOverlay ? RepairLensPalette.dark : context.palette;

    return Container(
      decoration: BoxDecoration(
        color: isDarkOverlay
            ? palette.surface.withValues(alpha: 0.94)
            : palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
        boxShadow: isDarkOverlay
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: _NavTabItem(
                  icon: LucideIcons.home,
                  label: 'Home',
                  selected: currentIndex == 0,
                  palette: palette,
                  onTap: () => onTap(0),
                ),
              ),
              Expanded(
                child: Center(
                  heightFactor: 1.0,
                  child: Semantics(
                    button: true,
                    label: 'Scan',
                    child: InkWell(
                      onTap: () => onTap(1),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: palette.primary,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          boxShadow: [
                            BoxShadow(
                              color: palette.primary.withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.scanLine,
                                size: 18,
                                color: isDarkOverlay ||
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                    ? const Color(0xFF151311)
                                    : Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Scan',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: isDarkOverlay ||
                                              Theme.of(context).brightness ==
                                                  Brightness.dark
                                          ? const Color(0xFF151311)
                                          : Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _NavTabItem(
                  icon: LucideIcons.history,
                  label: 'History',
                  selected: currentIndex == 2,
                  palette: palette,
                  onTap: () => onTap(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final RepairLensPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? palette.primary : palette.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
