// ── Model ─────────────────────────────────────────────────────────────────────
class CarbonCredit {
  final String id;
  final String project;
  final String standard;
  final double volume;
  final double valuePerUnit;
  final String status;
  final String createdAt;

  const CarbonCredit({
    required this.id,
    required this.project,
    required this.standard,
    required this.volume,
    required this.valuePerUnit,
    required this.status,
    required this.createdAt,
  });

  double get totalValue => volume * valuePerUnit;

  factory CarbonCredit.fromJson(Map<String, dynamic> json) => CarbonCredit(
        id: json['_id'] ?? json['id'] ?? '',
        project: json['project'] ?? '',
        standard: json['standard'] ?? '',
        volume: (json['volume'] ?? 0).toDouble(),
        valuePerUnit: (json['valuePerUnit'] ?? 0).toDouble(),
        status: json['status'] ?? 'Pending',
        createdAt: json['createdAt'] ?? '',
      );
}

class CarbonSummary {
  final List<CarbonCredit> credits;
  final double totalValue;
  final double totalSold;
  final double totalRevenue;

  const CarbonSummary({
    required this.credits,
    required this.totalValue,
    required this.totalSold,
    required this.totalRevenue,
  });

  factory CarbonSummary.fromJson(Map<String, dynamic> json) => CarbonSummary(
        credits: (json['credits'] as List<dynamic>? ?? [])
            .map((e) => CarbonCredit.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalValue: (json['totalValue'] ?? 0).toDouble(),
        totalSold: (json['totalSold'] ?? 0).toDouble(),
        totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      );
}
