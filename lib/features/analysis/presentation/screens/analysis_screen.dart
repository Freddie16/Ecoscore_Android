import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/analysis_provider.dart';
import '../../data/models/esg_report_model.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/eco_score_ring.dart';

class AnalysisScreen extends ConsumerStatefulWidget {
  const AnalysisScreen({super.key});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  final _textCtrl = TextEditingController();
  String? _fileName;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );
    if (result == null) return;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) return;
    setState(() {
      _fileName = file.name;
      _textCtrl.text = String.fromCharCodes(bytes);
    });
  }

  Future<void> _runAudit() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please paste data or upload a CSV file')),
      );
      return;
    }
    await ref.read(auditProvider.notifier).runAudit(text);
  }

  @override
  Widget build(BuildContext context) {
    final auditState = ref.watch(auditProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ESG Analysis'),
        actions: [
          if (auditState.status != AuditStatus.idle)
            IconButton(
              icon: const Icon(Icons.refresh, size: 20),
              onPressed: () => ref.read(auditProvider.notifier).reset(),
              tooltip: 'New audit',
            ),
        ],
      ),
      body: switch (auditState.status) {
        AuditStatus.idle || AuditStatus.error => _InputView(
            textCtrl: _textCtrl,
            fileName: _fileName,
            error: auditState.error,
            onPickFile: _pickFile,
            onRunAudit: _runAudit,
          ),
        AuditStatus.running => const _LoadingView(),
        AuditStatus.done => _ResultsView(report: auditState.report!),
      },
    );
  }
}

// ── Input view ────────────────────────────────────────────────────────────────

class _InputView extends StatelessWidget {
  final TextEditingController textCtrl;
  final String? fileName;
  final String? error;
  final VoidCallback onPickFile;
  final VoidCallback onRunAudit;

  const _InputView({
    required this.textCtrl,
    required this.fileName,
    required this.error,
    required this.onPickFile,
    required this.onRunAudit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'AI ESG Audit',
            subtitle: 'Upload your financial data for an AI-powered ESG analysis',
          ),
          const SizedBox(height: 20),

          // Upload button
          GestureDetector(
            onTap: onPickFile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: fileName != null ? AppColors.primary : AppColors.border,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    fileName != null ? Icons.check_circle : Icons.upload_file,
                    color: fileName != null ? AppColors.primary : AppColors.textMuted,
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    fileName ?? 'Tap to upload CSV / TXT',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: fileName != null
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                  ),
                  if (fileName == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'M-Pesa statements, utility bills, payroll exports',
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text('Or paste data directly',
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TextFormField(
            controller: textCtrl,
            maxLines: 8,
            style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            decoration: const InputDecoration(
              hintText: 'Paste your transaction data, utility bills, payroll data...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),

          if (error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: Text(error!,
                  style: const TextStyle(color: AppColors.error, fontSize: 13)),
            ),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onRunAudit,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('Run AI Audit'),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Loading view ──────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 24),
          Text('Running AI ESG Audit...',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Analysing your data against Kenyan ESG standards',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ── Results view ──────────────────────────────────────────────────────────────

class _ResultsView extends StatelessWidget {
  final ESGReport report;
  const _ResultsView({required this.report});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: EcoScoreRing(score: report.overallScore, size: 140)),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Audit Results'),
          const SizedBox(height: 12),

          ...report.results.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _ResultCard(result: r),
              )),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ResultCard extends StatefulWidget {
  final AnalysisResult result;
  const _ResultCard({required this.result});

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  bool _expanded = false;

  Color get _scoreColor {
    if (widget.result.score >= 80) return AppColors.scoreHigh;
    if (widget.result.score >= 60) return AppColors.scoreMid;
    if (widget.result.score >= 40) return AppColors.scoreWarn;
    return AppColors.scoreLow;
  }

  IconData get _icon {
    return switch (widget.result.category) {
      'Environmental' => Icons.eco,
      'Social' => Icons.people,
      _ => Icons.gavel,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _scoreColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_icon, color: _scoreColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.result.category,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: widget.result.score / 100,
                          backgroundColor: AppColors.border,
                          valueColor: AlwaysStoppedAnimation(_scoreColor),
                          minHeight: 4,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '${widget.result.score}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: _scoreColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Findings',
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Text(widget.result.findings,
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  Text('Recommendations',
                      style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  ...widget.result.recommendations.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(top: 6, right: 10),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Text(r,
                                  style:
                                      Theme.of(context).textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
