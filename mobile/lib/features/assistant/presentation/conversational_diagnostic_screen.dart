import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/status_chip.dart';
import '../../diagnostics/application/diagnostic_controller.dart';
import '../../diagnostics/data/diagnostic_catalog.dart';
import '../../diagnostics/domain/diagnostic_models.dart';

/// V2 Core Screen: Conversation-First Diagnostic Assistant.
/// Performs mandatory inline safety gating, device identification (including
/// manual entry & unknown device), and one-question-at-a-time troubleshooting.
class ConversationalDiagnosticScreen extends ConsumerStatefulWidget {
  const ConversationalDiagnosticScreen({super.key});

  @override
  ConsumerState<ConversationalDiagnosticScreen> createState() =>
      _ConversationalDiagnosticScreenState();
}

class _ConversationalDiagnosticScreenState
    extends ConsumerState<ConversationalDiagnosticScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _picker = ImagePicker();

  bool _deviceConfirmed = false;
  bool _safetyConfirmed = false;
  bool _unknownDevice = false;

  static const _quickDevices = [
    (brand: 'Google', model: 'Pixel 8'),
    (brand: 'Apple', model: 'iPhone 15'),
    (brand: 'Samsung', model: 'Galaxy S23'),
  ];

  @override
  void initState() {
    super.initState();
    final state = ref.read(diagnosticControllerProvider);
    _safetyConfirmed = state.safetyCheckPassed;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(diagnosticControllerProvider.notifier).ensureRemoteSession();
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _confirmSafe() {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    for (final h in DiagnosticCatalog.safetyHazards) {
      notifier.setHazardAnswer(h.id, SafetyHazardAnswer.no);
    }
    setState(() => _safetyConfirmed = true);
    notifier.syncSafetyToBackend();
    _scrollToBottom();
  }

  void _triggerSafetyStop() {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.setHazardAnswer('battery_swelling', SafetyHazardAnswer.yes);
    notifier.syncSafetyToBackend();
    context.go('/safety/critical');
  }

  void _selectDevice({
    required String brand,
    required String model,
    bool isUnknown = false,
  }) {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    if (isUnknown) {
      notifier.setManualDevice(brand: 'Unknown', model: 'Unspecified device');
    } else if (DiagnosticCatalog.brandsAndModels.containsKey(brand)) {
      notifier.selectBrand(brand);
      notifier.selectModel(model);
    } else {
      notifier.setManualDevice(brand: brand, model: model);
    }
    setState(() {
      _unknownDevice = isUnknown;
      _deviceConfirmed = true;
    });
    notifier.syncDeviceAndSymptomsToBackend();
    _scrollToBottom();
  }

  Future<void> _showManualDeviceSheet() async {
    final brandCtrl = TextEditingController();
    final modelCtrl = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your phone model',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: brandCtrl,
              decoration: const InputDecoration(
                labelText: 'Brand',
                hintText: 'e.g., OnePlus, Nothing, vivo',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: modelCtrl,
              decoration: const InputDecoration(
                labelText: 'Model',
                hintText: 'e.g., Nord 4, Phone (2a)',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.minTouchTarget,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Use this device'),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      _selectDevice(
        brand: brandCtrl.text.trim().isEmpty ? 'Other' : brandCtrl.text.trim(),
        model: modelCtrl.text.trim().isEmpty
            ? 'Unspecified model'
            : modelCtrl.text.trim(),
      );
    }
    brandCtrl.dispose();
    modelCtrl.dispose();
  }

  Future<void> _answerCurrentQuestion(
    QuestionnaireQuestion question, {
    required String optionId,
    required String displayLabel,
    bool triggersCritical = false,
  }) async {
    final notifier = ref.read(diagnosticControllerProvider.notifier);
    notifier.answerQuestion(
      question.id,
      optionId,
      triggersCritical: triggersCritical,
      hazardLabel: displayLabel,
    );
    await notifier.syncTurnToBackend(
      message: displayLabel,
      questionId: question.id,
      selectedOptionId: optionId,
    );
    if (triggersCritical) {
      if (mounted) context.go('/safety/critical');
      return;
    }
    final state = ref.read(diagnosticControllerProvider);
    final nextIdx = state.currentQuestionIndex + 1;
    if (nextIdx >= DiagnosticCatalog.followUpQuestions.length) {
      await notifier.generateReport();
      if (mounted) context.push('/diagnose/report');
    } else {
      notifier.setQuestionIndex(nextIdx);
      _scrollToBottom();
    }
  }

  void _handleComposerSend() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();

    final lower = text.toLowerCase();
    if (lower.contains('swell') ||
        lower.contains('smoke') ||
        lower.contains('fire') ||
        lower.contains('spark') ||
        lower.contains('burn')) {
      _triggerSafetyStop();
      return;
    }

    if (!_safetyConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete the quick safety check first.'),
        ),
      );
      return;
    }

    if (!_deviceConfirmed) {
      _selectDevice(brand: 'Reported', model: text);
      return;
    }

    final idx = ref.read(diagnosticControllerProvider).currentQuestionIndex;
    final questions = DiagnosticCatalog.followUpQuestions;
    if (idx < questions.length) {
      _answerCurrentQuestion(
        questions[idx],
        optionId: 'free_text:$text',
        displayLabel: text,
      );
    }
  }

  Future<void> _attachPhoto({required ImageSource source}) async {
    try {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Camera permission denied. You can continue replying in text.',
              ),
            ),
          );
          return;
        }
      }
      final file = await _picker.pickImage(source: source);
      if (!mounted || file == null) return;
      ref
          .read(diagnosticControllerProvider.notifier)
          .setCapturedImage(file.path);
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo picker unavailable. Continue in text instead.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final questions = DiagnosticCatalog.followUpQuestions;
    final qIdx = state.currentQuestionIndex.clamp(0, questions.length - 1);
    final currentQuestion = questions[qIdx];
    final initialPrompt = state.customSymptomText.trim().isEmpty
        ? 'Help me check an issue with my phone.'
        : state.customSymptomText.trim();

    final progress = !_safetyConfirmed
        ? 0.2
        : !_deviceConfirmed
        ? 0.4
        : 0.4 + ((qIdx + 1) / questions.length) * 0.5;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: RepairLensAppBar(
        title: _deviceConfirmed
            ? (_unknownDevice
                  ? 'Unknown device'
                  : '${state.selectedBrand} ${state.selectedModel}')
            : 'RepairLens Assistant',
        subtitle: _safetyConfirmed ? 'Safe check passed' : 'Guided check',
        onBack: () => context.canPop() ? context.pop() : context.go('/home'),
        actions: [
          if (_safetyConfirmed)
            const Padding(
              padding: EdgeInsets.only(right: AppSpacing.md),
              child: StatusChip(
                label: 'Safe',
                kind: StatusChipKind.confirmed,
                icon: LucideIcons.shieldCheck,
              ),
            )
          else
            IconButton(
              icon: const Icon(LucideIcons.rotateCcw, size: 18),
              tooltip: 'Reset conversation',
              onPressed: () {
                ref.read(diagnosticControllerProvider.notifier).resetSession();
                setState(() {
                  _safetyConfirmed = false;
                  _deviceConfirmed = false;
                  _unknownDevice = false;
                });
              },
            ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: palette.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
          ),
          Expanded(
            child: ListView(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                _UserBubble(
                  text: initialPrompt,
                  attachmentLabel: state.capturedImagePath != null
                      ? 'Photo attached (optional)'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                const _AssistantBubble(
                  text: "I can help you check that safely. First, let's rule out any urgent hardware hazards.",
                ),
                const SizedBox(height: AppSpacing.md),
                _InlineSafetyCard(
                  confirmed: _safetyConfirmed,
                  onYesHazard: _triggerSafetyStop,
                  onNoHazards: _confirmSafe,
                ),
                if (_safetyConfirmed) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const _AssistantBubble(
                    text: "Good to know it's safe to continue. Which phone are we checking?",
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (!_deviceConfirmed)
                    Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          ..._quickDevices.map(
                            (d) => _QuickChip(
                              label: '${d.brand} ${d.model}',
                              icon: LucideIcons.smartphone,
                              onTap: () =>
                                  _selectDevice(brand: d.brand, model: d.model),
                            ),
                          ),
                          _QuickChip(
                            label: 'Choose manually',
                            icon: LucideIcons.wrench,
                            onTap: _showManualDeviceSheet,
                          ),
                          _QuickChip(
                            label: "I don't know my device",
                            icon: LucideIcons.helpCircle,
                            onTap: () => _selectDevice(
                              brand: 'Unknown',
                              model: 'Unspecified device',
                              isUnknown: true,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    _UserBubble(
                      text: _unknownDevice
                          ? "I don't know my device model"
                          : '${state.selectedBrand} ${state.selectedModel}',
                    ),
                    // Show previously answered questions in the thread
                    for (int i = 0; i < qIdx; i++) ...[
                      const SizedBox(height: AppSpacing.md),
                      _AssistantBubble(text: questions[i].prompt),
                      if (state.questionnaireAnswers[questions[i].id] !=
                          null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _UserBubble(
                          text: _answerLabel(
                            questions[i],
                            state.questionnaireAnswers[questions[i].id]!,
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _AssistantBubble(
                      text: qIdx == 0
                          ? "Thanks. One quick question at a time so we don't guess:"
                          : 'Next quick question:',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      margin: const EdgeInsets.only(left: 40),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(AppRadii.lg),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentQuestion.prompt,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentQuestion.helper,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: const EdgeInsets.only(left: 40),
                      child: Column(
                        children: currentQuestion.options.map((opt) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Material(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                onTap: () => _answerCurrentQuestion(
                                  currentQuestion,
                                  optionId: opt.id,
                                  displayLabel: opt.label,
                                  triggersCritical: opt.triggersCriticalWarning,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: double.infinity,
                                  constraints: const BoxConstraints(
                                    minHeight: AppSpacing.minTouchTarget,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.lg,
                                    vertical: AppSpacing.md,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: palette.border),
                                  ),
                                  child: Row(
                                    children: [
                                      if (opt.triggersCriticalWarning) ...[
                                        Icon(
                                          LucideIcons.alertTriangle,
                                          size: 16,
                                          color: palette.warning,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                      ],
                                      Expanded(
                                        child: Text(
                                          opt.label,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge,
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
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 40,
                        top: AppSpacing.xs,
                      ),
                      child: Text(
                        'Tap a quick reply or type your answer below.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: palette.surface,
              border: Border(top: BorderSide(color: palette.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        LucideIcons.camera,
                        size: 20,
                        color: palette.textSecondary,
                      ),
                      tooltip: 'Attach camera photo',
                      onPressed: () => _attachPhoto(source: ImageSource.camera),
                    ),
                    IconButton(
                      icon: Icon(
                        LucideIcons.image,
                        size: 20,
                        color: palette.textSecondary,
                      ),
                      tooltip: 'Attach gallery photo',
                      onPressed: () =>
                          _attachPhoto(source: ImageSource.gallery),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _handleComposerSend(),
                        decoration: InputDecoration(
                          hintText: 'Reply or ask anything...',
                          isDense: true,
                          fillColor: palette.surfaceElevated,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                            borderSide: BorderSide(color: palette.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Material(
                      color: palette.primary,
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(
                          LucideIcons.arrowUp,
                          size: 18,
                          color: Colors.white,
                        ),
                        tooltip: 'Send reply',
                        onPressed: _handleComposerSend,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _answerLabel(QuestionnaireQuestion question, String answerId) {
    if (answerId.startsWith('free_text:')) {
      return answerId.substring('free_text:'.length);
    }
    return question.options
            .where((o) => o.id == answerId)
            .map((o) => o.label)
            .firstOrNull ??
        answerId;
  }
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: palette.primarySoft,
            shape: BoxShape.circle,
          ),
          child: Icon(LucideIcons.cpu, size: 16, color: palette.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text, this.attachmentLabel});

  final String text;
  final String? attachmentLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final onPrimary = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF07211E)
        : Colors.white;
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: palette.primary,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: onPrimary),
              ),
              if (attachmentLabel != null) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.image, size: 13, color: onPrimary),
                    const SizedBox(width: 4),
                    Text(
                      attachmentLabel!,
                      style: TextStyle(color: onPrimary, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineSafetyCard extends StatelessWidget {
  const _InlineSafetyCard({
    required this.confirmed,
    required this.onYesHazard,
    required this.onNoHazards,
  });

  final bool confirmed;
  final VoidCallback onYesHazard;
  final VoidCallback onNoHazards;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(left: 40),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
          color: confirmed ? palette.primary : palette.warning,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                confirmed ? LucideIcons.shieldCheck : LucideIcons.shieldAlert,
                size: 18,
                color: confirmed ? palette.primary : palette.warningOnSurface,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  confirmed
                      ? 'Safety check passed'
                      : 'Quick safety check (required)',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            confirmed
                ? 'No swelling, smoke, idle overheating, or liquid exposure reported.'
                : 'Are you noticing any of these right now?',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (!confirmed) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                StatusChip(
                  label: 'Swelling / lifted screen',
                  kind: StatusChipKind.possible,
                ),
                StatusChip(
                  label: 'Smoke or burning smell',
                  kind: StatusChipKind.possible,
                ),
                StatusChip(
                  label: 'Hot while idle',
                  kind: StatusChipKind.possible,
                ),
                StatusChip(
                  label: 'Recent liquid spill',
                  kind: StatusChipKind.possible,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onYesHazard,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.critical,
                      side: BorderSide(color: palette.critical),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                    ),
                    child: const Text('Yes, I see one'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: onNoHazards,
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                    ),
                    child: const Text('No, none'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: palette.primary),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
