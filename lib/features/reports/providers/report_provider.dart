
import 'package:flutter/foundation.dart';

import '../data/report_repository.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider(this._repository);

  final ReportRepository _repository;

  SalesReportData report = SalesReportData.empty();

  bool isLoading = false;
  String? errorMessage;

  DateTime startDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  DateTime endDate = DateTime.now();

  Future<void> loadReport() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      report = await _repository.getSalesReport(
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setPeriod({
    required DateTime start,
    required DateTime end,
  }) async {
    if (start.isAfter(end)) {
      errorMessage = 'Tanggal awal tidak boleh melewati tanggal akhir.';
      notifyListeners();
      return;
    }

    startDate = start;
    endDate = end;

    await loadReport();
  }

  Future<void> setThisMonth() async {
    final now = DateTime.now();

    await setPeriod(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
  }

  Future<void> setLastMonth() async {
    final now = DateTime.now();
    final firstDayThisMonth = DateTime(now.year, now.month, 1);
    final lastDayLastMonth =
        firstDayThisMonth.subtract(const Duration(days: 1));

    await setPeriod(
      start: DateTime(
        lastDayLastMonth.year,
        lastDayLastMonth.month,
        1,
      ),
      end: lastDayLastMonth,
    );
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
}
