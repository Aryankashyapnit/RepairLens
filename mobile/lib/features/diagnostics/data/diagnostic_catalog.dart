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

class DeviceCategoryMeta {
  const DeviceCategoryMeta({
    required this.id,
    required this.label,
    required this.supportStatus,
    required this.brandsAndModels,
  });

  final String id;
  final String label;
  final String supportStatus; // 'supported' | 'experimental' | 'unsupported'
  final Map<String, List<String>> brandsAndModels;
}

abstract final class DiagnosticCatalog {
  static const List<DeviceCategoryMeta> deviceCategories = [
    DeviceCategoryMeta(
      id: 'smartphones',
      label: 'Smartphones',
      supportStatus: 'supported',
      brandsAndModels: brandsAndModels,
    ),
    DeviceCategoryMeta(
      id: 'laptops',
      label: 'Computers',
      supportStatus: 'experimental',
      brandsAndModels: {
        'Apple': ['MacBook Air M3', 'MacBook Pro 14', 'iMac'],
        'Dell': ['XPS 13', 'Inspiron 15', 'Latitude 5440'],
        'HP': ['Pavilion 15', 'Envy x360', 'Victus 16'],
        'Lenovo': ['ThinkPad X1', 'IdeaPad Slim 5', 'Legion 5'],
        'Asus': ['Zenbook 14', 'ROG Strix', 'VivoBook 16'],
      },
    ),
    DeviceCategoryMeta(
      id: 'air_conditioners',
      label: 'AC',
      supportStatus: 'experimental',
      brandsAndModels: {
        'LG': ['Dual Inverter Split AC', 'Window Inverter AC'],
        'Daikin': ['Split Inverter 1.5T', 'Standard Split AC'],
        'Voltas': ['1.5T Inverter Split', 'Window AC'],
        'Samsung': ['WindFree Split AC', 'Convertible 5-in-1'],
        'Blue Star': ['Inverter Split AC', 'Fixed Speed Split'],
      },
    ),
    DeviceCategoryMeta(
      id: 'refrigerators',
      label: 'Refrigerator',
      supportStatus: 'experimental',
      brandsAndModels: {
        'LG': ['Frost-Free Double Door', 'Side-by-Side', 'Single Door'],
        'Samsung': ['Digital Inverter Double Door', 'French Door'],
        'Whirlpool': ['Intellifresh Double Door', 'Single Door'],
        'Haier': ['Bottom Mounted Fridge', 'Side-by-Side'],
      },
    ),
    DeviceCategoryMeta(
      id: 'washing_machines',
      label: 'Washing machine',
      supportStatus: 'experimental',
      brandsAndModels: {
        'LG': ['Direct Drive Front Load', 'Top Load Smart Inverter'],
        'Samsung': ['EcoBubble Front Load', 'Wobble Top Load'],
        'Bosch': ['Serie 6 Front Load', 'Serie 4 Front Load'],
        'IFB': ['Senator Front Load', 'Executive Top Load'],
        'Whirlpool': ['360 Bloomwash Top Load', 'FreshCare Front Load'],
      },
    ),
    DeviceCategoryMeta(
      id: 'televisions',
      label: 'TV',
      supportStatus: 'experimental',
      brandsAndModels: {
        'Sony': ['Bravia OLED', 'Bravia 4K LED'],
        'LG': ['OLED C-Series', '4K UHD Smart TV'],
        'Samsung': ['QLED 4K', 'Crystal UHD'],
        'Xiaomi': ['Smart TV X Series', 'OLED Vision'],
      },
    ),
    DeviceCategoryMeta(
      id: 'kitchen_appliances',
      label: 'Kitchen appliances',
      supportStatus: 'unsupported',
      brandsAndModels: {},
    ),
    DeviceCategoryMeta(
      id: 'electrical_equipment',
      label: 'Electrical equipment',
      supportStatus: 'unsupported',
      brandsAndModels: {},
    ),
    DeviceCategoryMeta(
      id: 'auto',
      label: 'All devices',
      supportStatus: 'experimental',
      brandsAndModels: brandsAndModels,
    ),
  ];

  static Map<String, List<String>> brandsForCategory(String categoryId) {
    for (final c in deviceCategories) {
      if (c.id == categoryId && c.brandsAndModels.isNotEmpty) {
        return c.brandsAndModels;
      }
    }
    return brandsAndModels;
  }

  static List<SafetyHazardItem> safetyHazardsForCategory(String categoryId) {
    if (categoryId == 'auto' ||
        categoryId == 'smartphones' ||
        categoryId == 'laptops') {
      return safetyHazards;
    }
    if (categoryId == 'air_conditioners' || categoryId == 'refrigerators') {
      return const [
        SafetyHazardItem(
          id: 'electrical_shock',
          title: 'Electric shock or tingling on casing',
          subtitle: 'Shock when touching metal frame or plug',
          isCritical: true,
        ),
        SafetyHazardItem(
          id: 'smoke_or_sparks',
          title: 'Smoke, burning smell, or sparks',
          subtitle: 'Active electrical or melted plug hazard',
          isCritical: true,
        ),
        SafetyHazardItem(
          id: 'gas_or_refrigerant',
          title: 'Hissing pipe or chemical/gas odor',
          subtitle: 'Possible refrigerant or gas leak',
          isCritical: true,
        ),
        SafetyHazardItem(
          id: 'liquid_exposure',
          title: 'Water leaking onto live plug or wiring',
          subtitle: 'Mains electricity near standing water',
          isCritical: true,
        ),
      ];
    }
    return const [
      SafetyHazardItem(
        id: 'electrical_shock',
        title: 'Electric shock or tripping breaker',
        subtitle: 'Tingling on metal body or MCB tripping repeatedly',
        isCritical: true,
      ),
      SafetyHazardItem(
        id: 'smoke_or_sparks',
        title: 'Smoke, burning smell, or sparks',
        subtitle: 'Active electrical or thermal hazard',
        isCritical: true,
      ),
      SafetyHazardItem(
        id: 'liquid_exposure',
        title: 'Water contacting power cord or controls',
        subtitle: 'Water and mains electricity exposure',
        isCritical: true,
      ),
      SafetyHazardItem(
        id: 'moving_parts',
        title: 'Exposed moving parts or damaged enclosure',
        subtitle: 'Broken guard, latch, or sharp exposed components',
        isCritical: true,
      ),
    ];
  }

  static const Map<String, List<String>> brandsAndModels = {
    'Vivo': ['Vivo X200', 'Vivo V40 Pro', 'Vivo T3 5G', 'Vivo Y200'],
    'Oppo': ['Oppo Find X8', 'Oppo Reno 12 Pro', 'Oppo F27 Pro+', 'Oppo A3 Pro'],
    'Realme': ['Realme GT 6', 'Realme 13 Pro+', 'Realme Narzo 70', 'Realme P1 5G'],
    'Xiaomi': ['Xiaomi 14', 'Redmi Note 13 Pro', 'POCO F6', 'Redmi 13 5G'],
    'Samsung': ['Galaxy S24 Ultra', 'Galaxy S23', 'Galaxy A55', 'Galaxy M35'],
    'Motorola': ['Edge 50 Pro', 'Moto G85', 'Razr 50', 'Moto G64'],
    'OnePlus': ['OnePlus 13', 'OnePlus 12', 'OnePlus Nord 4', 'OnePlus Nord CE 4'],
    'Apple': ['iPhone 16 Pro', 'iPhone 15', 'iPhone 14', 'iPhone 13'],
    'Google': ['Pixel 9 Pro', 'Pixel 8', 'Pixel 7a', 'Pixel 6a'],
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

  static List<QuestionnaireQuestion> followUpQuestionsForCategory(
    String categoryId,
  ) {
    if (categoryId == 'air_conditioners') {
      return const [
        QuestionnaireQuestion(
          id: 'ac_cooling',
          eyebrow: 'ADAPTIVE CHECK',
          prompt: 'What is the main issue with the air conditioner?',
          helper: 'Choose what you directly observe.',
          options: [
            QuestionnaireOption(id: 'not_cooling', label: 'Blows warm air'),
            QuestionnaireOption(id: 'water_leak', label: 'Dripping water'),
            QuestionnaireOption(id: 'error_code', label: 'Blinking error code'),
            QuestionnaireOption(id: 'no_power', label: "Won't turn on"),
          ],
        ),
        QuestionnaireQuestion(
          id: 'ac_outdoor',
          eyebrow: 'ADAPTIVE CHECK',
          prompt: 'Is the outdoor unit fan running during cooling?',
          helper: 'Check from a safe distance without opening covers.',
          options: [
            QuestionnaireOption(id: 'running', label: 'Yes, spinning normally'),
            QuestionnaireOption(id: 'not_running', label: 'No, fan stopped'),
            QuestionnaireOption(id: 'unsure', label: 'Cannot see / unsure'),
          ],
        ),
      ];
    }
    if (categoryId == 'refrigerators') {
      return const [
        QuestionnaireQuestion(
          id: 'fridge_zone',
          eyebrow: 'ADAPTIVE CHECK',
          prompt: 'Which compartment is having the cooling issue?',
          helper: 'Helps narrow down airflow vs compressor behavior.',
          options: [
            QuestionnaireOption(id: 'fridge_only', label: 'Fridge warm, freezer cold'),
            QuestionnaireOption(id: 'both_warm', label: 'Both warm'),
            QuestionnaireOption(id: 'frost', label: 'Heavy frost buildup'),
            QuestionnaireOption(id: 'water_leak', label: 'Leaking water'),
          ],
        ),
        QuestionnaireQuestion(
          id: 'fridge_sound',
          eyebrow: 'ADAPTIVE CHECK',
          prompt: 'What sound do you hear from the back of the fridge?',
          helper: 'Listen without moving or unplugging unless unsafe.',
          options: [
            QuestionnaireOption(id: 'hum', label: 'Normal steady hum'),
            QuestionnaireOption(id: 'clicking', label: 'Repeated clicking'),
            QuestionnaireOption(id: 'silent', label: 'Completely silent'),
          ],
        ),
      ];
    }
    if (categoryId == 'washing_machines') {
      return const [
        QuestionnaireQuestion(
          id: 'wm_stage',
          eyebrow: 'ADAPTIVE CHECK',
          prompt: 'At which stage does the washing machine stop or fail?',
          helper: 'Select the closest stage.',
          options: [
            QuestionnaireOption(id: 'no_fill', label: "Won't fill with water"),
            QuestionnaireOption(id: 'no_drain', label: "Won't drain"),
            QuestionnaireOption(id: 'no_spin', label: "Won't spin / shakes"),
            QuestionnaireOption(id: 'door_locked', label: 'Door stays locked'),
          ],
        ),
      ];
    }
    if (categoryId == 'televisions') {
      return const [
        QuestionnaireQuestion(
          id: 'tv_symptom',
          eyebrow: 'ADAPTIVE CHECK',
          prompt: 'What do you see and hear on the TV?',
          helper: 'Select the closest observation.',
          options: [
            QuestionnaireOption(id: 'sound_no_pic', label: 'Sound works, screen black'),
            QuestionnaireOption(id: 'lines', label: 'Lines or spots on screen'),
            QuestionnaireOption(id: 'no_signal', label: 'HDMI / No Signal'),
            QuestionnaireOption(id: 'no_power', label: 'No standby light'),
          ],
        ),
      ];
    }
    if (categoryId == 'laptops') {
      return const [
        QuestionnaireQuestion(
          id: 'lap_symptom',
          eyebrow: 'ADAPTIVE CHECK',
          prompt: 'What best describes the computer issue?',
          helper: 'Select the closest observation.',
          options: [
            QuestionnaireOption(id: 'no_power', label: 'No power / battery drain'),
            QuestionnaireOption(id: 'hot_fan', label: 'Loud fan or overheating'),
            QuestionnaireOption(id: 'black_screen', label: 'Fans spin, black screen'),
            QuestionnaireOption(id: 'slow_boot', label: 'Boot error or freezing'),
          ],
        ),
      ];
    }
    return followUpQuestions;
  }
}
