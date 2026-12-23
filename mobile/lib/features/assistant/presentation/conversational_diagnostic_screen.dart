import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../diagnostics/data/diagnostic_catalog.dart';
import '../../diagnostics/domain/diagnostic_models.dart';
import '../../diagnostics/presentation/device_selection_sheet.dart';

class ConversationalDiagnosticScreen extends ConsumerStatefulWidget {
  const ConversationalDiagnosticScreen({super.key});

  @override
  ConsumerState<ConversationalDiagnosticScreen> createState() =>
      _ConversationalDiagnosticScreenState();
}

class _ConversationalDiagnosticScreenState
    extends ConsumerState<ConversationalDiagnosticScreen> {
  final _composerController = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();
  bool _isUploadingPhoto = false;

  @override
  void dispose() {
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _handleHazardAnswer(SafetyHazardItem hazard, SafetyHazardAnswer answer) {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.setHazardAnswer(hazard.id, answer);
    _scrollToBottom();
    if (answer == SafetyHazardAnswer.yes) {
      notifier.syncSafetyToBackend();
      context.go('/safety/critical');
      return;
    }
    final updated = ref.read(diagnosticControllerProvider);
    if (updated.allHazardsAnswered && updated.safetyCheckPassed) {
      notifier.syncSafetyToBackend();
      if (!updated.isDeviceSelected && mounted) {
        showDeviceSelectionSheet(context);
      }
    }
  }

  Future<void> _answerFollowUp(
    QuestionnaireQuestion q,
    QuestionnaireOption opt,
  ) async {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.answerQuestion(
      q.id,
      opt.id,
      triggersCritical: opt.triggersCriticalWarning,
      hazardLabel: opt.label,
    );
    notifier.setQuestionIndex(
      ref.read(diagnosticControllerProvider).currentQuestionIndex + 1,
    );
    notifier.syncTurnToBackend(
      message: opt.label,
      questionId: q.id,
      selectedOptionId: opt.id,
    );
    _scrollToBottom();

    if (opt.triggersCriticalWarning) {
      if (mounted) context.go('/safety/critical');
      return;
    }

    final updated = ref.read(diagnosticControllerProvider);
    if (updated.currentQuestionIndex >=
        DiagnosticCatalog.followUpQuestionsForCategory(
          updated.selectedCategory,
        ).length) {
      await _openReport();
    }
  }

  Future<void> _openReport() async {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    await notifier.syncDeviceAndSymptomsToBackend();
    await notifier.generateReport();
    if (!mounted) return;
    final current = ref.read(diagnosticControllerProvider);
    if (current.criticalStopTriggered) {
      context.go('/safety/critical');
    } else {
      context.push('/diagnose/report');
    }
  }

  Future<void> _attachPhoto(ImageSource source) async {
    final session = ref.read(diagnosticControllerProvider);
    if (!session.safetyCheckPassed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete the quick safety check before attaching a photo.'),
        ),
      );
      return;
    }
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final notifier = ref.read(diagnosticControllerProvider.notifier);
      notifier.setCapturedImage(file.path);
      setState(() => _isUploadingPhoto = true);
      await notifier.uploadAttachedPhoto();
      if (mounted) setState(() => _isUploadingPhoto = false);
      _scrollToBottom();
      if (mounted && ref.read(diagnosticControllerProvider).criticalStopTriggered) {
        context.go('/safety/critical');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not attach image.')),
        );
      }
    }
  }

  Future<void> _sendFreeText() async {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    _composerController.clear();
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    final existing = ref.read(diagnosticControllerProvider).customSymptomText;
    final combined = existing.isEmpty ? text : '$existing; $text';
    notifier.setCustomSymptomText(combined);
    notifier.ensureRemoteSession(initialPrompt: text);
    _scrollToBottom();
    if (ref.read(diagnosticControllerProvider).criticalStopTriggered && mounted) {
      context.go('/safety/critical');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final session = ref.watch(diagnosticControllerProvider);

    final activeHazards = DiagnosticCatalog.safetyHazardsForCategory(
      session.selectedCategory,
    );
    final safetyPending = activeHazards
        .where(
          (h) =>
              (session.hazardAnswers[h.id] ?? SafetyHazardAnswer.unanswered) ==
              SafetyHazardAnswer.unanswered,
        )
        .toList();

    final questions = DiagnosticCatalog.followUpQuestionsForCategory(
      session.selectedCategory,
    );
    final activeQuestion =
        session.safetyCheckPassed &&
                session.currentQuestionIndex < questions.length
            ? questions[session.currentQuestionIndex]
            : null;
    final allQuestionsDone =
        session.safetyCheckPassed &&
        session.currentQuestionIndex >= questions.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: palette.background,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        titleSpacing: 0,
        title: InkWell(
          onTap: () => showDeviceSelectionSheet(context),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.smartphone, size: 15, color: palette.primary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    session.isDeviceSelected
                        ? '${session.selectedBrand} ${session.selectedModel}'
                        : 'Select device',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  LucideIcons.chevronDown,
                  size: 14,
                  color: palette.textMuted,
                ),
              ],
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: session.safetyCheckPassed
                    ? palette.primarySoft
                    : palette.warningSurface,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    session.safetyCheckPassed
                        ? LucideIcons.shieldCheck
                        : LucideIcons.shieldAlert,
                    size: 13,
                    color: session.safetyCheckPassed
                        ? palette.primary
                        : palette.warningOnSurface,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    session.safetyCheckPassed ? 'Safe' : 'Check',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: session.safetyCheckPassed
                              ? palette.primary
                              : palette.warningOnSurface,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              children: [
                if (session.customSymptomText.isNotEmpty)
                  _UserBubble(
                    text: session.customSymptomText,
                    palette: palette,
                  ),

                if (session.capturedImagePath != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      child: Image.file(
                        File(session.capturedImagePath!),
                        width: 170,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 170,
                          height: 80,
                          color: palette.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Text('Attached photo'),
                        ),
                      ),
                    ),
                  ),
                ],

                if (_isUploadingPhoto) ...[
                  const SizedBox(height: AppSpacing.md),
                  _AssistantBubble(
                    palette: palette,
                    child: const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('Inspecting exterior photo safely...'),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.md),

                // Inline contextual safety check
                if (!session.safetyCheckPassed)
                  _AssistantBubble(
                    palette: palette,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              LucideIcons.shieldAlert,
                              size: 18,
                              color: palette.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Quick safety check (${activeHazards.length - safetyPending.length}/${activeHazards.length})',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Before we continue, confirm whether any of these apply right now:',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...activeHazards.map((hazard) {
                          final current = session.hazardAnswers[hazard.id] ??
                              SafetyHazardAnswer.unanswered;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: palette.background,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                                border: Border.all(color: palette.border),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      hazard.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _CompactChoiceChip(
                                    label: 'No',
                                    selected: current == SafetyHazardAnswer.no,
                                    palette: palette,
                                    onTap: () => _handleHazardAnswer(
                                      hazard,
                                      SafetyHazardAnswer.no,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _CompactChoiceChip(
                                    label: 'Yes',
                                    selected: current == SafetyHazardAnswer.yes,
                                    isDanger: true,
                                    palette: palette,
                                    onTap: () => _handleHazardAnswer(
                                      hazard,
                                      SafetyHazardAnswer.yes,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                // Previously answered follow-ups
                if (session.safetyCheckPassed) ...[
                  for (var i = 0; i < session.currentQuestionIndex && i < questions.length; i++) ...[
                    _AssistantBubble(
                      palette: palette,
                      child: Text(
                        questions[i].prompt,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _UserBubble(
                      palette: palette,
                      text: questions[i].options
                          .firstWhere(
                            (o) => o.id == session.questionnaireAnswers[questions[i].id],
                            orElse: () => questions[i].options.first,
                          )
                          .label,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Active question (one at a time)
                  if (activeQuestion != null)
                    _AssistantBubble(
                      palette: palette,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeQuestion.prompt,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            activeQuestion.helper,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: activeQuestion.options.map((opt) {
                              return ActionChip(
                                backgroundColor: palette.primarySoft,
                                side: BorderSide(
                                  color: palette.primary.withValues(alpha: 0.25),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                                label: Text(
                                  opt.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(color: palette.primaryPressed),
                                ),
                                onPressed: () =>
                                    _answerFollowUp(activeQuestion, opt),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                  if (allQuestionsDone) ...[
                    _AssistantBubble(
                      palette: palette,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ready to review your diagnostic summary',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'We have enough observations to run the safety-checked diagnostic engine.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: session.isSubmitting ? null : _openReport,
                              style: FilledButton.styleFrom(
                                backgroundColor: palette.primary,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: session.isSubmitting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(LucideIcons.fileCheck2, size: 18),
                              label: Text(
                                session.isSubmitting
                                    ? 'Analyzing...'
                                    : 'View Diagnostic Summary',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),

          // Persistent bottom message composer
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border(top: BorderSide(color: palette.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Attach camera photo',
                    onPressed: () => _attachPhoto(ImageSource.camera),
                    icon: Icon(LucideIcons.camera, color: palette.textSecondary),
                  ),
                  IconButton(
                    tooltip: 'Attach gallery photo',
                    onPressed: () => _attachPhoto(ImageSource.gallery),
                    icon: Icon(LucideIcons.image, color: palette.textSecondary),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _composerController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendFreeText(),
                      decoration: const InputDecoration(
                        hintText: 'Add a detail or reply...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send reply',
                    onPressed: _sendFreeText,
                    style: IconButton.styleFrom(
                      backgroundColor: palette.primary,
                    ),
                    icon: Icon(
                      LucideIcons.arrowUp,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF151311)
                          : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.palette, required this.child});

  final RepairLensPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: palette.border),
      ),
      child: child,
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.palette, required this.text});

  final RepairLensPalette palette;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: palette.primarySoft,
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: palette.textPrimary,
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }
}

class _CompactChoiceChip extends StatelessWidget {
  const _CompactChoiceChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.isDanger = false,
  });

  final String label;
  final bool selected;
  final RepairLensPalette palette;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (isDanger ? palette.critical : palette.primary)
        : palette.surface;
    final fg = selected
        ? Colors.white
        : (isDanger ? palette.critical : palette.textPrimary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: selected ? bg : palette.border,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
        ),
      ),
    );
  }
}
