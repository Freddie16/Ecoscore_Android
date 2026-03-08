import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/marketplace_provider.dart';
import '../../data/models/marketplace_model.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../../../core/api/api_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class MarketplaceScreen extends ConsumerWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fundsAsync = ref.watch(fundsProvider);
    final appsAsync = ref.watch(applicationsProvider);
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Green Funds'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () {
              ref.invalidate(fundsProvider);
              ref.invalidate(applicationsProvider);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined,
                      color: AppColors.primary, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your EcoScore',
                            style: Theme.of(context).textTheme.bodySmall),
                        Text('${user?.ecoScore ?? 0}',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(color: AppColors.primary)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Status',
                          style: Theme.of(context).textTheme.bodySmall),
                      Text('Eco-Verified',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Applications
            appsAsync.when(
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
              data: (apps) => apps.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('My Applications',
                            style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 12),
                        ...apps.map((a) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ApplicationTile(app: a),
                            )),
                        const SizedBox(height: 12),
                      ],
                    )
                  : const SizedBox(),
            ),

            // Funds
            Text('Matching Funds',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            fundsAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => Text(e.toString()),
              data: (funds) => funds.isEmpty
                  ? _EmptyFunds()
                  : Column(
                      children: funds
                          .map((f) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _FundCard(
                                  fund: f,
                                  onApply: () =>
                                      _applyToFund(context, ref, f),
                                ),
                              ))
                          .toList(),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _applyToFund(
      BuildContext context, WidgetRef ref, GreenFund fund) async {
    if (!fund.isEligible) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'You need ${fund.scoreGap} more EcoScore points to qualify.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    try {
      final repo = MarketplaceRepository(ref.read(apiClientProvider));
      await repo.applyToFund(fund.id);
      ref.invalidate(applicationsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Applied to ${fund.name}!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(e.toString()),
              backgroundColor: AppColors.error),
        );
      }
    }
  }
}

class _EmptyFunds extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.account_balance_outlined,
                size: 48, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text('No funds available yet',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Funds will appear once the database is seeded.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _FundCard extends StatelessWidget {
  final GreenFund fund;
  final VoidCallback onApply;
  const _FundCard({required this.fund, required this.onApply});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: fund.isEligible
              ? AppColors.primary.withOpacity(0.4)
              : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fund.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(fund.provider,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.primary)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: fund.category == 'Grant'
                      ? AppColors.scoreHigh.withOpacity(0.1)
                      : AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  fund.category,
                  style: TextStyle(
                    color: fund.category == 'Grant'
                        ? AppColors.scoreHigh
                        : AppColors.info,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(fund.description,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          Row(
            children: [
              _FundStat(label: 'Max Funding', value: fund.maxFunding),
              const SizedBox(width: 16),
              _FundStat(label: 'Rate', value: fund.interestRate),
              const SizedBox(width: 16),
              _FundStat(
                  label: 'Min Score',
                  value: '${fund.minEcoScore}'),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onApply,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                backgroundColor: fund.isEligible
                    ? AppColors.primary
                    : AppColors.surfaceElevated,
                foregroundColor:
                    fund.isEligible ? Colors.black : AppColors.textMuted,
              ),
              child: Text(fund.isEligible
                  ? 'Apply Now'
                  : 'Need ${fund.scoreGap} more points'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FundStat extends StatelessWidget {
  final String label;
  final String value;
  const _FundStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontSize: 9)),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontSize: 12),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _ApplicationTile extends StatelessWidget {
  final FundApplication app;
  const _ApplicationTile({required this.app});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(app.fundName,
                  style: Theme.of(context).textTheme.titleMedium),
              Text(app.stage,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: app.progress / 100,
            backgroundColor: AppColors.border,
            valueColor:
                const AlwaysStoppedAnimation(AppColors.primary),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
          const SizedBox(height: 4),
          Text('${app.progress}% complete',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}