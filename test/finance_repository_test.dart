import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:smart_save/data/finance_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late FinanceRepository repository;
  setUp(() async {
    repository = await FinanceRepository.open(
      databasePath: inMemoryDatabasePath,
    );
  });
  tearDown(() => repository.close());

  test(
    'seeded dashboard totals reconcile with the sample transactions',
    () async {
      final transactions = await repository.transactions();
      final month = DateTime.now();
      final current = _monthlyExpenses(transactions, month);
      final previous = _monthlyExpenses(
        transactions,
        DateTime(month.year, month.month - 1),
      );

      // The recent demo expenses span eight days and can cross a month boundary.
      // Their combined category totals and the all-time balance are stable.
      expect(
        _expenseTotals(
          transactions.where(
            (item) => !item.merchant.startsWith('Previous month '),
          ),
        ),
        {
          'Food': 106000,
          'Shopping': 69000,
          'Transport': 56000,
          'Bills': 50000,
          'Health': 6300,
          'Other': 25100,
        },
      );
      expect(await repository.spentThisMonth(), _total(current));
      expect(await repository.totalBalance(), 1248500);
      expect(await repository.spendingByCategory(month: month), current);
      expect(await repository.spendingChangePercent(month: month), {
        for (final entry in previous.entries)
          entry.key:
              (100 * ((current[entry.key] ?? 0) - entry.value) / entry.value)
                  .round(),
      });
      expect(await repository.budgets(), containsPair('Food', 95000));
    },
  );

  test(
    'transaction create, update, filter and delete update summaries',
    () async {
      final now = DateTime.now();
      final initialSpending = _total(
        _monthlyExpenses(await repository.transactions(), now),
      );
      final id = await repository.saveTransaction(
        FinanceTransaction(
          amount: 5000,
          isIncome: false,
          category: 'Food',
          merchant: 'Test cafe',
          occurredAt: now,
        ),
      );
      expect(await repository.spentThisMonth(), initialSpending + 5000);
      expect((await repository.transactions(query: 'Test cafe')).single.id, id);

      await repository.saveTransaction(
        FinanceTransaction(
          id: id,
          amount: 7000,
          isIncome: false,
          category: 'Food',
          merchant: 'Test cafe',
          occurredAt: now,
        ),
      );
      expect(await repository.spentThisMonth(), initialSpending + 7000);

      await repository.deleteTransaction(id);
      expect(await repository.spentThisMonth(), initialSpending);
      expect(await repository.transactions(query: 'Test cafe'), isEmpty);
    },
  );

  test(
    'goal contributions and edits remain persisted in the repository',
    () async {
      final goal = (await repository.goals()).firstWhere(
        (item) => item.name == 'New laptop',
      );
      await repository.addContribution(goal.id!, 12000);
      final updated = (await repository.goals()).firstWhere(
        (item) => item.id == goal.id,
      );
      expect(updated.saved, 160000);
      expect(updated.remaining, 80000);
      expect(updated.progressPercent, 67);
    },
  );

  test('deposit filters and demo reset are deterministic', () async {
    expect(await repository.deposits(term: 3), hasLength(4));
    expect(await repository.deposits(term: 3, topUp: true), hasLength(3));
    final seeded = _transactionValues(await repository.transactions());
    await repository.saveBudget('Food', 100000);
    await repository.saveTransaction(
      FinanceTransaction(
        amount: 1000,
        isIncome: false,
        category: 'Food',
        merchant: 'Demo reset test',
        occurredAt: DateTime.now(),
      ),
    );

    await repository.resetDemoData();

    final restored = await repository.transactions();
    expect(_transactionValues(restored), unorderedEquals(seeded));
    expect(
      await repository.spentThisMonth(),
      _total(_monthlyExpenses(restored, DateTime.now())),
    );
    expect(await repository.totalBalance(), 1248500);
    expect((await repository.budgets())['Food'], 95000);
  });
}

Map<String, int> _monthlyExpenses(
  Iterable<FinanceTransaction> transactions,
  DateTime month,
) => _expenseTotals(
  transactions.where(
    (item) =>
        item.occurredAt.year == month.year &&
        item.occurredAt.month == month.month,
  ),
);

Map<String, int> _expenseTotals(Iterable<FinanceTransaction> transactions) {
  final totals = <String, int>{};
  for (final item in transactions.where((item) => !item.isIncome)) {
    totals.update(
      item.category,
      (value) => value + item.amount,
      ifAbsent: () => item.amount,
    );
  }
  return totals;
}

int _total(Map<String, int> categories) =>
    categories.values.fold(0, (sum, amount) => sum + amount);

// A reset reanchors the sample dates to today and assigns new IDs.
Iterable<(String, String, int, bool)> _transactionValues(
  Iterable<FinanceTransaction> transactions,
) => transactions.map(
  (item) => (item.merchant, item.category, item.amount, item.isIncome),
);
