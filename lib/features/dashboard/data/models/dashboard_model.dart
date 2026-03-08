class DashboardStats {
  final int ecoScore;
  final double? socialParity;
  final double? statutoryCompliance;
  final double carbonFootprint;
  final int suppliersCount;
  final double? avgSupplierRisk;
  final List<EmissionDataPoint> emissionData;
  final List<LedgerEntry> recentLedger;
  final bool hasData;

  const DashboardStats({
    required this.ecoScore,
    this.socialParity,
    this.statutoryCompliance,
    required this.carbonFootprint,
    required this.suppliersCount,
    this.avgSupplierRisk,
    required this.emissionData,
    required this.recentLedger,
    required this.hasData,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      ecoScore: (json['ecoScore'] ?? 0).toInt(),
      socialParity: json['socialParity'] != null
          ? (json['socialParity'] as num).toDouble()
          : null,
      statutoryCompliance: json['statutoryCompliance'] != null
          ? (json['statutoryCompliance'] as num).toDouble()
          : null,
      carbonFootprint: (json['carbonFootprint'] ?? 0).toDouble(),
      suppliersCount: (json['suppliersCount'] ?? 0).toInt(),
      avgSupplierRisk: json['avgSupplierRisk'] != null
          ? (json['avgSupplierRisk'] as num).toDouble()
          : null,
      emissionData: (json['emissionData'] as List<dynamic>? ?? [])
          .map((e) => EmissionDataPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentLedger: (json['recentLedger'] as List<dynamic>? ?? [])
          .map((e) => LedgerEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      hasData: json['hasData'] as bool? ?? false,
    );
  }
}

class EmissionDataPoint {
  final String month;
  final double scope1;
  final double scope2;

  const EmissionDataPoint({
    required this.month,
    required this.scope1,
    required this.scope2,
  });

  factory EmissionDataPoint.fromJson(Map<String, dynamic> json) {
    return EmissionDataPoint(
      month: json['month'] ?? '',
      scope1: (json['scope1'] ?? 0).toDouble(),
      scope2: (json['scope2'] ?? 0).toDouble(),
    );
  }
}

class LedgerEntry {
  final String name;
  final String type;
  final double amount;
  final String date;

  const LedgerEntry({
    required this.name,
    required this.type,
    required this.amount,
    required this.date,
  });

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      date: json['date'] ?? '',
    );
  }
}
