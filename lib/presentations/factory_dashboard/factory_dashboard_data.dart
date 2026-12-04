import 'dart:convert';
import 'package:intl/intl.dart';

class FactoryDashboardData {
  const FactoryDashboardData({
    required this.total, required this.completed, required this.pending,
    required this.wip, required this.closed, required this.qcPassed,
    required this.qcFailed, required this.qcPending,
    required this.trend, required this.completion, required this.store,
    this.cancelled = 0, this.other = 0, this.chartDateWarning = false,
  });
  final int total, completed, pending, wip, closed, cancelled, other;
  final int? qcPassed, qcFailed, qcPending;
  final bool chartDateWarning;
  final List<FactoryTrend> trend, completion;
  final List<FactoryStock> store;

  static DateTime? _day(Object? value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return null;
    // The source page uses the Oracle calendar date. Preserve that date
    // instead of shifting it into the browser's timezone.
    final iso = RegExp(r'^(\d{4}-\d{2}-\d{2})(?:$|[T ])').firstMatch(text);
    if (iso != null) {
      try { return DateFormat('yyyy-MM-dd').parseStrict(iso.group(1)!); }
      on FormatException { return null; }
    }
    for (final pattern in ['dd-MMM-yyyy HH:mm:ss','dd-MMM-yyyy','dd-MMM-yy HH:mm:ss','dd-MMM-yy']) {
      try { return DateFormat(pattern,'en_US').parseStrict(text); }
      on FormatException { /* Try the next supported format. */ }
    }
    return null;
  }

  factory FactoryDashboardData.fromBatchStatus(String body, {
    required int organizationId, required DateTime start, required DateTime end,
  }) {
    final raw = jsonDecode(body);
    if (raw is! Map<String,dynamic>) throw const FormatException('Invalid batch response');
    final status = int.tryParse('${raw['status_code'] ?? ''}');
    if (status != null && status != 200) throw const FormatException('Batch API failed');
    final list = raw['batches'];
    if (list is! List) throw const FormatException('Missing batches list');

    final seen = <String>{};
    final records = <Map<String,dynamic>>[];
    for (final item in list) {
      if (item is! Map<String,dynamic>) throw const FormatException('Invalid batch record');
      if (item['organization_id']?.toString() != organizationId.toString()) {
        throw const FormatException('Batch organization mismatch');
      }
      final id = item['batch_id']?.toString().trim() ?? '';
      if (id.isEmpty || !seen.add(id)) {
        throw const FormatException('Missing or duplicate batch ID');
      }
      records.add(item);
    }
    int code(Map<String,dynamic> x) => int.tryParse('${x['batch_status']}') ?? 0;
    int count(int status) => records.where((x)=>code(x)==status).length;
    final pending = count(1), wip = count(2), completed = count(3),
        closed = count(4), cancelled = count(-1);
    final other = records.length-pending-wip-completed-closed-cancelled;
    // Counts are computed from the same returned records as the source
    // page's fallback summary, avoiding fabricated or inconsistent totals.
    final from = DateTime(start.year,start.month,start.day);
    final to = DateTime(end.year,end.month,end.day);
    final doneByDay = <DateTime,int>{};
    final pendingByDay = <DateTime,int>{};
    var warning = false;
    for (final row in records) {
      final actual = _day(row['actual_cmplt_date']);
      if (actual != null) {
        doneByDay.update(actual,(v)=>v+1,ifAbsent:()=>1);
      } else if (code(row)==3 || code(row)==4 ||
          (row['actual_cmplt_date']?.toString().trim().isNotEmpty ?? false)) {
        warning = true;
      }
      if (code(row)==1) {
        final planned = _day(row['plan_start_date']);
        if (planned == null) { warning = true; }
        else { pendingByDay.update(planned,(v)=>v+1,ifAbsent:()=>1); }
      }
    }
    final trend = <FactoryTrend>[], completion = <FactoryTrend>[];
    final lastSeven = DateTime(to.year,to.month,to.day-6);
    for (var day=from;!day.isAfter(to);day=DateTime(day.year,day.month,day.day+1)) {
      final label = DateFormat('dd MMM yy','en_US').format(day);
      final point = FactoryTrend(label,doneByDay[day]??0,pendingByDay[day]??0);
      trend.add(point);
      if (!day.isBefore(lastSeven)) completion.add(point);
    }
    return FactoryDashboardData(total:records.length,completed:completed,
      pending:pending,wip:wip,closed:closed,cancelled:cancelled,other:other,
      qcPassed:null,qcFailed:null,qcPending:null,store:const [],
      trend:trend,completion:completion,chartDateWarning:warning);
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
    map['date'] as String, int.parse(map['completed'].toString()),
    int.parse(map['pending'].toString()),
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
