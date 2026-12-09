import 'dart:convert';

/// Canonical metadata and fallback mirror for `assets/data/deposits_snapshot.json`.
///
/// The JSON asset is the single source of truth for bank deposit snapshots;
/// [kDepositSnapshotProducts] mirrors it synchronously so pure-Dart SQLite tests
/// can seed the database without requiring a Flutter [AssetBundle].
const String kDepositSnapshotDate = '2026-12-09';
const String kDepositBaselineResearchDate = '2026-08-31';

class DepositSnapshotEntry {
  const DepositSnapshotEntry({
    required this.bank,
    required this.product,
    required this.termMonths,
    required this.effectiveRateBps,
    required this.nominalRateBps,
    required this.topUp,
    required this.withdrawal,
    required this.capitalization,
    required this.source,
  });

  final String bank;
  final String product;
  final int termMonths;
  final int effectiveRateBps;
  final int nominalRateBps;
  final bool topUp;
  final bool withdrawal;
  final bool capitalization;
  final String source;

  factory DepositSnapshotEntry.fromJson(Map<String, dynamic> json) =>
      DepositSnapshotEntry(
        bank: json['bank'] as String,
        product: json['product'] as String,
        termMonths: json['termMonths'] as int,
        effectiveRateBps: json['effectiveRateBps'] as int,
        nominalRateBps: json['nominalRateBps'] as int,
        topUp: json['topUp'] as bool,
        withdrawal: json['withdrawal'] as bool,
        capitalization: json['capitalization'] as bool,
        source: json['source'] as String,
      );

  Map<String, Object?> toDbRow() => {
    'bank': bank,
    'product': product,
    'term_months': termMonths,
    'effective_rate_bps': effectiveRateBps,
    'nominal_rate_bps': nominalRateBps,
    'top_up': topUp ? 1 : 0,
    'withdrawal': withdrawal ? 1 : 0,
    'capitalization': capitalization ? 1 : 0,
    'source': source,
  };
}

class DepositSnapshotBundle {
  const DepositSnapshotBundle({
    required this.snapshotDate,
    required this.baselineResearchDate,
    required this.disclaimer,
    required this.kdifNote,
    required this.products,
  });

  final String snapshotDate;
  final String baselineResearchDate;
  final String disclaimer;
  final String kdifNote;
  final List<DepositSnapshotEntry> products;

  factory DepositSnapshotBundle.parse(String rawJson) {
    final map = jsonDecode(rawJson) as Map<String, dynamic>;
    final rawProducts = map['products'] as List<dynamic>;
    return DepositSnapshotBundle(
      snapshotDate: map['snapshotDate'] as String,
      baselineResearchDate: map['baselineResearchDate'] as String,
      disclaimer: map['disclaimer'] as String,
      kdifNote: map['kdifNote'] as String,
      products: rawProducts
          .cast<Map<String, dynamic>>()
          .map(DepositSnapshotEntry.fromJson)
          .toList(growable: false),
    );
  }
}

const List<DepositSnapshotEntry> kDepositSnapshotProducts = [
  DepositSnapshotEntry(
    bank: 'Freedom Bank',
    product: 'Стратегия',
    termMonths: 3,
    effectiveRateBps: 1950,
    nominalRateBps: 1791,
    topUp: false,
    withdrawal: false,
    capitalization: false,
    source: 'Illustrative rate-card snapshot (2026-12-09)',
  ),
  DepositSnapshotEntry(
    bank: 'Bereke Bank',
    product: 'Bereke+',
    termMonths: 3,
    effectiveRateBps: 1950,
    nominalRateBps: 1791,
    topUp: true,
    withdrawal: false,
    capitalization: false,
    source: 'Illustrative rate-card snapshot (2026-12-09)',
  ),
  DepositSnapshotEntry(
    bank: 'Kaspi.kz',
    product: 'Накопительный',
    termMonths: 3,
    effectiveRateBps: 1900,
    nominalRateBps: 1752,
    topUp: true,
    withdrawal: true,
    capitalization: false,
    source: 'Illustrative rate-card snapshot (2026-12-09)',
  ),
  DepositSnapshotEntry(
    bank: 'Eurasian Bank',
    product: 'TURBO',
    termMonths: 3,
    effectiveRateBps: 1900,
    nominalRateBps: 1767,
    topUp: true,
    withdrawal: false,
    capitalization: true,
    source: 'Illustrative rate-card snapshot (2026-12-09)',
  ),
  DepositSnapshotEntry(
    bank: 'Bank CenterCredit',
    product: 'Моя цель',
    termMonths: 6,
    effectiveRateBps: 1886,
    nominalRateBps: 1740,
    topUp: true,
    withdrawal: false,
    capitalization: true,
    source: 'Illustrative rate-card snapshot (2026-12-09)',
  ),
  DepositSnapshotEntry(
    bank: 'Bank RBK',
    product: 'Grand',
    termMonths: 6,
    effectiveRateBps: 1600,
    nominalRateBps: 1490,
    topUp: false,
    withdrawal: false,
    capitalization: true,
    source: 'Illustrative rate-card snapshot (2026-12-09)',
  ),
  DepositSnapshotEntry(
    bank: 'ForteBank',
    product: 'С частичным снятием',
    termMonths: 13,
    effectiveRateBps: 1572,
    nominalRateBps: 1460,
    topUp: true,
    withdrawal: true,
    capitalization: true,
    source: 'Illustrative rate-card snapshot (2026-12-09)',
  ),
];
