import '../ai/models.dart';
import 'finance_repository.dart';
import 'investment_analysis.dart';
import 'investment_models.dart';

/// Deterministic Capstone demo dataset required for live demos, device QA,
/// and the AI presenter video (36 transactions, 3 budgets, 2 goals, 2 theses
/// with 4 conditions & dated evidence each, 2 holdings, starter AI chat).
Future<CapstoneDemoSummary> seedCapstoneDemoDataset(
  FinanceRepository repository, {
  DateTime? now,
}) async {
  final anchor = now ?? DateTime.now();
  final today = DateTime(anchor.year, anchor.month, anchor.day);
  final prevMonthYear = anchor.month == 1 ? anchor.year - 1 : anchor.year;
  final prevMonthNum = anchor.month == 1 ? 12 : anchor.month - 1;
  DateTime cur(int dayOffset, [int hour = 12, int minute = 0]) {
    final targetDay = (today.day - dayOffset).clamp(1, today.day);
    return DateTime(today.year, today.month, targetDay, hour, minute);
  }

  DateTime prev(int day, [int hour = 14]) =>
      DateTime(prevMonthYear, prevMonthNum, day, hour);

  // 36 KZT transactions (5 income, 31 expenses; current-month Food = 71,500 ₸ > 65,000 ₸ limit).
  final transactions = <FinanceTransaction>[
    // Current month income (3)
    FinanceTransaction(
      amount: 47135,
      isIncome: true,
      category: 'Income',
      merchant: 'University stipend',
      occurredAt: cur(12, 9, 0),
      note: 'Monthly student stipend',
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 85000,
      isIncome: true,
      category: 'Income',
      merchant: 'Part-time math tutoring',
      occurredAt: cur(6, 18, 30),
      note: 'Weekly student tutoring sessions',
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 45000,
      isIncome: true,
      category: 'Income',
      merchant: 'UI design freelance task',
      occurredAt: cur(2, 16, 15),
      note: 'Landing page wireframe',
      source: 'Demo dataset',
    ),
    // Current month Food (11 entries totaling 71,500 ₸)
    FinanceTransaction(
      amount: 14500,
      isIncome: false,
      category: 'Food',
      merchant: 'Magnum Supermarket',
      occurredAt: cur(0, 19, 10),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 6800,
      isIncome: false,
      category: 'Food',
      merchant: 'Wolt food delivery',
      occurredAt: cur(1, 20, 45),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 2400,
      isIncome: false,
      category: 'Food',
      merchant: 'Campus canteen',
      occurredAt: cur(2, 13, 15),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 1950,
      isIncome: false,
      category: 'Food',
      merchant: 'Coffee Boom',
      occurredAt: cur(3, 10, 20),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 11200,
      isIncome: false,
      category: 'Food',
      merchant: 'Small Groceries',
      occurredAt: cur(4, 18, 40),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 7400,
      isIncome: false,
      category: 'Food',
      merchant: 'Glovo delivery',
      occurredAt: cur(5, 21, 5),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 2800,
      isIncome: false,
      category: 'Food',
      merchant: 'Student cafeteria',
      occurredAt: cur(6, 13, 0),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 9600,
      isIncome: false,
      category: 'Food',
      merchant: 'Green Bazaar produce',
      occurredAt: cur(7, 17, 25),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 2250,
      isIncome: false,
      category: 'Food',
      merchant: 'Zebra Coffee',
      occurredAt: cur(8, 9, 50),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 8100,
      isIncome: false,
      category: 'Food',
      merchant: 'Yandex Eats',
      occurredAt: cur(9, 20, 15),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 4500,
      isIncome: false,
      category: 'Food',
      merchant: 'Bakery & lunch box',
      occurredAt: cur(10, 14, 10),
      source: 'Demo dataset',
    ),
    // Current month Transport (5 entries totaling 16,200 ₸ <= 25,000 ₸)
    FinanceTransaction(
      amount: 3200,
      isIncome: false,
      category: 'Transport',
      merchant: 'Onay / Astana LRT pass',
      occurredAt: cur(11, 8, 30),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 2400,
      isIncome: false,
      category: 'Transport',
      merchant: 'Yandex Go taxi',
      occurredAt: cur(7, 22, 10),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 3100,
      isIncome: false,
      category: 'Transport',
      merchant: 'Indrive city ride',
      occurredAt: cur(5, 8, 45),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 4500,
      isIncome: false,
      category: 'Transport',
      merchant: 'Bus card top-up',
      occurredAt: cur(3, 11, 0),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 3000,
      isIncome: false,
      category: 'Transport',
      merchant: 'Late evening taxi',
      occurredAt: cur(1, 23, 5),
      source: 'Demo dataset',
    ),
    // Current month Shopping (3 entries totaling 24,500 ₸ <= 35,000 ₸)
    FinanceTransaction(
      amount: 12900,
      isIncome: false,
      category: 'Shopping',
      merchant: 'Meloman Textbooks',
      occurredAt: cur(8, 15, 20),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 6800,
      isIncome: false,
      category: 'Shopping',
      merchant: 'Kaspi Marketplace accessories',
      occurredAt: cur(4, 16, 0),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 4800,
      isIncome: false,
      category: 'Shopping',
      merchant: 'Stationery & notebook',
      occurredAt: cur(2, 12, 30),
      source: 'Demo dataset',
    ),
    // Current month Bills, Health, Other (6 entries)
    FinanceTransaction(
      amount: 4990,
      isIncome: false,
      category: 'Bills',
      merchant: 'Beeline Mobile Plan',
      occurredAt: cur(10, 10, 0),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 6500,
      isIncome: false,
      category: 'Bills',
      merchant: 'Dormitory Wi-Fi & utilities',
      occurredAt: cur(9, 11, 30),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 3200,
      isIncome: false,
      category: 'Bills',
      merchant: 'Cloud storage & student tools',
      occurredAt: cur(5, 12, 0),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 5400,
      isIncome: false,
      category: 'Health',
      merchant: 'Europharma Pharmacy',
      occurredAt: cur(6, 16, 45),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 3900,
      isIncome: false,
      category: 'Health',
      merchant: 'Campus clinic checkup',
      occurredAt: cur(3, 15, 0),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 4200,
      isIncome: false,
      category: 'Other',
      merchant: 'Printing & binding',
      occurredAt: cur(1, 14, 20),
      source: 'Demo dataset',
    ),
    // Previous month transactions (8 entries)
    FinanceTransaction(
      amount: 47135,
      isIncome: true,
      category: 'Income',
      merchant: 'University stipend',
      occurredAt: prev(5, 9),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 75000,
      isIncome: true,
      category: 'Income',
      merchant: 'Part-time tutoring',
      occurredAt: prev(18, 18),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 38200,
      isIncome: false,
      category: 'Food',
      merchant: 'Previous month groceries',
      occurredAt: prev(12, 19),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 21500,
      isIncome: false,
      category: 'Food',
      merchant: 'Previous month dining & coffee',
      occurredAt: prev(22, 14),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 17400,
      isIncome: false,
      category: 'Transport',
      merchant: 'Previous month transit',
      occurredAt: prev(15, 10),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 26000,
      isIncome: false,
      category: 'Shopping',
      merchant: 'Previous month winter wear',
      occurredAt: prev(19, 17),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 11490,
      isIncome: false,
      category: 'Bills',
      merchant: 'Previous month telecom & bills',
      occurredAt: prev(8, 11),
      source: 'Demo dataset',
    ),
    FinanceTransaction(
      amount: 4600,
      isIncome: false,
      category: 'Other',
      merchant: 'Previous month study supplies',
      occurredAt: prev(24, 15),
      source: 'Demo dataset',
    ),
  ];

  for (final tx in transactions) {
    await repository.saveTransaction(tx);
  }

  // 3 monthly budgets (Food intentionally over budget for budget alert demo).
  const budgets = {'Food': 65000, 'Transport': 25000, 'Shopping': 35000};
  for (final entry in budgets.entries) {
    await repository.saveBudget(entry.key, entry.value);
  }

  // 2 savings goals matching Paper p.15 & Video Scene 1:00–1:35.
  await repository.saveGoal(
    SavingsGoal(
      name: 'Laptop',
      target: 180000,
      saved: 0,
      deadline: DateTime(today.year, today.month + 9, 1),
      purpose: 'Study equipment (20 000 ₸/month plan)',
    ),
  );
  final emergencyId = await repository.saveGoal(
    SavingsGoal(
      name: 'Emergency fund',
      target: 300000,
      saved: 0,
      deadline: DateTime(today.year, today.month + 6, 1),
      purpose: 'Three-month student reserve',
    ),
  );
  await repository.addContribution(emergencyId, 120000);

  // 2 Investment Theses (4 conditions + 3+ dated evidence records each).
  // Thesis 1: HSBK (supported)
  final hsbkId = await repository.saveInvestmentThesis(
    InvestmentThesis(
      securityName: 'Halyk Bank',
      ticker: 'HSBK',
      exchange: 'KASE',
      identifier: 'KZ000A0LE0S4',
      rationale:
          'Strong retail/SME deposit franchise and capital buffer supporting consistent dividend capacity in Kazakhstan.',
      horizon: '18–24 months (educational thesis)',
      assumptions:
          'Return on equity remains above 25% while cost-to-income stays disciplined below 35%.',
      risks:
          'Higher credit provisioning or regulatory changes to bank fee caps.',
      invalidationConditions:
          'ROE falls below 25%, cost-to-income rises above 35%, or capital adequacy K2 drops below 18%.',
      createdAt: anchor.subtract(const Duration(days: 20)),
      updatedAt: anchor.subtract(const Duration(days: 2)),
    ),
  );
  final hsbkConditions = <ThesisCondition>[
    ThesisCondition(
      thesisId: hsbkId,
      description: 'Return on equity (ROE) stays at or above 25%',
      metric: 'ROE (%)',
      comparator: ConditionComparator.atLeast,
      threshold: 25.0,
      observedValue: 31.2,
      reportingPeriod: 'Q3 2026',
      source: 'KASE Q3 2026 interim disclosure',
      evidenceNote:
          '2026-11-18: Annualized ROE reported at 31.2%, comfortably above the 25% threshold.',
    ),
    ThesisCondition(
      thesisId: hsbkId,
      description: 'Cost-to-income ratio remains at or below 35%',
      metric: 'Cost-to-income (%)',
      comparator: ConditionComparator.atMost,
      threshold: 35.0,
      observedValue: 28.4,
      reportingPeriod: 'Q3 2026',
      source: 'KASE Q3 2026 interim disclosure',
      evidenceNote:
          '2026-11-18: Operating efficiency held at 28.4% despite digital investments.',
    ),
    ThesisCondition(
      thesisId: hsbkId,
      description: 'Capital adequacy K2 stays at or above 18%',
      metric: 'K2 ratio (%)',
      comparator: ConditionComparator.atLeast,
      threshold: 18.0,
      observedValue: 19.6,
      reportingPeriod: '2026-10-31',
      source: 'NBK prudential filing',
      evidenceNote:
          '2026-11-12: Capital adequacy ratio stood at 19.6% above internal target.',
    ),
    ThesisCondition(
      thesisId: hsbkId,
      description: 'Dividend payout ratio stays at or above 50%',
      metric: 'Payout ratio (%)',
      comparator: ConditionComparator.atLeast,
      threshold: 50.0,
      observedValue: 55.0,
      reportingPeriod: 'FY 2025',
      source: 'Annual general meeting release',
      evidenceNote:
          '2026-05-25: Approved distribution equaled 55.0% of net earnings.',
    ),
  ];
  final savedHsbkConditions = <ThesisCondition>[];
  for (final cond in hsbkConditions) {
    final id = await repository.saveThesisCondition(cond);
    savedHsbkConditions.add(
      ThesisCondition(
        id: id,
        thesisId: hsbkId,
        description: cond.description,
        metric: cond.metric,
        comparator: cond.comparator,
        threshold: cond.threshold,
        observedValue: cond.observedValue,
        reportingPeriod: cond.reportingPeriod,
        source: cond.source,
        evidenceNote: cond.evidenceNote,
      ),
    );
  }
  final hsbkThesis = (await repository.investmentTheses()).firstWhere(
    (t) => t.id == hsbkId,
  );
  await repository.saveThesisAssessment(
    analyzeThesis(hsbkThesis, savedHsbkConditions),
  );

  // Thesis 2: AIRA (contradicted invalidation condition + 1 insufficient qualitative condition)
  final airaId = await repository.saveInvestmentThesis(
    InvestmentThesis(
      securityName: 'Air Astana',
      ticker: 'AIRA',
      exchange: 'KASE',
      identifier: 'KZ1C00004050',
      rationale:
          'Regional passenger demand growth and fleet expansion across Central Asia and Caucasus routes.',
      horizon: '24 months (educational thesis)',
      assumptions:
          'Load factor stays above 80% and jet fuel stays below 28% of operating expenses.',
      risks:
          'Jet fuel price spikes, tenge depreciation on USD leases, and engine maintenance delays.',
      invalidationConditions:
          'Reconsider thesis if jet fuel share exceeds 28% of operating expenses or leverage exceeds 2.0x.',
      createdAt: anchor.subtract(const Duration(days: 15)),
      updatedAt: anchor.subtract(const Duration(days: 1)),
    ),
  );
  final airaConditions = <ThesisCondition>[
    ThesisCondition(
      thesisId: airaId,
      description: 'Jet fuel share of operating expenses remains at or below 28%',
      metric: 'Fuel / Opex (%)',
      comparator: ConditionComparator.atMost,
      threshold: 28.0,
      observedValue: 33.5,
      reportingPeriod: 'Q3 2026',
      source: 'Air Astana Q3 2026 financial release',
      evidenceNote:
          '2026-11-14: Fuel share climbed to 33.5% of operating costs, triggering invalidation condition.',
    ),
    ThesisCondition(
      thesisId: airaId,
      description: 'Passenger load factor remains at or above 80%',
      metric: 'Load factor (%)',
      comparator: ConditionComparator.atLeast,
      threshold: 80.0,
      observedValue: 82.4,
      reportingPeriod: 'Q3 2026',
      source: 'KASE Q3 operating update',
      evidenceNote:
          '2026-11-05: Average load factor reached 82.4% across core routes.',
    ),
    ThesisCondition(
      thesisId: airaId,
      description: 'Net debt / EBITDAR remains at or below 2.0x',
      metric: 'Net debt / EBITDAR',
      comparator: ConditionComparator.atMost,
      threshold: 2.0,
      observedValue: 1.7,
      reportingPeriod: 'Q3 2026',
      source: 'Condensed interim balance sheet',
      evidenceNote:
          '2026-11-14: Net leverage stayed below the 2.0x ceiling at 1.7x.',
    ),
    ThesisCondition(
      thesisId: airaId,
      description:
          'On-time A321neo fleet delivery schedule without unscheduled engine groundings',
      metric: 'Fleet schedule status',
      comparator: ConditionComparator.atLeast,
      threshold: null,
      observedValue: null,
      reportingPeriod: '2026-11-20',
      source: 'Management commentary',
      evidenceNote:
          '2026-11-20: Qualitative operational update; cannot be verified numerically.',
    ),
  ];
  final savedAiraConditions = <ThesisCondition>[];
  for (final cond in airaConditions) {
    final id = await repository.saveThesisCondition(cond);
    savedAiraConditions.add(
      ThesisCondition(
        id: id,
        thesisId: airaId,
        description: cond.description,
        metric: cond.metric,
        comparator: cond.comparator,
        threshold: cond.threshold,
        observedValue: cond.observedValue,
        reportingPeriod: cond.reportingPeriod,
        source: cond.source,
        evidenceNote: cond.evidenceNote,
      ),
    );
  }
  final airaThesis = (await repository.investmentTheses()).firstWhere(
    (t) => t.id == airaId,
  );
  await repository.saveThesisAssessment(
    analyzeThesis(airaThesis, savedAiraConditions),
  );

  // 2 sample portfolio holdings for Macro / Ripple scenario.
  await repository.savePortfolioHolding(
    const PortfolioHolding(
      securityName: 'Halyk Bank',
      ticker: 'HSBK',
      marketValueKzt: 350000,
      fxSensitivityPctPerPct: 0.15,
      oilSensitivityPctPerPct: 0.10,
      rateSensitivityPctPerPoint: 0.80,
    ),
  );
  await repository.savePortfolioHolding(
    const PortfolioHolding(
      securityName: 'Kazatomprom',
      ticker: 'KZAP',
      marketValueKzt: 250000,
      fxSensitivityPctPerPct: 0.65,
      oilSensitivityPctPerPct: 0.05,
      rateSensitivityPctPerPoint: -0.25,
    ),
  );
  await repository.saveInvestmentSetting('scenario_type', 'tengeDepreciation');
  await repository.saveInvestmentSetting('scenario_magnitude', '10.0');

  // Starter AI conversation turn.
  await repository.clearAIMessages();
  await repository.saveAIMessage(
    AIMessage.user('Summarize my current budget and Laptop goal.'),
  );
  await repository.saveAIMessage(
    AIMessage.assistant(
      'Here is a summary from your saved SmartSave demo records:\n'
      '- **Food budget**: **71 500 ₸** spent of **65 000 ₸** (over by **6 500 ₸**); Transport and Shopping are within their monthly limits.\n'
      '- **Laptop goal**: **0 ₸** saved of **180 000 ₸** with 9 months remaining — **20 000 ₸/month** is needed to stay on schedule.\n\n'
      '*Educational summary based on your saved demo data, not financial advice.*',
    ),
  );

  return CapstoneDemoSummary(
    transactionCount: transactions.length,
    budgetCount: budgets.length,
    goalCount: 2,
    thesisCount: 2,
    holdingCount: 2,
    aiMessageCount: 2,
  );
}

class CapstoneDemoSummary {
  const CapstoneDemoSummary({
    required this.transactionCount,
    required this.budgetCount,
    required this.goalCount,
    required this.thesisCount,
    required this.holdingCount,
    required this.aiMessageCount,
  });

  final int transactionCount;
  final int budgetCount;
  final int goalCount;
  final int thesisCount;
  final int holdingCount;
  final int aiMessageCount;
}
