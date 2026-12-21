import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/repair_lens_app_bar.dart';
import '../../../core/widgets/selectable_option_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../application/diagnostic_controller.dart';
import '../data/diagnostic_catalog.dart';

/// Screen 9: Interactive Diagnostic Questionnaire (Step 4 of 4)
class QuestionnaireScreen extends ConsumerWidget {
  const QuestionnaireScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final state = ref.watch(diagnosticControllerProvider);
    final notifier = ref.read(diagnosticControllerProvider.notifier);

    const questions = DiagnosticCatalog.followUpQuestions;
    final idx = state.currentQuestionIndex.clamp(0, questions.length - 1);
    final question = questions[idx];
    final selectedId = state.questionnaireAnswers[question.id];
    final isLast = idx == questions.length - 1;

    return Scaffold(
      appBar: RepairLensAppBar(
        title: 'Follow-up Questions',
        onBack: () {
          if (idx > 0) {
            notifier.setQuestionIndex(idx - 1);
          } else {
            context.pop();
          }
        },
      ),
      body: Column(
        children: [
          StepProgressBar(
            currentStep: 4,
            totalSteps: 4,
            label: 'Step 4 of 4 · Question ${idx + 1} of ${questions.length}',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                DeviceBadge(
                  label: '${state.device.brand} ${state.device.model}',
                  icon: LucideIcons.smartphone,
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.eyebrow,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: palette.primary),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        question.prompt,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        question.helper,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      ...question.options.map(
                        (opt) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: SelectableOptionCard(
                            title: opt.label,
                            selected: selectedId == opt.id,
                            trailing: opt.priorityHint != null
                                ? StatusChip(
                                    label: opt.priorityHint!,
                                    kind: StatusChipKind.possible,
                                    icon: LucideIcons.alertTriangle,
                                  )
                                : null,
                            onTap: () {
                              notifier.answerQuestion(
                                question.id,
                                opt.id,
                                triggersCritical: opt.triggersCriticalWarning,
                                hazardLabel: opt.label,
                              );
                              if (opt.triggersCriticalWarning) {
                                context.go('/safety/critical');
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: palette.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.info,
                        size: 16,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Selecting "Even while idle / screen off" triggers a critical battery safety warning.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          StickyActionBar(
            children: [
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Previous',
                      onPressed: () {
                        if (idx > 0) {
                          notifier.setQuestionIndex(idx - 1);
                        } else {
                          context.pop();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: isLast ? 'View Summary' : 'Next Question',
                      isLoading: state.isSubmitting,
                      onPressed: selectedId == null
                          ? null
                          : () async {
                              if (!isLast) {
                                notifier.setQuestionIndex(idx + 1);
                              } else {
                                await notifier.generateReport();
                                if (context.mounted) {
                                  context.push('/diagnose/report');
                                }
                              }
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
