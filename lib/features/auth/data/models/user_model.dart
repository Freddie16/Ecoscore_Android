import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String businessName;
  final String email;
  final String tier;
  final String subscriptionStatus;
  final int ecoScore;
  final double carbonCreditsBalance;
  final String? trialEndDate;

  const UserModel({
    required this.id,
    required this.businessName,
    required this.email,
    required this.tier,
    required this.subscriptionStatus,
    required this.ecoScore,
    required this.carbonCreditsBalance,
    this.trialEndDate,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      businessName: json['businessName'] ?? '',
      email: json['email'] ?? '',
      tier: json['tier'] ?? 'Free',
      subscriptionStatus: json['subscriptionStatus'] ?? 'none',
      ecoScore: (json['ecoScore'] ?? 0).toInt(),
      carbonCreditsBalance: (json['carbonCreditsBalance'] ?? 0).toDouble(),
      trialEndDate: json['trialEndDate'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'businessName': businessName,
    'email': email,
    'tier': tier,
    'subscriptionStatus': subscriptionStatus,
    'ecoScore': ecoScore,
    'carbonCreditsBalance': carbonCreditsBalance,
    'trialEndDate': trialEndDate,
  };

  bool get isPro => tier == 'Pro' || tier == 'Enterprise';
  bool get isEnterprise => tier == 'Enterprise';

  @override
  List<Object?> get props => [id, businessName, email, tier, ecoScore];
}
