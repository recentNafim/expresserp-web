import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pran_rfl_erp/presentations/factory_dashboard/factory_dashboard_data.dart';

void main() {
  Map<String,dynamic> fixture()=> {
    'status_code':200,'organization_id':1,'from_date':'2026-11-04','to_date':'2026-12-03',
    'summary':{'total_batch':10,'completed_batch':5,'pending_batch':2,'wip_batch':2,'closed_batch':1,
      'qc_passed_batch':4,'qc_failed_batch':1,'qc_pending_batch':5},
    'production_trend':[],'batch_completion':[],'store_summary':[],
  };
  FactoryDashboardData parse(Map<String,dynamic> x)=>FactoryDashboardData.fromResponse(jsonEncode(x),
    organizationId:1,from:'2026-11-04',to:'2026-12-03');
  test('parses scoped real data',()=>expect(parse(fixture()).total,10));
  test('rejects mismatched organization',()=>expect(()=>parse(fixture()..['organization_id']=2),throwsFormatException));
  test('rejects inconsistent counts',(){
    final f=fixture();f['summary']['total_batch']=11;
    expect(()=>parse(f),throwsFormatException);
  });
}
