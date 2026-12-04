import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pran_rfl_erp/presentations/factory_dashboard/factory_dashboard_data.dart';

void main() {
  Map<String,dynamic> row(int id,int status,{String? actual,String? planned,int org=274}) => {
    'batch_id':id,'organization_id':org,'batch_status':status,
    'actual_cmplt_date':actual,'plan_start_date':planned,
  };
  FactoryDashboardData parse(List<Map<String,dynamic>> rows)=>FactoryDashboardData.fromBatchStatus(
    jsonEncode({'status_code':200,'batches':rows}),organizationId:274,
    start:DateTime(2026,12,1),end:DateTime(2026,12,4));
  test('uses all existing batch statuses and dated chart records',(){
    final d=parse([row(1,3,actual:'2026-12-03T14:00:00'),row(2,1,planned:'2026-12-04'),
      row(3,2),row(4,4,actual:'2026-11-29'),row(5,-1),row(6,-3)]);
    expect(d.total,6); expect(d.completed,1); expect(d.pending,1);
    expect(d.wip,1); expect(d.closed,1); expect(d.cancelled,1); expect(d.other,1);
    expect(d.trend[2].completed,1); expect(d.trend[3].pending,1);
    expect(d.completion.length,4); expect(d.qcPassed,isNull);
    expect(d.store,isEmpty);
  });
  test('rejects a different organization',()=>expect(()=>parse([row(1,1,org:275)]),throwsFormatException));
  test('rejects duplicate IDs',()=>expect(()=>parse([row(1,1),row(1,3)]),throwsFormatException));
  test('missing dates do not invent completion',(){
    final d=parse([row(1,3)]);
    expect(d.chartDateWarning,isTrue);
    expect(d.trend.every((x)=>x.completed==0),isTrue);
  });
}
