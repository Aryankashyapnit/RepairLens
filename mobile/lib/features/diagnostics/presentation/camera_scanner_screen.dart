import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_bottom_nav.dart';
import '../application/diagnostic_controller.dart';
import '../domain/diagnostic_models.dart';

/// V2 Scan Tab / Optional Guided Camera View.
/// Handles camera/gallery permissions cleanly with an effortless "Ask in chat" path.
class CameraScannerScreen extends ConsumerStatefulWidget {
  const CameraScannerScreen({super.key, this.showBottomNav = false});

  final bool showBottomNav;

  @override
  ConsumerState<CameraScannerScreen> createState() =>
      _CameraScannerScreenState();
}

class _CameraScannerScreenState extends ConsumerState<CameraScannerScreen> {
  final _picker = ImagePicker();
  bool _flashOn = false;
  String? _permissionMessage;

  Future<void> _capturePhoto() async {
    setState(() => _permissionMessage = null);
    try {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (!mounted) return;
        setState(() {
          _permissionMessage = status.isPermanentlyDenied
              ? 'Camera permission is disabled in settings. You can continue in chat instead.'
              : 'Camera permission was denied. You can choose from gallery or ask in chat.';
        });
        return;
      }
      final file = await _picker.pickImage(source: ImageSource.camera);
      if (!mounted || file == null) return;
      final notifier = ref.read(diagnosticControllerProvider.notifier);
      notifier.setCapturedImage(file.path);
      notifier.setCustomSymptomText('I scanned my phone using the camera.');
      context.push('/assistant');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _permissionMessage = 'Camera is unavailable on this device. You can ask in chat instead.';
      });
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() => _permissionMessage = null);
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (!mounted || file == null) return;
      final notifier = ref.read(diagnosticControllerProvider.notifier);
      notifier.setCapturedImage(file.path);
      notifier.setCustomSymptomText('I attached a photo from my gallery.');
      context.push('/assistant');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _permissionMessage =
            'Gallery access is unavailable here. You can ask in chat instead.';
      });
    }
  }

  void _askInChat() {
    ref
        .read(diagnosticControllerProvider.notifier)
        .setInputMode(DiagnosticInputMode.textOnly);
    context.push('/assistant');
  }

  @override
  Widget build(BuildContext context) {
    final dark = RepairLensPalette.dark;
    return Scaffold(
      backgroundColor: dark.background,
      body: SafeArea(
        bottom: !widget.showBottomNav,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: Colors.white),
                    tooltip: 'Close scanner',
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const Expanded(
                    child: Text(
                      'Scan Exterior',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _flashOn ? LucideIcons.zap : LucideIcons.zapOff,
                      color: _flashOn ? dark.warning : Colors.white,
                    ),
                    tooltip: 'Toggle flash',
                    onPressed: () => setState(() => _flashOn = !_flashOn),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: dark.surfaceElevated,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Text(
                'Good lighting · 15–20 cm away · Never open back cover',
                style: TextStyle(color: dark.textPrimary, fontSize: 12),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                  ),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: dark.surface,
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                        border: Border.all(color: dark.primary, width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.smartphone,
                            size: 88,
                            color: dark.primary.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Align exterior area inside frame',
                            style: TextStyle(
                              color: dark.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_permissionMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: dark.warningSurface,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: dark.warning),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _permissionMessage!,
                        style: TextStyle(
                          color: dark.warningOnSurface,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SecondaryButton(
                        label: 'Ask in chat instead',
                        onPressed: _askInChat,
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Text(
                'Optional — photos stay on your device until you confirm.',
                textAlign: TextAlign.center,
                style: TextStyle(color: dark.textSecondary, fontSize: 12),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _pickFromGallery,
                    icon: const Icon(
                      LucideIcons.image,
                      color: Colors.white,
                      size: 18,
                    ),
                    label: const Text(
                      'Gallery',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  GestureDetector(
                    onTap: _capturePhoto,
                    child: Container(
                      width: 72,
                      height: 72,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: dark.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _askInChat,
                    icon: const Icon(
                      LucideIcons.messageSquare,
                      color: Colors.white,
                      size: 18,
                    ),
                    label: const Text(
                      'Chat',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? RepairLensBottomNav(
              currentIndex: 1,
              isDarkOverlay: true,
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
            )
          : null,
    );
  }
}
