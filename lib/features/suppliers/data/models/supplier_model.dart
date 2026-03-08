class SupplierModel {
  final String id;
  final String name;
  final String category;
  final String email;
  final String riskLevel;
  final double impact;
  final String questionnaireStatus;
  final String? notes;
  final String? riskNarrative;
  final String createdAt;

  const SupplierModel({
    required this.id,
    required this.name,
    required this.category,
    required this.email,
    required this.riskLevel,
    required this.impact,
    required this.questionnaireStatus,
    this.notes,
    this.riskNarrative,
    required this.createdAt,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      email: json['email'] ?? '',
      riskLevel: json['riskLevel'] ?? 'Medium',
      impact: (json['impact'] ?? 0).toDouble(),
      questionnaireStatus: json['questionnaireStatus'] ?? 'Not Started',
      notes: json['notes'],
      riskNarrative: json['riskNarrative'],
      createdAt: json['createdAt'] ?? '',
    );
  }
}
