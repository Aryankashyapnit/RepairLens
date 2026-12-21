import '../domain/diagnostic_models.dart';

class SymptomOption {
  const SymptomOption({
    required this.id,
    required this.title,
    required this.category,
  });

  final String id;
  final String title;
  final String category;
}

class QuestionnaireOption {
  const QuestionnaireOption({
    required this.id,
    required this.label,
    this.triggersCriticalWarning = false,
    this.priorityHint,
  });

  final String id;
  final String label;
  final bool triggersCriticalWarning;
  final String? priorityHint;
}

class QuestionnaireQuestion {
  const QuestionnaireQuestion({
    required this.id,
    required this.eyebrow,
    required this.prompt,
    required this.helper,
    required this.options,
  });

  final String id;
  final String eyebrow;
  final String prompt;
  final String helper;
  final List<QuestionnaireOption> options;
}

abstract final class DiagnosticCatalog {
  static const Map<String, List<String>> brandsAndModels = {
    'Apple': ['iPhone 16 Pro', 'iPhone 15', 'iPhone 14', 'iPhone 13'],
    'Samsung': ['Galaxy S24 Ultra', 'Galaxy S23', 'Galaxy A55', 'Galaxy S22'],
    'Google': ['Pixel 9 Pro', 'Pixel 8', 'Pixel 7a', 'Pixel 6'],
    'OnePlus': ['OnePlus 13', 'OnePlus 12', 'OnePlus Nord 4', 'OnePlus 11'],
    'Xiaomi': ['Xiaomi 14', 'Redmi Note 13 Pro', 'POCO F6', 'Xiaomi 13'],
    'Motorola': ['Edge 50 Pro', 'Moto G85', 'Razr 50', 'Edge 40'],
  };

  static const List<SafetyHazardItem> safetyHazards = [
    SafetyHazardItem(
      id: 'battery_swelling',
      title: 'Battery swelling or lifted screen',
      subtitle: 'Device back or screen bulges outward',
      isCritical: true,
    ),
    SafetyHazardItem(
      id: 'smoke_or_sparks',
      title: 'Smoke, burning smell, or sparks',
      subtitle: 'Active thermal or electrical hazard',
      isCritical: true,
    ),
    SafetyHazardItem(
      id: 'idle_overheating',
      title: 'Overheating while idle',
      subtitle: 'Too hot to hold even with screen off',
      isCritical: true,
    ),
    SafetyHazardItem(
      id: 'liquid_exposure',
      title: 'Recent liquid exposure',
      subtitle: 'Water, rain, steam, or spilled drink',
      isCritical: true,
    ),
    SafetyHazardItem(
      id: 'exposed_glass',
      title: 'Exposed sharp glass or cracked back',
      subtitle: 'Risk of cuts or exposed internal battery',
      isCritical: true,
    ),
  ];

  static const List<String> symptomCategories = [
    'All',
    'Power',
    'Display',
    'Charging',
    'Thermal',
    'Audio',
  ];

  static const List<SymptomOption> symptoms = [
    SymptomOption(
      id: 'rapid_battery_drain',
      title: 'Battery drains rapidly',
      category: 'Power',
    ),
    SymptomOption(
      id: 'unusually_warm',
      title: 'Device feels unusually warm',
      category: 'Thermal',
    ),
    SymptomOption(
      id: 'charging_intermittent',
      title: "Won't charge or intermittent charging",
      category: 'Charging',
    ),
    SymptomOption(
      id: 'screen_flicker',
      title: 'Screen flickering or unresponsive touch',
      category: 'Display',
    ),
    SymptomOption(
      id: 'audio_failure',
      title: 'No sound from speaker or microphone',
      category: 'Audio',
    ),
    SymptomOption(
      id: 'exterior_damage',
      title: 'Cracked screen or visible exterior damage',
      category: 'Display',
    ),
  ];

  static const List<QuestionnaireQuestion> followUpQuestions = [
    QuestionnaireQuestion(
      id: 'onset',
      eyebrow: 'CONFIRMED OBSERVATION CHECK',
      prompt: 'When did you first notice the issue?',
      helper: 'Choose the closest timeframe based on your direct observation.',
      options: [
        QuestionnaireOption(id: 'today', label: 'Today / suddenly'),
        QuestionnaireOption(id: 'past_week', label: 'Within the past week'),
        QuestionnaireOption(
          id: 'gradual',
          label: 'Gradually over weeks or months',
        ),
        QuestionnaireOption(id: 'unsure', label: 'Not sure'),
      ],
    ),
    QuestionnaireQuestion(
      id: 'warmth_context',
      eyebrow: 'CONFIRMED OBSERVATION CHECK',
      prompt: 'When does the phone feel unusually warm?',
      helper: 'Choose the option that best matches what you directly noticed.',
      options: [
        QuestionnaireOption(id: 'charging_only', label: 'Only while charging'),
        QuestionnaireOption(
          id: 'normal_use',
          label: 'During normal apps or browsing',
        ),
        QuestionnaireOption(
          id: 'while_idle',
          label: 'Even while idle / screen off',
          triggersCriticalWarning: true,
          priorityHint: 'Higher priority',
        ),
        QuestionnaireOption(
          id: 'not_warm',
          label: "Doesn't feel warm / not sure",
        ),
      ],
    ),
    QuestionnaireQuestion(
      id: 'recent_event',
      eyebrow: 'CONFIRMED OBSERVATION CHECK',
      prompt: 'Did any event happen right before the symptom started?',
      helper: 'This helps a technician prioritize what to inspect safely.',
      options: [
        QuestionnaireOption(id: 'drop', label: 'Dropped or bumped recently'),
        QuestionnaireOption(
          id: 'new_charger',
          label: 'Used a different cable or adapter',
        ),
        QuestionnaireOption(
          id: 'os_update',
          label: 'Software update or new app',
        ),
        QuestionnaireOption(id: 'none', label: 'None / not sure'),
      ],
    ),
  ];
}
