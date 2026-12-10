import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smart_save/ai/models.dart';
import 'package:smart_save/data/capstone_demo_seed.dart';
import 'package:smart_save/data/deposits_snapshot.dart';
import 'package:smart_save/data/finance_repository.dart';
import 'package:smart_save/data/investment_models.dart';
import 'package:smart_save/data/providers.dart';
import 'package:smart_save/features/app/app.dart';
import 'package:smart_save/l10n/app_locale.dart';
import 'package:smart_save/l10n/generated/app_localizations.dart';
import 'package:smart_save/services/auth_service.dart';
import 'package:smart_save/shared/appearance.dart';
import 'package:smart_save/shared/theme.dart';

const _demoUid = 'demo-local-user';
const _demoEmail = 'demo@smartsave.local';

class _DemoUser implements User {
  _DemoUser({required String displayName}) : _displayName = displayName;

  String _displayName;

  @override
  String get uid => _demoUid;

  @override
  String? get email => _demoEmail;

  @override
  String? get displayName => _displayName;

  @override
  bool get emailVerified => true;

  @override
  bool get isAnonymous => false;

  @override
  Future<void> updateDisplayName(String? displayName) async {
    if (displayName != null && displayName.trim().isNotEmpty) {
      _displayName = displayName.trim();
    }
  }

  @override
  Future<void> reload() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _DemoAuthService implements AuthService {
  _DemoAuthService(this._prefs)
    : _user = _DemoUser(
        displayName: _prefs.getString('demo_display_name_$_demoUid') ?? 'Dasha',
      );

  final SharedPreferences _prefs;
  final _DemoUser _user;
  final _controller = StreamController<User?>.broadcast();

  static const _profilePreferences = [
    'profile_country',
    'profile_currency',
    'profile_language',
  ];

  @override
  Stream<User?> get authStateChanges async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  String? get currentUserId => _user.uid;

  @override
  String? get currentUserEmail => _user.email;

  @override
  bool get isSignedIn => true;

  @override
  bool get isEmailVerified => true;

  @override
  AuthStatus get currentStatus => AuthStatus.authenticated;

  @override
  Future<void> initialize() async {}

  @override
  Future<AuthResult> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    if (displayName != null && displayName.trim().isNotEmpty) {
      await _user.updateDisplayName(displayName);
      await _prefs.setString('demo_display_name_$_demoUid', displayName.trim());
      _controller.add(_user);
    }
    return AuthResult.ok();
  }

  @override
  String? getProfilePreference(String key) => !_profilePreferences.contains(key)
      ? null
      : _prefs.getString('${key}_$_demoUid');

  @override
  Future<void> saveLocalProfile(Map<String, String> data) async {
    for (final key in _profilePreferences) {
      final value = data[key];
      if (value != null) await _prefs.setString('${key}_$_demoUid', value);
    }
  }

  @override
  Future<bool> isOnboardingComplete() async => true;

  @override
  Future<void> setOnboardingComplete(bool complete) async {
    await _prefs.setBool('onboarding_complete_$_demoUid', complete);
  }

  @override
  Future<bool> isRiskQuizComplete() async =>
      _prefs.getBool('risk_profile_complete_$_demoUid') ?? true;

  @override
  Future<void> setRiskQuizComplete(bool complete, {String? profile}) async {
    await _prefs.setBool('risk_profile_complete_$_demoUid', complete);
    if (profile != null) {
      await _prefs.setString('risk_profile_$_demoUid', profile);
    }
  }

  @override
  String? getRiskProfile() =>
      _prefs.getString('risk_profile_$_demoUid') ?? 'moderate';

  @override
  Future<AuthResult> signOut() async => AuthResult.failure(
    'Local dev preview mode is active (sign-out disabled).',
    AuthExceptionCode.operationNotAllowed,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(AuthResult.ok());
}

class _InMemoryDemoFinanceRepository implements FinanceRepository {
  int _nextTxId = 1;
  int _nextGoalId = 1;
  int _nextThesisId = 1;
  int _nextCondId = 1;
  int _nextAssessId = 1;
  int _nextHoldingId = 1;

  final List<FinanceTransaction> _transactions = [];
  final List<SavingsGoal> _goals = [];
  final Map<String, int> _budgets = {};
  final Set<String> _watched = {'HSBK', 'KZAP'};
  final List<InvestmentThesis> _theses = [];
  final List<ThesisCondition> _conditions = [];
  final List<ThesisAssessment> _assessments = [];
  final List<PortfolioHolding> _holdings = [];
  final Map<String, String> _investmentSettings = {};
  final Map<String, String> _preferences = {};
  final List<AIMessage> _aiMessages = [];
  String? _assistantHistory;

  late final List<DepositProduct> _deposits = [
    for (var i = 0; i < kDepositSnapshotProducts.length; i++)
      DepositProduct(
        id: i + 1,
        bank: kDepositSnapshotProducts[i].bank,
        product: kDepositSnapshotProducts[i].product,
        termMonths: kDepositSnapshotProducts[i].termMonths,
        effectiveRateBps: kDepositSnapshotProducts[i].effectiveRateBps,
        nominalRateBps: kDepositSnapshotProducts[i].nominalRateBps,
        topUp: kDepositSnapshotProducts[i].topUp,
        withdrawal: kDepositSnapshotProducts[i].withdrawal,
        capitalization: kDepositSnapshotProducts[i].capitalization,
        source: kDepositSnapshotProducts[i].source,
      ),
  ];

  @override
  Future<List<FinanceTransaction>> transactions({
    String? category,
    String? query,
    int? limit,
  }) async {
    Iterable<FinanceTransaction> list = _transactions;
    if (category != null && category.isNotEmpty && category != 'All') {
      list = list.where((t) => t.category == category);
    }
    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      list = list.where(
        (t) =>
            t.merchant.toLowerCase().contains(q) ||
            t.category.toLowerCase().contains(q) ||
            t.note.toLowerCase().contains(q),
      );
    }
    final sorted = list.toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    if (limit != null && sorted.length > limit) {
      return sorted.sublist(0, limit);
    }
    return sorted;
  }

  @override
  Future<int> saveTransaction(FinanceTransaction transaction) async {
    if (transaction.id != null) {
      final idx = _transactions.indexWhere((t) => t.id == transaction.id);
      if (idx >= 0) {
        _transactions[idx] = transaction;
        return transaction.id!;
      }
    }
    final id = _nextTxId++;
    _transactions.add(
      FinanceTransaction(
        id: id,
        amount: transaction.amount,
        isIncome: transaction.isIncome,
        category: transaction.category,
        merchant: transaction.merchant,
        occurredAt: transaction.occurredAt,
        note: transaction.note,
        source: transaction.source,
      ),
    );
    return id;
  }

  @override
  Future<void> deleteTransaction(int id) async {
    _transactions.removeWhere((t) => t.id == id);
  }

  @override
  Future<List<SavingsGoal>> goals() async => List.of(_goals);

  @override
  Future<int> saveGoal(SavingsGoal goal) async {
    if (goal.id != null) {
      final idx = _goals.indexWhere((g) => g.id == goal.id);
      if (idx >= 0) {
        _goals[idx] = goal;
        return goal.id!;
      }
    }
    final id = _nextGoalId++;
    _goals.add(
      SavingsGoal(
        id: id,
        name: goal.name,
        target: goal.target,
        saved: goal.saved,
        deadline: goal.deadline,
        purpose: goal.purpose,
      ),
    );
    return id;
  }

  @override
  Future<void> deleteGoal(int id) async {
    _goals.removeWhere((g) => g.id == id);
  }

  @override
  Future<void> addContribution(int goalId, int amount) async {
    if (amount <= 0) {
      throw ArgumentError('Contribution must be greater than zero.');
    }
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx < 0) throw StateError('Goal no longer exists.');
    final g = _goals[idx];
    _goals[idx] = SavingsGoal(
      id: g.id,
      name: g.name,
      target: g.target,
      saved: g.saved + amount,
      deadline: g.deadline,
      purpose: g.purpose,
    );
  }

  @override
  Future<Map<String, int>> spendingByCategory({DateTime? month}) async {
    final date = month ?? DateTime.now();
    final start = DateTime(date.year, date.month);
    final end = DateTime(date.year, date.month + 1);
    final result = <String, int>{};
    for (final t in _transactions) {
      if (!t.isIncome &&
          !t.occurredAt.isBefore(start) &&
          t.occurredAt.isBefore(end)) {
        result[t.category] = (result[t.category] ?? 0) + t.amount;
      }
    }
    return result;
  }

  @override
  Future<Map<String, int>> spendingChangePercent({DateTime? month}) async {
    final date = month ?? DateTime.now();
    final current = await spendingByCategory(month: date);
    final prevMonth = DateTime(date.year, date.month - 1);
    final previous = await spendingByCategory(month: prevMonth);
    final changes = <String, int>{};
    for (final entry in current.entries) {
      final prevVal = previous[entry.key] ?? 0;
      if (prevVal > 0) {
        changes[entry.key] = (((entry.value - prevVal) * 100) / prevVal)
            .round();
      }
    }
    return changes;
  }

  @override
  Future<int> spentThisMonth() async =>
      (await spendingByCategory()).values.fold<int>(0, (a, b) => a + b);

  @override
  Future<int> totalBalance() async {
    var total = 0;
    for (final t in _transactions) {
      total += t.isIncome ? t.amount : -t.amount;
    }
    return total;
  }

  @override
  Future<Map<String, int>> budgets() async => Map.of(_budgets);

  @override
  Future<void> saveBudget(String category, int limit) async {
    _budgets[category] = limit;
  }

  @override
  Future<List<DepositProduct>> deposits({
    int? term,
    bool? topUp,
    bool? withdrawal,
    bool? capitalization,
  }) async {
    return _deposits.where((d) {
      if (term != null && d.termMonths != term) return false;
      if (topUp != null && d.topUp != topUp) return false;
      if (withdrawal != null && d.withdrawal != withdrawal) return false;
      if (capitalization != null && d.capitalization != capitalization) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<String> depositSnapshotDate() async => kDepositSnapshotDate;

  @override
  Future<List<Map<String, Object?>>> adviceHistory() async => const [];

  @override
  Future<bool> isWatched(String ticker) async => _watched.contains(ticker);

  @override
  Future<void> toggleWatch(String ticker) async {
    if (!_watched.remove(ticker)) {
      _watched.add(ticker);
    }
  }

  @override
  Future<List<InvestmentThesis>> investmentTheses() async => List.of(_theses);

  @override
  Future<int> saveInvestmentThesis(InvestmentThesis thesis) async {
    if (thesis.id != null) {
      final idx = _theses.indexWhere((t) => t.id == thesis.id);
      if (idx >= 0) {
        _theses[idx] = thesis;
        return thesis.id!;
      }
    }
    final id = _nextThesisId++;
    _theses.add(
      InvestmentThesis(
        id: id,
        securityName: thesis.securityName,
        ticker: thesis.ticker,
        exchange: thesis.exchange,
        identifier: thesis.identifier,
        rationale: thesis.rationale,
        horizon: thesis.horizon,
        assumptions: thesis.assumptions,
        risks: thesis.risks,
        invalidationConditions: thesis.invalidationConditions,
        createdAt: thesis.createdAt,
        updatedAt: thesis.updatedAt,
      ),
    );
    return id;
  }

  @override
  Future<List<ThesisCondition>> thesisConditions(int thesisId) async =>
      _conditions.where((c) => c.thesisId == thesisId).toList();

  @override
  Future<int> saveThesisCondition(ThesisCondition condition) async {
    if (condition.id != null) {
      final idx = _conditions.indexWhere((c) => c.id == condition.id);
      if (idx >= 0) {
        _conditions[idx] = condition;
        return condition.id!;
      }
    }
    final id = _nextCondId++;
    _conditions.add(
      ThesisCondition(
        id: id,
        thesisId: condition.thesisId,
        description: condition.description,
        metric: condition.metric,
        comparator: condition.comparator,
        threshold: condition.threshold,
        observedValue: condition.observedValue,
        reportingPeriod: condition.reportingPeriod,
        source: condition.source,
        evidenceNote: condition.evidenceNote,
      ),
    );
    return id;
  }

  @override
  Future<void> deleteInvestmentThesis(int thesisId) async {
    _theses.removeWhere((t) => t.id == thesisId);
    _conditions.removeWhere((c) => c.thesisId == thesisId);
    _assessments.removeWhere((a) => a.thesisId == thesisId);
  }

  @override
  Future<int> saveThesisAssessment(ThesisAssessment assessment) async {
    final id = _nextAssessId++;
    _assessments.add(
      ThesisAssessment(
        id: id,
        thesisId: assessment.thesisId,
        assessedAt: assessment.assessedAt,
        conditions: assessment.conditions,
        supportingArguments: assessment.supportingArguments,
        counterarguments: assessment.counterarguments,
        unverifiedAssumptions: assessment.unverifiedAssumptions,
        overlookedRisks: assessment.overlookedRisks,
        reconsiderationTriggers: assessment.reconsiderationTriggers,
        additionalInformation: assessment.additionalInformation,
      ),
    );
    return id;
  }

  @override
  Future<List<ThesisAssessment>> thesisAssessments(int thesisId) async =>
      _assessments.where((a) => a.thesisId == thesisId).toList()
        ..sort((a, b) => b.assessedAt.compareTo(a.assessedAt));

  @override
  Future<List<PortfolioHolding>> portfolioHoldings() async =>
      List.of(_holdings);

  @override
  Future<int> savePortfolioHolding(PortfolioHolding holding) async {
    if (holding.id != null) {
      final idx = _holdings.indexWhere((h) => h.id == holding.id);
      if (idx >= 0) {
        _holdings[idx] = holding;
        return holding.id!;
      }
    }
    final id = _nextHoldingId++;
    _holdings.add(
      PortfolioHolding(
        id: id,
        securityName: holding.securityName,
        ticker: holding.ticker,
        marketValueKzt: holding.marketValueKzt,
        fxSensitivityPctPerPct: holding.fxSensitivityPctPerPct,
        oilSensitivityPctPerPct: holding.oilSensitivityPctPerPct,
        rateSensitivityPctPerPoint: holding.rateSensitivityPctPerPoint,
      ),
    );
    return id;
  }

  @override
  Future<void> deletePortfolioHolding(int holdingId) async {
    _holdings.removeWhere((h) => h.id == holdingId);
  }

  @override
  Future<Map<String, String>> investmentSettings() async =>
      Map.of(_investmentSettings);

  @override
  Future<void> saveInvestmentSetting(String key, String value) async {
    _investmentSettings[key] = value;
  }

  @override
  Future<String?> assistantConversationHistory() async => _assistantHistory;

  @override
  Future<void> saveAssistantConversationHistory(String history) async {
    _assistantHistory = history;
  }

  @override
  Future<String?> getPreference(String key) async => _preferences[key];

  @override
  Future<void> setPreference(String key, String value) async {
    _preferences[key] = value;
  }

  @override
  Future<List<AIMessage>> aiMessages() async => List.of(_aiMessages);

  @override
  Future<void> saveAIMessage(AIMessage message) async {
    _aiMessages.add(message);
  }

  @override
  Future<void> clearAIMessages() async {
    _aiMessages.clear();
  }

  @override
  Future<String> exportAccountData(String uid) async =>
      const JsonEncoder.withIndent('  ').convert({
        'uid': uid,
        'mode': 'local_web_dev_preview',
        'transactions': _transactions.map((t) => t.toMap()).toList(),
        'goals': _goals.map((g) => g.toMap()).toList(),
        'budgets': _budgets,
      });

  @override
  Future<void> resetDemoData() async {
    await resetToCapstoneDemoData();
  }

  @override
  Future<CapstoneDemoSummary> resetToCapstoneDemoData({DateTime? now}) async {
    _transactions.clear();
    _goals.clear();
    _budgets.clear();
    _theses.clear();
    _conditions.clear();
    _assessments.clear();
    _holdings.clear();
    _investmentSettings.clear();
    _aiMessages.clear();
    return seedCapstoneDemoDataset(this, now: now);
  }

  @override
  Future<void> close() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(null);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final appearance = AppearanceController(prefs);
  final auth = _DemoAuthService(prefs);
  final repository = _InMemoryDemoFinanceRepository();
  await repository.resetToCapstoneDemoData();

  runApp(
    AppearanceScope(
      controller: appearance,
      child: ProviderScope(
        overrides: [
          financeRepositoryProvider.overrideWithValue(repository),
          sharedPreferencesProvider.overrideWithValue(prefs),
          appLocaleProvider.overrideWith(
            (_) => AppLocaleController(preferences: prefs, uid: _demoUid),
          ),
          authServiceProvider.overrideWithValue(auth),
          authStateProvider.overrideWith((ref) => auth.authStateChanges),
        ],
        child: const _DemoSmartSaveApp(),
      ),
    ),
  );
}

class _DemoSmartSaveApp extends ConsumerWidget {
  const _DemoSmartSaveApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    locale: ref.watch(appLocaleProvider).locale,
    theme: buildAppTheme(),
    darkTheme: buildAppTheme(Brightness.dark),
    themeMode: AppearanceScope.of(context)?.value ?? ThemeMode.system,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    localeResolutionCallback: AppLocaleController.resolve,
    title: 'SmartSave (Dev Preview)',
    debugShowCheckedModeBanner: false,
    home: const AppShell(),
  );
}
