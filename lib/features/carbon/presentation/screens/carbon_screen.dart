import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/carbon_provider.dart';
import '../../data/models/carbon_model.dart';
import '../../data/repositories/carbon_repository.dart';
import '../../../../core/api/api_provider.dart';

class CarbonScreen extends ConsumerWidget {
  const CarbonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carbonAsync = ref.watch(carbonProvider);
    final fmt = NumberFormat('#,##0', 'en_KE');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carbon Credits'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: () => ref.invalidate(carbonProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showRegisterSheet(context, ref),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
        child: const Icon(Icons.add),
      ),
      body: carbonAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (summary) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary cards
              Row(
                children: [
                  _SummaryCard(
                      label: 'Tradeable Value',
                      value: 'KES ${fmt.format(summary.totalValue)}',
                      icon: Icons.monetization_on,
                      color: AppColors.primary),
                  const SizedBox(width: 12),
                  _SummaryCard(
                      label: 'Revenue Earned',
                      value: 'KES ${fmt.format(summary.totalRevenue)}',
                      icon: Icons.trending_up,
                      color: AppColors.info),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Carbon Projects',
                      style: Theme.of(context).textTheme.headlineMedium),
                  TextButton.icon(
                    onPressed: () => _showRegisterSheet(context, ref),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Register'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (summary.credits.isEmpty)
                _EmptyCredits(onRegister: () => _showRegisterSheet(context, ref))
              else
                ...summary.credits.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CreditCard(
                        credit: c,
                        onAction: () async {
                          await _handleAction(context, ref, c);
                        },
                      ),
                    )),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(
      BuildContext context, WidgetRef ref, CarbonCredit credit) async {
    final repo = CarbonRepository(ref.read(apiClientProvider));
    try {
      if (credit.status == 'Pending') {
        await repo.verify(credit.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Credit verified!')),
          );
        }
      } else if (credit.status == 'Verified') {
        await repo.list(credit.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Listed on market!')),
          );
        }
      } else if (credit.status == 'Listed') {
        await repo.sell(credit.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Marked as sold!')),
          );
        }
      }
      ref.invalidate(carbonProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _showRegisterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _RegisterCreditSheet(
        onSaved: () => ref.invalidate(carbonProvider),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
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
                    ?.copyWith(fontSize: 14),
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _EmptyCredits extends StatelessWidget {
  final VoidCallback onRegister;
  const _EmptyCredits({required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(Icons.monetization_on_outlined,
                size: 56, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text('No carbon credits yet',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Register a carbon project to get started',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: onRegister, child: const Text('Register Credit')),
          ],
        ),
      ),
    );
  }
}

class _CreditCard extends StatelessWidget {
  final CarbonCredit credit;
  final VoidCallback onAction;
  const _CreditCard({required this.credit, required this.onAction});

  Color get _statusColor => switch (credit.status) {
        'Verified' => AppColors.scoreHigh,
        'Listed' => AppColors.info,
        'Sold' => AppColors.textMuted,
        _ => AppColors.warning,
      };

  String get _actionLabel => switch (credit.status) {
        'Pending' => 'Verify',
        'Verified' => 'List on Market',
        'Listed' => 'Mark Sold',
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0', 'en_KE');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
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
                    Text(credit.project,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text('${credit.standard} • ${credit.volume} tCO2e',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  credit.status,
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'KES ${fmt.format(credit.totalValue)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              if (_actionLabel.isNotEmpty)
                ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(_actionLabel,
                      style: const TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RegisterCreditSheet extends ConsumerStatefulWidget {
  final VoidCallback onSaved;
  const _RegisterCreditSheet({required this.onSaved});

  @override
  ConsumerState<_RegisterCreditSheet> createState() =>
      _RegisterCreditSheetState();
}

class _RegisterCreditSheetState extends ConsumerState<_RegisterCreditSheet> {
  final _projectCtrl = TextEditingController();
  final _volumeCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();
  String _standard = AppConstants.carbonStandards.first;
  bool _saving = false;

  @override
  void dispose() {
    _projectCtrl.dispose();
    _volumeCtrl.dispose();
    _valueCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_projectCtrl.text.isEmpty ||
        _volumeCtrl.text.isEmpty ||
        _valueCtrl.text.isEmpty) return;
    setState(() => _saving = true);
    try {
      final repo = CarbonRepository(ref.read(apiClientProvider));
      await repo.create({
        'project': _projectCtrl.text.trim(),
        'standard': _standard,
        'volume': double.tryParse(_volumeCtrl.text) ?? 0,
        'valuePerUnit': double.tryParse(_valueCtrl.text) ?? 0,
      });
      widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Register Carbon Credit',
              style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 20),
          TextField(
            controller: _projectCtrl,
            decoration:
                const InputDecoration(hintText: 'Project Name (e.g. Solar Transition 2026)'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _standard,
            dropdownColor: AppColors.surfaceElevated,
            decoration: const InputDecoration(hintText: 'Standard'),
            items: AppConstants.carbonStandards
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => _standard = v!),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _volumeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Volume (tCO2e)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _valueCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(hintText: 'Value/unit (KES)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black))
                  : const Text('Register & Initiate Verification'),
            ),
          ),
        ],
      ),
    );
  }
}
