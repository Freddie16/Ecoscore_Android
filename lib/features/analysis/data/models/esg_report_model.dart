class AnalysisResult {
  final String category;
  final int score;
  final String findings;
  final List<String> recommendations;

  const AnalysisResult({
    required this.category,
    required this.score,
    required this.findings,
    required this.recommendations,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      category: json['category'] ?? '',
      score: (json['score'] ?? 0).toInt(),
      findings: json['findings'] ?? '',
      recommendations: List<String>.from(json['recommendations'] ?? []),
    );
  }
}

class ESGReport {
  final String id;
  final List<AnalysisResult> results;
  final int overallScore;
  final String status;
  final String createdAt;

  const ESGReport({
    required this.id,
    required this.results,
    required this.overallScore,
    required this.status,
    required this.createdAt,
  });

  factory ESGReport.fromJson(Map<String, dynamic> json) {
    return ESGReport(
      id: json['_id'] ?? json['id'] ?? '',
      results: (json['results'] as List<dynamic>? ?? [])
          .map((e) => AnalysisResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      overallScore: (json['overallScore'] ?? 0).toInt(),
      status: json['status'] ?? 'completed',
      createdAt: json['createdAt'] ?? '',
    );
  }

  AnalysisResult? get environmental =>
      results.where((r) => r.category == 'Environmental').firstOrNull;

  AnalysisResult? get social =>
      results.where((r) => r.category == 'Social').firstOrNull;

  AnalysisResult? get governance =>
      results.where((r) => r.category == 'Governance').firstOrNull;
}
