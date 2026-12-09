import 'dart:convert';

import 'finance_repository.dart';

/// Anonymous, consent-gated local pilot counters (no PII, amounts, or text).
class PilotMetricEvent {
  static const accountRegistered = 'account_registered';
  static const transactionCreated = 'transaction_created';
  static const goalCreated = 'goal_created';
  static const thesisCreated = 'thesis_created';
  static const assessmentCompleted = 'assessment_completed';
  static const aiOpened = 'ai_opened';

  static const List<String> all = [
    accountRegistered,
    transactionCreated,
    goalCreated,
    thesisCreated,
    assessmentCompleted,
    aiOpened,
  ];
}

class MetricsService {
  const MetricsService(this.repository);

  static const String _consentKey = 'pilot_metrics_consent';
  static const String _lastDateKey = 'metric_last_date';

  final FinanceRepository repository;

  static String _countKey(String event) => 'metric_count_$event';

  Future<bool> isConsentEnabled() async =>
      (await repository.getPreference(_consentKey)) == 'true';

  Future<void> setConsentEnabled(bool enabled) =>
      repository.setPreference(_consentKey, enabled ? 'true' : 'false');

  Future<void> record(String event, {DateTime? now}) async {
    if (!PilotMetricEvent.all.contains(event)) {
      throw ArgumentError('Unsupported metric event: $event');
    }
    if (!await isConsentEnabled()) return;
    final currentRaw = await repository.getPreference(_countKey(event));
    final current = int.tryParse(currentRaw ?? '') ?? 0;
    await repository.setPreference(_countKey(event), (current + 1).toString());
    final date = (now ?? DateTime.now().toUtc()).toIso8601String().substring(0, 10);
    await repository.setPreference(_lastDateKey, date);
  }

  Future<Map<String, Object?>> snapshot() async {
    final consent = await isConsentEnabled();
    final lastDate = await repository.getPreference(_lastDateKey);
    final counts = <String, int>{};
    for (final event in PilotMetricEvent.all) {
      final raw = await repository.getPreference(_countKey(event));
      counts[event] = int.tryParse(raw ?? '') ?? 0;
    }
    return {
      'version': 1,
      'consentEnabled': consent,
      'lastEventDate': lastDate,
      'counts': counts,
    };
  }

  Future<String> exportJson() async =>
      const JsonEncoder.withIndent('  ').convert(await snapshot());
}
