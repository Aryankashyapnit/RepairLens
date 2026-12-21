import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class SelectableOptionCard extends StatelessWidget {
  const SelectableOptionCard({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leadingIcon,
    this.trailing,
    this.isMultiSelect = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Widget? trailing;
  final bool selected;
  final bool isMultiSelect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.primarySoft : palette.surface,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget + 8,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(
              color: selected ? palette.primary : palette.border,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              if (leadingIcon != null) ...[
                Icon(
                  leadingIcon,
                  size: 20,
                  color: selected ? palette.primary : palette.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: palette.textPrimary),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing!,
              ],
              const SizedBox(width: AppSpacing.sm),
              _SelectionIndicator(
                selected: selected,
                isMultiSelect: isMultiSelect,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({
    required this.selected,
    required this.isMultiSelect,
  });

  final bool selected;
  final bool isMultiSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (isMultiSelect) {
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: selected ? palette.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? palette.primary : palette.border,
            width: 1.5,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, size: 15, color: Colors.white)
            : null,
      );
    }

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? palette.primary : palette.border,
          width: selected ? 6 : 1.5,
        ),
      ),
    );
  }
}

class SegmentedChoicePill<T> extends StatelessWidget {
  const SegmentedChoicePill({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.activeColor,
    super.key,
  });

  final List<({T value, String label})> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final isActive = option.value == selected;
          final bg = isActive
              ? (activeColor ?? palette.primary)
              : Colors.transparent;
          final fg = isActive ? Colors.white : palette.textSecondary;
          return GestureDetector(
            onTap: () => onSelected(option.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs + 3,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                option.label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: fg),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
