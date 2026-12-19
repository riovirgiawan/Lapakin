
import 'package:supabase_flutter/supabase_flutter.dart';

class SalesReportData {
  final double totalRevenue;
  final double totalCost;
  final double grossProfit;
  final int totalTransactions;
  final int totalItemsSold;
  final Map<DateTime, double> dailyRevenue;

  const SalesReportData({
    required this.totalRevenue,
    required this.totalCost,
    required this.grossProfit,
    required this.totalTransactions,
    required this.totalItemsSold,
    required this.dailyRevenue,
  });

  factory SalesReportData.empty() {
    return const SalesReportData(
      totalRevenue: 0,
      totalCost: 0,
      grossProfit: 0,
      totalTransactions: 0,
      totalItemsSold: 0,
      dailyRevenue: {},
    );
  }
}

class ReportRepository {
  ReportRepository(this._client);

  final SupabaseClient _client;

  /// Mengambil laporan penjualan berdasarkan periode.
  /// Hanya pesanan completed dan paid yang dihitung.
  /// RLS membatasi data berdasarkan kepemilikan toko Seller.
  Future<SalesReportData> getSalesReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login.');
    }

    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    // Batas akhir eksklusif agar seluruh hari terakhir ikut dihitung.
    final endExclusive = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    ).add(const Duration(days: 1));

    if (endExclusive.isBefore(start) ||
        endExclusive.isAtSameMomentAs(start)) {
      throw ArgumentError('Periode laporan tidak valid.');
    }

    final data = await _client
        .from('orders')
        .select('*, stores(store_name), order_items(*)')
        .eq('order_status', 'completed')
        .eq('payment_status', 'paid')
        .gte('created_at', start.toUtc().toIso8601String())
        .lt('created_at', endExclusive.toUtc().toIso8601String())
        .order('created_at', ascending: true);

    double totalRevenue = 0;
    double totalCost = 0;
    int totalItemsSold = 0;

    final dailyRevenue = <DateTime, double>{};

    for (final rawOrder in data) {
      final order = Map<String, dynamic>.from(rawOrder);
      final rawItems = order['order_items'];

      if (rawItems is! List) continue;

      final createdAt = DateTime.tryParse(
        order['created_at'] as String? ?? '',
      );

      double orderRevenue = 0;

      for (final rawItem in rawItems) {
        final item = Map<String, dynamic>.from(rawItem);

        final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
        final subtotal = (item['subtotal'] as num?)?.toDouble() ?? 0;
        final costPrice =
            (item['cost_price_snapshot'] as num?)?.toDouble() ?? 0;

        orderRevenue += subtotal;
        totalCost += costPrice * quantity;
        totalItemsSold += quantity;
      }

      totalRevenue += orderRevenue;

      if (createdAt != null) {
        final localDate = createdAt.toLocal();
        final date = DateTime(
          localDate.year,
          localDate.month,
          localDate.day,
        );

        dailyRevenue[date] =
            (dailyRevenue[date] ?? 0) + orderRevenue;
      }
    }

    return SalesReportData(
      totalRevenue: totalRevenue,
      totalCost: totalCost,
      grossProfit: totalRevenue - totalCost,
      totalTransactions: data.length,
      totalItemsSold: totalItemsSold,
      dailyRevenue: dailyRevenue,
    );
  }
}
