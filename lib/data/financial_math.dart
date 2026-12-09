import 'dart:math' as math;

/// Estimates simple deposit interest in integer KZT:
/// `I = floor(P * r * t / 12)`, where `r = nominalRateBps / 10000`.
int estimateSimpleInterest({
  required int principalTenge,
  required int nominalRateBps,
  required int months,
}) {
  if (principalTenge < 0 || nominalRateBps < 0 || months < 0) {
    throw ArgumentError('Principal, rate and term cannot be negative.');
  }
  return (principalTenge * nominalRateBps * months) ~/ 120000;
}

/// Estimates deposit interest with monthly capitalization in integer KZT:
/// `I = round(P * ((1 + r / 12)^t - 1))`, where `r = nominalRateBps / 10000`.
int estimateCompoundInterest({
  required int principalTenge,
  required int nominalRateBps,
  required int months,
}) {
  if (principalTenge < 0 || nominalRateBps < 0 || months < 0) {
    throw ArgumentError('Principal, rate and term cannot be negative.');
  }
  if (principalTenge == 0 || nominalRateBps == 0 || months == 0) return 0;
  final monthlyRate = nominalRateBps / 120000.0;
  final factor = math.pow(1.0 + monthlyRate, months).toDouble();
  return (principalTenge * (factor - 1.0)).round();
}

/// Derives the annualized effective yield (ГЭСВ) in basis points from a
/// nominal annual rate assuming monthly capitalization:
/// `GESV = ((1 + r / 12)^12 - 1) * 10000`.
int nominalToEffectiveRateBps(int nominalRateBps) {
  if (nominalRateBps < 0) {
    throw ArgumentError('Rate cannot be negative.');
  }
  if (nominalRateBps == 0) return 0;
  final monthlyRate = nominalRateBps / 120000.0;
  final annualFactor = math.pow(1.0 + monthlyRate, 12).toDouble();
  return ((annualFactor - 1.0) * 10000).round();
}

/// Computes ceiling monthly contribution required to reach [targetTenge].
int monthlyGoalContribution({
  required int targetTenge,
  required int savedTenge,
  required int monthsRemaining,
}) {
  if (targetTenge <= 0 || savedTenge < 0 || monthsRemaining <= 0) {
    throw ArgumentError(
      'Provide a positive target and term, and a non-negative saved amount.',
    );
  }
  final remaining = (targetTenge - savedTenge).clamp(0, targetTenge);
  return (remaining + monthsRemaining - 1) ~/ monthsRemaining;
}
