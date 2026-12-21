import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_bottom_nav.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../diagnostics/domain/diagnostic_models.dart';

/// V2 Screen 1: Problem-Input-First Home Dashboard.
class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  final _composerCtrl = TextEditingController();
  final _picker = ImagePicker();

  static const _commonIssues = [
    (
      icon: LucideIcons.batteryCharging,
      label: 'Battery drain',
      prompt: 'My battery drains much faster than normal.',
      symptomId: 'rapid_battery_drain',
    ),
    (
      icon: LucideIcons.zap,
      label: "Won't charge",
      prompt: "My phone won't charge or charges intermittently.",
      symptomId: 'charging_intermittent',
    ),
    (
      icon: LucideIcons.smartphone,
      label: 'Screen or touch',
      prompt: 'My screen flickers or touch is unresponsive.',
      symptomId: 'screen_flicker',
    ),
    (
      icon: LucideIcons.thermometer,
      label: 'Overheating',
      prompt: 'My phone feels unusually warm.',
      symptomId: 'unusually_warm',
    ),
    (
      icon: LucideIcons.volume2,
      label: 'Speaker or mic',
      prompt: 'There is no sound from my speaker or microphone.',
      symptomId: 'audio_failure',
    ),
    (
      icon: LucideIcons.aperture,
      label: 'Camera issue',
      prompt: 'My camera is blurry, black, or not opening.',
      symptomId: 'exterior_damage',
    ),
  ];

  @override
  void dispose() {
    _composerCtrl.dispose();
    super.dispose();
  }

  void _startConversation({
    required String prompt,
    String? symptomId,
    String? imagePath,
  }) {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.resetSession(
      inputMode: imagePath != null
          ? DiagnosticInputMode.cameraAndText
          : DiagnosticInputMode.textOnly,
    );
    notifier.setCustomSymptomText(prompt.trim());
    if (symptomId != null) {
      notifier.toggleSymptom(symptomId);
    }
    if (imagePath != null) {
      notifier.setCapturedImage(imagePath);
    }
    _composerCtrl.clear();
    context.push('/assistant');
  }

  Future<void> _attachFromCamera() async {
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Camera permission denied. You can describe the issue in text instead.',
            ),
          ),
        );
        return;
      }
      final file = await _picker.pickImage(source: ImageSource.camera);
      if (!mounted || file == null) return;
      _startConversation(
        prompt: _composerCtrl.text.trim().isEmpty
            ? 'I attached a photo of the phone issue.'
            : _composerCtrl.text.trim(),
        imagePath: file.path,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Camera unavailable right now. You can describe the issue in text.',
          ),
        ),
      );
    }
  }

  Future<void> _attachFromGallery() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (!mounted || file == null) return;
      _startConversation(
        prompt: _composerCtrl.text.trim().isEmpty
            ? 'I attached a photo from my gallery.'
            : _composerCtrl.text.trim(),
        imagePath: file.path,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gallery unavailable right now. You can describe the issue in text.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.md,
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
          ),
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: palette.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    LucideIcons.scanSearch,
                    size: 20,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Text(
                  'RepairLens',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Material(
                  color: palette.surface,
                  shape: CircleBorder(side: BorderSide(color: palette.border)),
                  child: IconButton(
                    icon: Icon(
                      LucideIcons.settings,
                      size: 19,
                      color: palette.textPrimary,
                    ),
                    tooltip: 'Settings & Privacy',
                    onPressed: () => context.push('/settings'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.shieldCheck,
                      size: 14,
                      color: palette.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Safe smartphone assistant',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: palette.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              "What's happening with your phone?",
              style: Theme.of(context).textTheme.displaySmall
                  ?.copyWith(fontSize: 26, height: 1.2),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              "Describe the issue in plain words or attach a photo. We'll check safety first.",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(AppRadii.xl),
                border: Border.all(
                  color: palette.primary.withValues(alpha: 0.7),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: palette.primary.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _composerCtrl,
                    minLines: 2,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        _startConversation(prompt: value);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'e.g., My battery drops 30% overnight and gets warm while charging...',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      _AttachmentPill(
                        icon: LucideIcons.camera,
                        label: 'Camera',
                        onTap: _attachFromCamera,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _AttachmentPill(
                        icon: LucideIcons.image,
                        label: 'Gallery',
                        onTap: _attachFromGallery,
                      ),
                      const Spacer(),
                      Material(
                        color: palette.primary,
                        shape: const CircleBorder(),
                        child: IconButton(
                          icon: Icon(
                            LucideIcons.arrowUp,
                            size: 20,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFF07211E)
                                : Colors.white,
                          ),
                          tooltip: 'Start diagnostic chat',
                          onPressed: () {
                            final text = _composerCtrl.text.trim();
                            _startConversation(
                              prompt: text.isEmpty
                                  ? 'Help me check an issue with my phone.'
                                  : text,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              onTap: () => context.push('/safety/critical'),
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.shieldAlert,
                      size: 16,
                      color: palette.warning,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Swollen battery, smoke, or liquid? Tap for urgent safety steps.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: palette.textSecondary),
                      ),
                    ),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: palette.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'Common issues',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _commonIssues.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.55,
              ),
              itemBuilder: (context, index) {
                final issue = _commonIssues[index];
                return Material(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: InkWell(
                    onTap: () => _startConversation(
                      prompt: issue.prompt,
                      symptomId: issue.symptomId,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: palette.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              issue.icon,
                              size: 18,
                              color: palette.primary,
                            ),
                          ),
                          Text(
                            issue.label,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: RepairLensBottomNav(
        currentIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/scan');
            case 2:
              context.go('/history');
          }
        },
      ),
    );
  }
}

class _AttachmentPill extends StatelessWidget {
  const _AttachmentPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surfaceElevated,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: palette.textPrimary),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
