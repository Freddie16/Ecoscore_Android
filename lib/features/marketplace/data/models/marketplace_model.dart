// lib/features/marketplace/data/models/marketplace_model.dart

class GreenFund {
  final String id;
  final String name;
  final String provider;
  final String maxFunding;
  final String interestRate;
  final int minEcoScore;
  final String description;
  final String category;
  final bool isEligible;
  final int scoreGap;

  const GreenFund({
    required this.id,
    required this.name,
    required this.provider,
    required this.maxFunding,
    required this.interestRate,
    required this.minEcoScore,
    required this.description,
    required this.category,
    required this.isEligible,
    required this.scoreGap,
  });

  factory GreenFund.fromJson(Map<String, dynamic> json) => GreenFund(
        id: json['_id'] ?? json['id'] ?? '',
        name: json['name'] ?? '',
        provider: json['provider'] ?? '',
        maxFunding: json['maxFunding'] ?? '',
        interestRate: json['interestRate'] ?? '',
        minEcoScore: (json['minEcoScore'] ?? 0).toInt(),
        description: json['description'] ?? '',
        category: json['category'] ?? 'Loan',
        isEligible: json['isEligible'] as bool? ?? false,
        scoreGap: (json['scoreGap'] ?? 0).toInt(),
      );
}

class FundApplication {
  final String id;
  final String fundName;
  final String stage;
  final int progress;
  final String status;

  const FundApplication({
    required this.id,
    required this.fundName,
    required this.stage,
    required this.progress,
    required this.status,
  });

  factory FundApplication.fromJson(Map<String, dynamic> json) =>
      FundApplication(
        id: json['_id'] ?? json['id'] ?? '',
        fundName: json['fundName'] ?? '',
        stage: json['stage'] ?? '',
        progress: (json['progress'] ?? 0).toInt(),
        status: json['status'] ?? 'active',
      );
}
