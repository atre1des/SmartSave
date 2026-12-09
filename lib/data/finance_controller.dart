import 'package:flutter/foundation.dart';

import 'capstone_demo_seed.dart';
import 'deposits_snapshot.dart';
import 'finance_repository.dart';
import 'metrics_service.dart';

class FinanceController extends ChangeNotifier {
  FinanceController(this.repository);

  final FinanceRepository repository;
  List<FinanceTransaction> transactions = const [];
  List<SavingsGoal> goals = const [];
  Map<String, int> spending = const {};
  Map<String, int> budgetLimits = const {};
  List<DepositProduct> products = const [];
  String depositSnapshotDate = kDepositSnapshotDate;
  int balance = 0;
  int monthlySpend = 0;
  bool isLoading = true;
  String? loadError;
  bool _disposed = false;
  int _refreshGeneration = 0;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> refresh() async {
    if (_disposed) return;
    final generation = ++_refreshGeneration;
    isLoading = true;
    loadError = null;
    notifyListeners();
    try {
      final values = await Future.wait<Object>([
        repository.transactions(),
        repository.goals(),
        repository.spendingByCategory(),
        repository.budgets(),
        repository.deposits(),
        repository.totalBalance(),
        repository.spentThisMonth(),
        repository.depositSnapshotDate(),
      ]);
      if (_disposed || generation != _refreshGeneration) return;
      transactions = values[0] as List<FinanceTransaction>;
      goals = values[1] as List<SavingsGoal>;
      spending = values[2] as Map<String, int>;
      budgetLimits = values[3] as Map<String, int>;
      products = values[4] as List<DepositProduct>;
      balance = values[5] as int;
      monthlySpend = values[6] as int;
      depositSnapshotDate = values[7] as String;
    } catch (error) {
      if (!_disposed && generation == _refreshGeneration) {
        loadError = 'Could not load local financial records.';
      }
    } finally {
      if (!_disposed && generation == _refreshGeneration) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> saveTransaction(FinanceTransaction transaction) async {
    final isNew = transaction.id == null;
    await repository.saveTransaction(transaction);
    if (isNew) {
      await MetricsService(repository).record(PilotMetricEvent.transactionCreated);
    }
    await refresh();
  }

  Future<void> deleteTransaction(int id) async {
    await repository.deleteTransaction(id);
    await refresh();
  }

  Future<int> saveGoal(SavingsGoal goal) async {
    final isNew = goal.id == null;
    final id = await repository.saveGoal(goal);
    if (isNew) {
      await MetricsService(repository).record(PilotMetricEvent.goalCreated);
    }
    await refresh();
    return id;
  }

  Future<void> deleteGoal(int id) async {
    await repository.deleteGoal(id);
    await refresh();
  }

  Future<void> addContribution(int goalId, int amount) async {
    await repository.addContribution(goalId, amount);
    await refresh();
  }

  Future<void> saveBudget(String category, int amount) async {
    await repository.saveBudget(category, amount);
    await refresh();
  }

  Future<List<FinanceTransaction>> searchTransactions({String? category, String? query}) =>
      repository.transactions(category: category, query: query);

  Future<List<DepositProduct>> filterDeposits({int? term, bool? topUp, bool? withdrawal, bool? capitalization}) =>
      repository.deposits(term: term, topUp: topUp, withdrawal: withdrawal, capitalization: capitalization);

  Future<void> resetDemoData() async {
    await repository.resetDemoData();
    await refresh();
  }

  Future<CapstoneDemoSummary> resetToCapstoneDemoData({DateTime? now}) async {
    final summary = await repository.resetToCapstoneDemoData(now: now);
    await refresh();
    return summary;
  }
}
