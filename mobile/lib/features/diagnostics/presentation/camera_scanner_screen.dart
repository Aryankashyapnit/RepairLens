import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_bottom_nav.dart';
import '../application/diagnostic_controller.dart';
import '../domain/diagnostic_models.dart';

/// Immersive edge-to-edge camera scanner interface.
/// Never fabricates live visual detection or confidence scores.
class CameraScannerScreen extends ConsumerStatefulWidget {
  const CameraScannerScreen({
    this.showBottomNav = true,
    this.initialMode = 'device',
    super.key,
  });

  final bool showBottomNav;
  final String initialMode;

  @override
  ConsumerState<CameraScannerScreen> createState() =>
      _CameraScannerScreenState();
}

class _CameraScannerScreenState extends ConsumerState<CameraScannerScreen> {
  final _picker = ImagePicker();
  String? _localPreviewPath;
  bool _isUploading = false;

  Future<void> _captureOrPick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      setState(() => _localPreviewPath = file.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera or gallery unavailable. You can continue with text.'),
        ),
      );
    }
  }

  Future<void> _confirmAndAnalyze() async {
    if (_localPreviewPath == null) return;
    setState(() => _isUploading = true);
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.resetSession(
      inputMode: DiagnosticInputMode.cameraAndText,
      scanMode: widget.initialMode,
    );
    notifier.setCapturedImage(_localPreviewPath);
    notifier.setCustomSymptomText(
      widget.initialMode == 'error_code'
          ? 'Attached error code photo for inspection'
          : widget.initialMode == 'nameplate'
              ? 'Attached model label photo for identification'
              : 'Attached device photo for exterior scan',
    );
    await notifier.ensureRemoteSession(
      initialPrompt: widget.initialMode == 'error_code'
          ? 'Attached error code photo for inspection'
          : widget.initialMode == 'nameplate'
              ? 'Attached model label photo for identification'
              : 'Attached device photo for exterior scan',
    );
    if (!mounted) return;
    setState(() => _isUploading = false);
    context.push('/assistant');
  }

  @override
  Widget build(BuildContext context) {
    final dark = RepairLensPalette.dark;

    return Scaffold(
      backgroundColor: const Color(0xFF151311),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Edge-to-edge viewfinder or captured preview
          if (_localPreviewPath != null)
            Image.file(
              File(_localPreviewPath!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: const Color(0xFF151311)),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.1),
                  radius: 1.0,
                  colors: [Color(0xFF28221D), Color(0xFF151311)],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 240,
                      height: 320,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: dark.primary.withValues(alpha: 0.7),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          LucideIcons.smartphone,
                          size: 64,
                          color: dark.primary.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                      child: Text(
                        widget.initialMode == 'error_code'
                            ? 'Center the appliance display or error code'
                            : widget.initialMode == 'nameplate'
                                ? 'Center the exterior model/rating label'
                                : 'Center visible exterior damage in bright light',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: dark.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Top bar
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Back',
                      onPressed: () => context.go('/home'),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.45),
                        foregroundColor: dark.textPrimary,
                      ),
                      icon: const Icon(LucideIcons.arrowLeft),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        ref
                            .read(diagnosticControllerProvider.notifier)
                            .resetSession(
                              inputMode: DiagnosticInputMode.textOnly,
                            );
                        context.push('/assistant');
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.45),
                        foregroundColor: dark.textPrimary,
                      ),
                      icon: const Icon(LucideIcons.messageSquare, size: 16),
                      label: const Text('Text-only'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom capture / preview controls
          Positioned(
            left: 0,
            right: 0,
            bottom: AppSpacing.xl,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                ),
                child: _localPreviewPath != null
                    ? Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isUploading
                                  ? null
                                  : () => setState(() => _localPreviewPath = null),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: dark.textPrimary,
                                side: BorderSide(color: dark.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: const Icon(LucideIcons.rotateCcw, size: 18),
                              label: const Text('Retake'),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _isUploading ? null : _confirmAndAnalyze,
                              style: FilledButton.styleFrom(
                                backgroundColor: dark.primary,
                                foregroundColor: const Color(0xFF151311),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: _isUploading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(LucideIcons.check, size: 18),
                              label: Text(
                                _isUploading ? 'Preparing...' : 'Use photo',
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton.filledTonal(
                            tooltip: 'Gallery',
                            onPressed: () => _captureOrPick(ImageSource.gallery),
                            style: IconButton.styleFrom(
                              backgroundColor: dark.surface,
                              foregroundColor: dark.textPrimary,
                              minimumSize: const Size(52, 52),
                            ),
                            icon: const Icon(LucideIcons.image),
                          ),
                          GestureDetector(
                            onTap: () => _captureOrPick(ImageSource.camera),
                            child: Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: dark.primary,
                                  width: 4,
                                ),
                              ),
                              padding: const EdgeInsets.all(5),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: dark.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Switch to text',
                            onPressed: () {
                              ref
                                  .read(diagnosticControllerProvider.notifier)
                                  .resetSession(
                                    inputMode: DiagnosticInputMode.textOnly,
                                  );
                              context.push('/assistant');
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: dark.surface,
                              foregroundColor: dark.textPrimary,
                              minimumSize: const Size(52, 52),
                            ),
                            icon: const Icon(LucideIcons.keyboard),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.showBottomNav
          ? RepairLensBottomNav(
              currentIndex: 1,
              isDarkOverlay: true,
              onTap: (idx) {
                if (idx == 0) context.go('/home');
                if (idx == 2) context.go('/history');
              },
            )
          : null,
    );
  }
}
