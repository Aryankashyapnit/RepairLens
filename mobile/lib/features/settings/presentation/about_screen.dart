import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/smartphone_illustration.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _repoUrl = 'https://github.com/Aryankashyapnit/RepairLens';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'About RepairLens',
        onBack: () => context.canPop() ? context.pop() : context.go('/settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              border: Border.all(color: palette.border),
            ),
            child: Column(
              children: [
                const RepairLensLogoMark(size: 56),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'RepairLens',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 1.0.0 · Scan Anything. Understand the Problem.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _InfoTile(
            icon: LucideIcons.sparkles,
            title: 'Project Vision',
            body:
                'RepairLens combines deterministic rule-based diagnostics, safety-first screening, and optional multimodal AI explanations to help smartphone owners understand probable issues without risky DIY instructions.',
            palette: palette,
          ),
          const SizedBox(height: AppSpacing.md),
          _InfoTile(
            icon: LucideIcons.users,
            title: 'Contributors',
            body:
                '• Aryan Kashyap — Mobile app, FastAPI backend, Supabase & AI integration\n'
                '• Komal Singh — C++17 rule-based diagnostic engine & fault knowledge base',
            palette: palette,
          ),
          const SizedBox(height: AppSpacing.md),
          _InfoTile(
            icon: LucideIcons.shieldAlert,
            title: 'Diagnostic Limitations',
            body:
                'RepairLens provides informational hypotheses based on user observations and external photos. It cannot confirm hidden internal hardware damage or replace a certified technician inspection.',
            palette: palette,
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: _repoUrl));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('GitHub link copied to clipboard.')),
              );
            },
            icon: const Icon(LucideIcons.externalLink, size: 18),
            label: const Text('Copy GitHub Repository URL'),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.palette,
  });

  final IconData icon;
  final String title;
  final String body;
  final RepairLensPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: palette.primary),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
