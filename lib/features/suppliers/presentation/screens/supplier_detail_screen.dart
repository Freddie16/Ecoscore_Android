import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/suppliers_provider.dart';
import '../../data/repositories/suppliers_repository.dart';
import '../../../../core/api/api_provider.dart';

class SupplierDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const SupplierDetailScreen({super.key, required this.id});

  @override
  ConsumerState<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends ConsumerState<SupplierDetailScreen> {
  bool _assessing = false;

  Future<void> _runAssessment() async {
    setState(() => _assessing = true);
    try {
      final repo = SuppliersRepository(ref.read(apiClientProvider));
      await repo.assessSupplier(widget.id);
      ref.invalidate(supplierDetailProvider(widget.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _assessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final supplierAsync = ref.watch(supplierDetailProvider(widget.id));

    return Scaffold(
      appBar: AppBar(title: const Text('Supplier Detail')),
      body: supplierAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (supplier) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.business, color: AppColors.primary, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(supplier.name,
                              style: Theme.of(context).textTheme.headlineMedium),
                          Text(supplier.category,
                              style: Theme.of(context).textTheme.bodyMedium),
                          Text(supplier.email,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stats row
              Row(
                children: [
                  _StatChip(label: 'Risk', value: supplier.riskLevel),
                  const SizedBox(width: 12),
                  _StatChip(
                    label: 'Carbon Impact',
                    value: '${supplier.impact.toStringAsFixed(1)} tCO2e',
                  ),
                  const SizedBox(width: 12),
                  _StatChip(label: 'Questionnaire', value: supplier.questionnaireStatus),
                ],
              ),
              const SizedBox(height: 20),

              // Risk narrative
              if (supplier.riskNarrative != null) ...[
                Text('AI Risk Assessment',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(supplier.riskNarrative!,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                const SizedBox(height: 20),
              ],

              // Assess button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _assessing ? null : _runAssessment,
                  icon: _assessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.auto_awesome, size: 18),
                  label: Text(_assessing
                      ? 'Assessing...'
                      : 'Run AI Risk Assessment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontSize: 10)),
            const SizedBox(height: 4),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
