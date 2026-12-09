import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:smart_save/data/finance_repository.dart';

/// One-command reset for the deterministic Capstone demo SQLite database.
///
/// Usage:
///   flutter test tool/reset_demo_data.dart
///   SMARTSAVE_DEMO_DB=/path/to/demo.db flutter test tool/reset_demo_data.dart
void main() {
  test('reset Capstone demo SQLite database', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;

    final envPath = Platform.environment['SMARTSAVE_DEMO_DB']?.trim();
    final dbPath = (envPath != null && envPath.isNotEmpty)
        ? envPath
        : '${Directory.current.path}${Platform.pathSeparator}.dart_tool${Platform.pathSeparator}smartsave_capstone_demo.db';

    final repository = await FinanceRepository.open(
      databasePath: dbPath,
      singleInstance: false,
    );
    try {
      final summary = await repository.resetToCapstoneDemoData();
      final deposits = await repository.deposits();
      final payload = {
        'status': 'ok',
        'databasePath': dbPath,
        'transactions': summary.transactionCount,
        'budgets': summary.budgetCount,
        'goals': summary.goalCount,
        'theses': summary.thesisCount,
        'holdings': summary.holdingCount,
        'aiMessages': summary.aiMessageCount,
        'deposits': deposits.length,
      };
      stdout.writeln(const JsonEncoder.withIndent('  ').convert(payload));
      expect(summary.transactionCount, 36);
      expect(summary.budgetCount, 3);
      expect(summary.goalCount, 2);
      expect(summary.thesisCount, 2);
      expect(deposits.length, 7);
    } finally {
      await repository.close();
    }
  });
}
