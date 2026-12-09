import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:smart_save/ai/ai_assistant_service.dart';
import 'package:smart_save/ai/models.dart';
import 'package:smart_save/ai/openrouter_provider.dart';
import 'package:smart_save/data/deposits_snapshot.dart';
import 'package:smart_save/data/finance_repository.dart';
import 'package:smart_save/data/financial_math.dart';
import 'package:smart_save/data/investment_models.dart';
import 'package:smart_save/data/metrics_service.dart';
import 'package:smart_save/data/providers.dart';
import 'package:smart_save/features/advice/financial_assistant_service.dart';
import 'package:smart_save/features/invest/invest_hub_screen.dart';
import 'package:smart_save/features/invest/invest_screen.dart';
import 'package:smart_save/features/invest/investment_intelligence_screen.dart';
import 'package:smart_save/features/invest/stocks_screen.dart';
import 'package:smart_save/features/profile/risk_quiz_screen.dart';
import 'package:smart_save/l10n/generated/app_localizations.dart';
import 'package:smart_save/services/auth_service.dart';
import 'package:smart_save/shared/theme.dart';
import 'package:smart_save/shared/widgets.dart';

class _StubAuthService implements AuthService {
  String? _riskProfile = 'moderate';

  @override
  String? getRiskProfile() => _riskProfile;

  @override
  Future<void> setRiskQuizComplete(bool complete, {String? profile}) async {
    if (profile != null) _riskProfile = profile;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubOpenRouterProvider extends OpenRouterProvider {
  _StubOpenRouterProvider() : super(baseUrl: 'https://example.invalid');

  double? lastTemperature;
  List<AIMessage>? lastMessages;

  @override
  Future<bool> checkBackendHealth() async => true;

  @override
  Stream<AIStreamChunk> sendMessageStream({
    required List<AIMessage> messages,
    double temperature = 0.7,
    int maxTokens = 2000,
  }) async* {
    lastMessages = messages;
    lastTemperature = temperature;
    yield const AIStreamChunk(
      content: 'SmartSave educational demo reply.',
      isDone: false,
    );
    yield const AIStreamChunk(content: '', isDone: true);
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  test('deposits_snapshot.json stays in parity with Dart snapshot mirror', () {
    final file = File('assets/data/deposits_snapshot.json');
    expect(file.existsSync(), isTrue);
    final bundle = DepositSnapshotBundle.parse(file.readAsStringSync());
    expect(bundle.snapshotDate, kDepositSnapshotDate);
    expect(bundle.products.length, 7);
    expect(bundle.products.length, kDepositSnapshotProducts.length);
    for (var i = 0; i < bundle.products.length; i++) {
      final a = bundle.products[i];
      final b = kDepositSnapshotProducts[i];
      expect(a.bank, b.bank);
      expect(a.product, b.product);
      expect(a.termMonths, b.termMonths);
      expect(a.nominalRateBps, b.nominalRateBps);
      expect(a.effectiveRateBps, b.effectiveRateBps);
      expect(a.capitalization, b.capitalization);
    }
  });

  test('compound capitalization and effective yield math match reference formulas', () {
    // Freedom Bank 3m 17.91% nominal: simple = 44,775 ₸
    expect(
      estimateSimpleInterest(
        principalTenge: 1000000,
        nominalRateBps: 1791,
        months: 3,
      ),
      44775,
    );
    // Monthly compounding on 1,000,000 ₸ at 17.67% for 3 months > simple 44,175 ₸
    final simpleEurasian = estimateSimpleInterest(
      principalTenge: 1000000,
      nominalRateBps: 1767,
      months: 3,
    );
    final compoundEurasian = estimateCompoundInterest(
      principalTenge: 1000000,
      nominalRateBps: 1767,
      months: 3,
    );
    expect(simpleEurasian, 44175);
    expect(compoundEurasian, greaterThan(simpleEurasian));
    expect(compoundEurasian, 44829);
    expect(nominalToEffectiveRateBps(1791), inInclusiveRange(1945, 1955));
    expect(
      () => estimateCompoundInterest(
        principalTenge: -1,
        nominalRateBps: 1000,
        months: 3,
      ),
      throwsArgumentError,
    );
  });

  test('Capstone demo dataset creates deterministic transactions, goals, and two theses', () async {
    final repo = await FinanceRepository.open(databasePath: inMemoryDatabasePath);
    addTearDown(repo.close);

    final summary = await repo.resetToCapstoneDemoData(
      now: DateTime(2026, 12, 9, 12, 0),
    );
    expect(summary.transactionCount, 36);
    expect(summary.budgetCount, 3);
    expect(summary.goalCount, 2);
    expect(summary.thesisCount, 2);

    final txs = await repo.transactions();
    expect(txs, hasLength(36));

    final budgets = await repo.budgets();
    expect(budgets.keys, unorderedEquals(['Food', 'Transport', 'Shopping']));
    final spending = await repo.spendingByCategory();
    expect(spending['Food']!, greaterThan(budgets['Food']!));

    final goals = await repo.goals();
    final laptop = goals.firstWhere((g) => g.name == 'Laptop');
    expect(laptop.target, 180000);
    expect(laptop.saved, 0);
    expect(
      monthlyGoalContribution(
        targetTenge: laptop.target,
        savedTenge: laptop.saved,
        monthsRemaining: 9,
      ),
      20000,
    );

    final theses = await repo.investmentTheses();
    expect(theses, hasLength(2));
    final hsbk = theses.firstWhere((t) => t.ticker == 'HSBK');
    final aira = theses.firstWhere((t) => t.ticker == 'AIRA');

    final hsbkAssessments = await repo.thesisAssessments(hsbk.id!);
    expect(hsbkAssessments, isNotEmpty);
    expect(
      hsbkAssessments.first.conditions.every(
        (c) => c.status == EvidenceStatus.supported,
      ),
      isTrue,
    );

    final airaAssessments = await repo.thesisAssessments(aira.id!);
    expect(airaAssessments, isNotEmpty);
    expect(
      airaAssessments.first.conditions.any(
        (c) => c.status == EvidenceStatus.contradicted,
      ),
      isTrue,
    );
    expect(
      airaAssessments.first.conditions.any(
        (c) => c.status == EvidenceStatus.insufficient,
      ),
      isTrue,
    );

    expect(await repo.deposits(), hasLength(7));
    expect(await repo.aiMessages(), hasLength(2));
  });

  test('MetricsService increments only when consent is enabled and stores zero PII', () async {
    final repo = await FinanceRepository.open(
      databasePath: inMemoryDatabasePath,
      seed: false,
    );
    addTearDown(repo.close);
    final metrics = MetricsService(repo);

    expect(await metrics.isConsentEnabled(), isFalse);
    await metrics.record(PilotMetricEvent.transactionCreated);
    var snap = await metrics.snapshot();
    expect((snap['counts'] as Map<String, int>)[PilotMetricEvent.transactionCreated], 0);

    await metrics.setConsentEnabled(true);
    await metrics.record(PilotMetricEvent.accountRegistered);
    await metrics.record(PilotMetricEvent.transactionCreated);
    await metrics.record(PilotMetricEvent.transactionCreated);
    await metrics.record(PilotMetricEvent.goalCreated);
    await metrics.record(PilotMetricEvent.thesisCreated);
    await metrics.record(PilotMetricEvent.assessmentCompleted);
    await metrics.record(PilotMetricEvent.aiOpened);

    final jsonText = await metrics.exportJson();
    final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
    expect(decoded['consentEnabled'], isTrue);
    final counts = decoded['counts'] as Map<String, dynamic>;
    expect(counts['account_registered'], 1);
    expect(counts['transaction_created'], 2);
    expect(counts['goal_created'], 1);
    expect(counts['thesis_created'], 1);
    expect(counts['assessment_completed'], 1);
    expect(counts['ai_opened'], 1);
  });

  test('Risk quiz scoring maps conservatively, moderately, and aggressively', () {
    expect(
      riskProfileFromScore(
        calculateRiskScore(['wait', 'none', 'sell', 'small', 'preserve']),
      ),
      'conservative',
    );
    expect(
      riskProfileFromScore(
        calculateRiskScore(['1-3years', 'some', 'hold', 'moderate', 'balance']),
      ),
      'moderate',
    );
    expect(
      riskProfileFromScore(
        calculateRiskScore(['5plus', 'experienced', 'buy', 'large', 'growth']),
      ),
      'growth',
    );
  });

  test('AI refuses trade-execution prompts and uses T=0.2 in demoPresenter mode', () async {
    final repo = await FinanceRepository.open(databasePath: inMemoryDatabasePath);
    addTearDown(repo.close);

    final localService = FinancialAssistantService(repo);
    final ruRefusal = await localService.answer('Купи за меня акции HSBK');
    expect(ruRefusal.toLowerCase(), contains('не могу покупать'));
    final enRefusal = await localService.answer('Please buy stocks for me');
    expect(enRefusal.toLowerCase(), contains('cannot buy'));

    final stub = _StubOpenRouterProvider();
    final ai = SmartSaveAIAssistantService(repo, provider: stub);
    ai.setMode(AssistantMode.demoPresenter);
    final chunks = await ai.sendMessageStream('Present SmartSave').toList();
    expect(chunks.any((c) => c.content.contains('SmartSave')), isTrue);
    expect(stub.lastTemperature, 0.2);
    expect(stub.lastMessages?.first.content, contains('DEMO PRESENTER MODE'));
  });

  testWidgets('EducationalDisclaimerBanner renders across Invest and Deposit screens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = await FinanceRepository.open(databasePath: inMemoryDatabasePath);
    addTearDown(repo.close);
    await repo.resetToCapstoneDemoData();
    final auth = _StubAuthService();

    Future<void> pumpScreen(Widget child) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            financeRepositoryProvider.overrideWithValue(repo),
            authServiceProvider.overrideWithValue(auth),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            darkTheme: buildAppTheme(Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final screen in [
      const InvestHubScreen(),
      const DepositRatesScreen(),
      const StocksScreen(),
      const InvestmentIntelligenceScreen(initialTab: 1),
    ]) {
      await pumpScreen(screen);
      expect(find.byType(EducationalDisclaimerBanner), findsWidgets);
    }
  });
}
