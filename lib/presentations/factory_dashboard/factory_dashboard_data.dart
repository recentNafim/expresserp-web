import 'dart:convert';

class FactoryDashboardData {
  const FactoryDashboardData({
    required this.total, required this.completed, required this.pending,
    required this.wip, required this.closed, required this.qcPassed,
    required this.qcFailed, required this.qcPending,
    required this.trend, required this.completion, required this.store,
  });
  final int total, completed, pending, wip, closed, qcPassed, qcFailed, qcPending;
  final List<FactoryTrend> trend, completion;
  final List<FactoryStock> store;

  static int count(Object? value) {
    final n = num.tryParse(value.toString());
    if (n == null || !n.isFinite || n < 0 || n != n.roundToDouble()) {
      throw const FormatException('Invalid dashboard count');
    }
    return n.toInt();
  }

  factory FactoryDashboardData.fromResponse(String body, {
    required int organizationId, required String from, required String to,
  }) {
    final raw = jsonDecode(body);
    if (raw is! Map || raw['status_code'].toString() != '200' ||
        raw['organization_id'].toString() != organizationId.toString() ||
        raw['from_date'] != from || raw['to_date'] != to) {
      throw const FormatException('Dashboard scope or response is invalid');
    }
    final data = Map<String, dynamic>.from(raw['summary'] as Map);
    List<FactoryTrend> points(String key) => (raw[key] as List)
        .map((e) => FactoryTrend.fromMap(Map<String, dynamic>.from(e as Map))).toList();
    final result = FactoryDashboardData(
      total: count(data['total_batch']), completed: count(data['completed_batch']),
      pending: count(data['pending_batch']), wip: count(data['wip_batch']),
      closed: count(data['closed_batch']), qcPassed: count(data['qc_passed_batch']),
      qcFailed: count(data['qc_failed_batch']), qcPending: count(data['qc_pending_batch']),
      trend: points('production_trend'), completion: points('batch_completion'),
      store: (raw['store_summary'] as List).map((e) =>
        FactoryStock.fromMap(Map<String, dynamic>.from(e as Map))).toList(),
    );
    if (result.completed + result.pending + result.wip + result.closed != result.total ||
        result.qcPassed + result.qcFailed + result.qcPending > result.total) {
      throw const FormatException('Inconsistent dashboard totals');
    }
    return result;
  }

  // Illustrative data only. Never returned as a fallback for failed live API.
  static const demo = FactoryDashboardData(
    total: 1248, completed: 870, pending: 258, wip: 96, closed: 24,
    qcPassed: 812, qcFailed: 136, qcPending: 300,
    trend: [
      FactoryTrend('04 Nov',20,9), FactoryTrend('07 Nov',20,8),
      FactoryTrend('10 Nov',29,9), FactoryTrend('13 Nov',21,9),
      FactoryTrend('16 Nov',35,15), FactoryTrend('19 Nov',32,10),
      FactoryTrend('22 Nov',25,9), FactoryTrend('25 Nov',39,15),
      FactoryTrend('28 Nov',30,8), FactoryTrend('01 Dec',40,15),
      FactoryTrend('03 Dec',34,14),
    ],
    completion: [
      FactoryTrend('27 Nov',12,0),FactoryTrend('28 Nov',20,0),
      FactoryTrend('29 Nov',22,0),FactoryTrend('30 Nov',29,0),
      FactoryTrend('01 Dec',28,0),FactoryTrend('02 Dec',34,0),
      FactoryTrend('03 Dec',42,0),
    ],
    store: [
      FactoryStock('G01.RM',1245780,'KG'),FactoryStock('G01.PK',984320,'PCS'),
      FactoryStock('G01.FG',256470,'PCS'),FactoryStock('G01.SF',112350,'PCS'),
    ],
  );
}
class FactoryTrend {
  const FactoryTrend(this.label,this.completed,this.pending);
  final String label;
  final int completed,pending;
  factory FactoryTrend.fromMap(Map<String,dynamic> map) => FactoryTrend(
    map['date'] as String, FactoryDashboardData.count(map['completed']),
    FactoryDashboardData.count(map['pending']),
  );
}
class FactoryStock {
  const FactoryStock(this.code,this.quantity,this.uom);
  final String code,uom;
  final num quantity;
  factory FactoryStock.fromMap(Map<String,dynamic> map) {
    final qty = num.tryParse(map['on_hand_qty'].toString());
    if (qty == null || !qty.isFinite) throw const FormatException('Invalid stock quantity');
    return FactoryStock(map['subinventory_code'] as String,qty,map['uom'] as String);
  }
}
