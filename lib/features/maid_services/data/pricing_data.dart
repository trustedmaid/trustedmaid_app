/// The people question for one service, and its answers.
typedef PeopleQuestion = ({String title, List<Map<String, dynamic>> options});

/// Salary estimates, the same as the calculator on the maid-service website.
/// There is one price list for every area. Keep it in step with the website's
/// `src/data/pricing.js` and `src/components/InteractiveAssistant.jsx`.
class PricingData {
  PricingData._();

  /// Monthly `[from, to]` rates in rupees, by service and daily hours.
  static const Map<String, Map<String, List<int>>> rates = {
    'house_maid': {
      '2h': [6000, 7000],
      '4h': [10000, 12000],
      '6h': [12000, 13000],
      '8h': [16000, 17000],
      '10h': [18000, 19000],
      '12h': [22000, 24000],
      '24h': [25000, 28000],
    },
    'cook': {
      '2h': [6000, 8000],
      '4h': [10000, 12000],
      '6h': [13000, 16000],
      '8h': [16000, 18000],
      '10h': [18000, 21000],
      '12h': [22000, 24000],
      '24h': [28000, 35000],
    },
    'baby_sitter': {
      '2h': [5000, 6000],
      '4h': [8000, 10000],
      '6h': [12000, 14000],
      '8h': [16000, 17000],
      '10h': [18000, 19000],
      '12h': [22000, 24000],
      '24h': [28000, 35000],
    },
    'patient_care': {
      '2h': [5000, 6000],
      '4h': [8000, 10000],
      '6h': [12000, 14000],
      '8h': [16000, 17000],
      '10h': [18000, 19000],
      '12h': [22000, 24000],
      '24h': [28000, 35000],
    },
    'elderly_care': {
      '2h': [5000, 6000],
      '4h': [8000, 10000],
      '6h': [12000, 14000],
      '8h': [16000, 17000],
      '10h': [18000, 19000],
      '12h': [22000, 24000],
      '24h': [28000, 35000],
    },
    'nanny': {
      '2h': [5000, 6000],
      '4h': [8000, 10000],
      '6h': [12000, 14000],
      '8h': [16000, 17000],
      '10h': [18000, 19000],
      '12h': [22000, 24000],
      '24h': [28000, 35000],
    },
    'japa_maid': {
      '2h': [6000, 8000],
      '4h': [10000, 12000],
      '6h': [14000, 16000],
      '8h': [17000, 19000],
      '10h': [20000, 23000],
      '12h': [26000, 28000],
      '24h': [40000, 50000],
    },
  };

  static const Map<String, PeopleQuestion> _peopleQuestions = {
    'cook': (
      title: 'How many people to cook for?',
      options: [
        {'title': '1 to 2 People', 'feeMultiplier': 1.0},
        {'title': '3 to 4 People', 'feeMultiplier': 1.0},
        {'title': '5 to 6 People', 'feeMultiplier': 1.15},
        {'title': '7+ People', 'feeMultiplier': 1.30},
      ],
    ),
    'house_maid': (
      title: 'How many members in your household?',
      options: [
        {'title': '1 to 2 Members', 'feeMultiplier': 1.0},
        {'title': '3 to 4 Members', 'feeMultiplier': 1.0},
        {'title': '5 to 6 Members', 'feeMultiplier': 1.10},
        {'title': '7+ Members', 'feeMultiplier': 1.20},
      ],
    ),
    'baby_sitter': (
      title: 'How many children to care for?',
      options: [
        {'title': '1 Child', 'feeMultiplier': 1.0},
        {'title': '2 Children', 'feeMultiplier': 1.25},
        {'title': '3 or more Children', 'feeMultiplier': 1.50},
      ],
    ),
    'nanny': (
      title: 'How many children to care for?',
      options: [
        {'title': '1 Child', 'feeMultiplier': 1.0},
        {'title': '2 Children', 'feeMultiplier': 1.25},
        {'title': '3 or more Children', 'feeMultiplier': 1.50},
      ],
    ),
    'patient_care': (
      title: 'How many patients need care?',
      options: [
        {'title': '1 Patient', 'feeMultiplier': 1.0},
        {'title': '2 Patients', 'feeMultiplier': 1.50},
      ],
    ),
    'elderly_care': (
      title: 'How many elderly persons need support?',
      options: [
        {'title': '1 Elderly Person', 'feeMultiplier': 1.0},
        {'title': '2 Elderly Persons', 'feeMultiplier': 1.50},
      ],
    ),
  };

  static const PeopleQuestion _defaultPeopleQuestion = (
    title: 'How many people require support?',
    options: [
      {'title': '1 to 2 People', 'feeMultiplier': 1.0},
      {'title': '3 to 4 People', 'feeMultiplier': 1.10},
      {'title': '5 or more People', 'feeMultiplier': 1.25},
    ],
  );

  /// Maps service display titles used in the app to pricing-table keys.
  static const Map<String, String> serviceTitleToKey = {
    'House Maid': 'house_maid',
    'Cook for Home': 'cook',
    'Baby Sitter': 'baby_sitter',
    'Patient Care': 'patient_care',
    'Japa Maid': 'japa_maid',
    'Elderly Care': 'elderly_care',
    'Nanny': 'nanny',
  };

  /// Maps shift display labels (e.g. '2 Hrs') to pricing-table keys.
  static const Map<String, String> shiftTitleToKey = {
    '2 Hrs': '2h',
    '4 Hrs': '4h',
    '5 Hrs': '5h',
    '6 Hrs': '6h',
    '8 Hrs': '8h',
    '10 Hrs': '10h',
    '12 Hrs': '12h',
    '24 Hrs': '24h',
  };

  /// Only a house maid's rate depends on the size of the home.
  static bool asksHomeSize(String serviceTitle) =>
      serviceTitleToKey[serviceTitle] == 'house_maid';

  static PeopleQuestion peopleQuestion(String serviceTitle) =>
      _peopleQuestions[serviceTitleToKey[serviceTitle]] ??
      _defaultPeopleQuestion;

  /// The estimate to show, e.g. "₹10,000 - ₹12,000".
  static String computeEstimatedSalary({
    required String serviceTitle,
    required String shiftTitle,
    double homeMultiplier = 1.0,
    double peopleMultiplier = 1.0,
  }) {
    final shiftKey = shiftTitleToKey[shiftTitle];
    final houseMaid = rates['house_maid']!;
    // The list has no 5-hour rate. Like the website, use the house maid's
    // 4-hour rate when there is none.
    final range =
        rates[serviceTitleToKey[serviceTitle]]?[shiftKey] ??
        houseMaid[shiftKey] ??
        houseMaid['4h']!;

    final multiplier = homeMultiplier * peopleMultiplier;
    final low = (range[0] * multiplier).round();
    final high = (range[1] * multiplier).round();

    return '₹${_formatIndianCurrency(low)} - ₹${_formatIndianCurrency(high)}';
  }

  /// Format an integer to Indian number style (e.g. 25000 → "25,000").
  static String _formatIndianCurrency(int value) {
    final str = value.toString();
    if (str.length <= 3) return str;

    final lastThree = str.substring(str.length - 3);
    String remaining = str.substring(0, str.length - 3);

    // Insert commas every two digits from the right for the remaining part
    if (remaining.isNotEmpty) {
      final buffer = StringBuffer();
      int count = 0;
      for (int i = remaining.length - 1; i >= 0; i--) {
        buffer.write(remaining[i]);
        count++;
        if (count == 2 && i > 0) {
          buffer.write(',');
          count = 0;
        }
      }
      remaining = buffer.toString().split('').reversed.join();
    }

    return '$remaining,$lastThree';
  }
}
