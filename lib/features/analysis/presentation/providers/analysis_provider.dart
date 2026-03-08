import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/api/api_provider.dart';
import '../../data/models/esg_report_model.dart';
import '../../data/repositories/analysis_repository.dart';

final analysisRepositoryProvider = Provider<AnalysisRepository>((ref) {
  return AnalysisRepository(ref.watch(apiClientProvider));
});

final reportsProvider = FutureProvider<List<ESGReport>>((ref) async {
  return ref.watch(analysisRepositoryProvider).getReports();
});

final latestReportProvider = FutureProvider<ESGReport?>((ref) async {
  return ref.watch(analysisRepositoryProvider).getLatestReport();
});

// Audit state machine
enum AuditStatus { idle, running, done, error }

class AuditState {
  final AuditStatus status;
  final ESGReport? report;
  final String? error;
  const AuditState({this.status = AuditStatus.idle, this.report, this.error});
}

final auditProvider = StateNotifierProvider<AuditNotifier, AuditState>((ref) {
  return AuditNotifier(ref.watch(analysisRepositoryProvider));
});

class AuditNotifier extends StateNotifier<AuditState> {
  final AnalysisRepository _repo;
  AuditNotifier(this._repo) : super(const AuditState());

  Future<void> runAudit(String rawData) async {
    state = const AuditState(status: AuditStatus.running);
    try {
      final report = await _repo.runAudit(rawData);
      state = AuditState(status: AuditStatus.done, report: report);
    } catch (e) {
      state = AuditState(status: AuditStatus.error, error: e.toString());
    }
  }

  void reset() => state = const AuditState();
}
