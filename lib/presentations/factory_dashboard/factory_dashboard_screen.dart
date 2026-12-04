import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'factory_dashboard_data.dart';

const _blue = Color(0xFF0868D9);
const _green = Color(0xFF0BA65B);
const _completedColor = Color(0xFF0891B2);
const _orange = Color(0xFFF58B16);
const _purple = Color(0xFF8148DB);
const _red = Color(0xFFE54552);
const _navy = Color(0xFF103361);
const _muted = Color(0xFF64748B);
const _gray = Color(0xFF9AA8BC);
final _number = NumberFormat.decimalPattern('en_US');

class FactoryDashboardScreen extends StatefulWidget {
  const FactoryDashboardScreen({super.key});
  static const routeName = 'factory-dashboard';
  static const routePath = '/factory-dashboard';

  @override
  State<FactoryDashboardScreen> createState() => _FactoryDashboardScreenState();
}

class _FactoryDashboardScreenState extends State<FactoryDashboardScreen> {
  List<UserOrg> _orgs = [];
  int? _org;
  late DateTimeRange _range;
  bool _loadingOrgs = true, _loading = false, _demo = false;
  String? _orgError, _error;
  FactoryDashboardData? _data;
  int _revision = 0;
  late final LoggedUserState _session;

  @override
  void initState() {
    super.initState();
    final now = DateUtils.dateOnly(DateTime.now());
    _range = DateTimeRange(start: now.subtract(const Duration(days:29)),end:now);
    _session = context.read<LoggedUserInfoCubit>().state;
    if (kIsWeb) _loadOrgs();
  }

  bool _current(int revision) {
    if (!mounted || revision != _revision) return false;
    final session = context.read<LoggedUserInfoCubit>().state;
    return session.userInfoModel?.userId == _session.userInfoModel?.userId &&
        session.companyModel?.baseUrl == _session.companyModel?.baseUrl &&
        session.companyModel != null && session.userInfoModel != null;
  }

  Future<void> _loadOrgs() async {
    final revision = ++_revision;
    setState(() { _loadingOrgs = true; _orgError = null; _data = null; _loading = false; });
    try {
      final user = _session.userInfoModel;
      if (user == null || _session.companyModel == null) throw StateError('No session');
      final list = await getService<DataRepo>().getUserOrg(userid:user.userId)
          .timeout(const Duration(seconds:30));
      if (!_current(revision)) return;
      final seen = <int>{};
      final orgs = list.where((x) => x.organizationId != null && x.organizationId! > 0 &&
          seen.add(x.organizationId!)).toList();
      setState(() {
        _orgs = orgs; _org = orgs.isEmpty ? null : orgs.first.organizationId;
        _loadingOrgs = false;
        if (orgs.isEmpty) _orgError = 'No factory assigned to your account.';
      });
      if (_org != null) await _load();
    } catch (_) {
      if (!_current(revision)) return;
      setState(() { _loadingOrgs = false; _orgError = 'Unable to load your factory list. Check your connection and permissions.'; });
    }
  }

  Future<void> _load() async {
    final org = _org;
    if (org == null || _demo || !_orgs.any((x) => x.organizationId == org)) return;
    final revision = ++_revision;
    final user = _session.userInfoModel;
    final base = _session.companyModel?.baseUrl.trim().replaceFirst(RegExp(r'/+$'),'');
    final start = _range.start, end = _range.end;
    setState(() { _loading = true; _error = null; _data = null; });
    try {
      if (user == null || base == null || base.isEmpty) throw StateError('No session');
      final origin = Uri.parse(base);
      if (origin.scheme != 'https' || !origin.hasAuthority || origin.userInfo.isNotEmpty) {
        throw StateError('Invalid company HTTPS URL');
      }
      final uri = Uri.parse('$base/ords/rpro/batch/batch_status').replace(
        queryParameters: {'p_organization_id':'$org'});
      final response = await http.get(uri,headers:const {'Accept':'application/json'})
          .timeout(const Duration(seconds:45));
      if (!_current(revision)) return;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        setState(() { _loading = false;
          _error = 'Batch Status API unavailable (HTTP ${response.statusCode}). Please retry.'; });
        return;
      }
      final data = FactoryDashboardData.fromBatchStatus(
          utf8.decode(response.bodyBytes), organizationId:org,
          start:start,end:end);
      if (!_current(revision)) return;
      setState(() { _data = data; _loading = false; });
    } catch (_) {
      if (!_current(revision)) return;
      setState(() { _loading = false;
        _error = 'Unable to load batch status. Check network permission and the existing Batch Status API, then retry.'; });
    }
  }

  Future<void> _pickDates() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final result = await showDateRangePicker(context:context,firstDate:DateTime(2020),
      lastDate:now,initialDateRange:_range);
    if (!mounted || result == null) return;
    setState(() { _range = result; });
    await _load();
  }

  void _toggleDemo() {
    ++_revision;
    setState(() { _demo = !_demo; _data = null; _loading = false; _error = null; });
    if (!_demo) {
      if (_orgs.isEmpty) { _loadOrgs(); } else { _load(); }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();
    return BlocListener<LoggedUserInfoCubit,LoggedUserState>(
      listener:(context,state) {
        if (state.userInfoModel?.userId != _session.userInfoModel?.userId ||
            state.companyModel?.baseUrl != _session.companyModel?.baseUrl) {
          ++_revision;
          context.go('/dashboard-screen');
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFE9F2FF),
        body: Container(
          decoration:const BoxDecoration(gradient:LinearGradient(
            begin:Alignment.topLeft,end:Alignment.bottomRight,
            colors:[Color(0xFF174B98),Color(0xFF2464AC),Color(0xFFE4F0FF),Color(0xFFF1F6FF)],
            stops:[0,.22,.58,1])),
          child: SafeArea(child:LayoutBuilder(builder:(context, constraints) {
            final width = constraints.maxWidth;
            final data = _demo ? FactoryDashboardData.demo : _data;
            final anim = MediaQuery.of(context).disableAnimations ? 0 : 850;
            final hasNotice = _demo || _orgError != null || _error != null ||
                (!_demo && data?.chartDateWarning == true);
            // Fit the desktop dashboard to the actual browser viewport.
            // Narrow, very short, or accessibility-scaled windows retain
            // scrolling rather than clipping charts or overflowing.
            final fit = width >= 1050 &&
                constraints.maxHeight >= (hasNotice ? 650 : 560) &&
                MediaQuery.textScalerOf(context).scale(1) <= 1.15;
            final medium = width >= 680;
            final gap = fit ? 10.0 : 14.0;

            Widget kpis() => LayoutBuilder(builder:(context,c) {
              final columns = fit || c.maxWidth >= 1160 ? 4 : c.maxWidth >= 650 ? 2 : 1;
              final cardWidth = (c.maxWidth-gap*(columns-1))/columns;
              final cardHeight = fit ? 86.0 : 112.0;
              return Wrap(spacing:gap,runSpacing:gap,children:[
                _Kpi(width:cardWidth,height:cardHeight,label:'Total Batch',value:data?.total,total:null,color:_blue,icon:Icons.factory_outlined,animationMs:anim),
                _Kpi(width:cardWidth,height:cardHeight,label:'Completed Batch',value:data?.completed,total:data?.total,color:_completedColor,icon:Icons.check_circle_outline,animationMs:anim),
                _Kpi(width:cardWidth,height:cardHeight,label:'Pending Batch',value:data?.pending,total:data?.total,color:_orange,icon:Icons.hourglass_top,animationMs:anim),
                _Kpi(width:cardWidth,height:cardHeight,label:'QC Passed Batch',value:data?.qcPassed,total:data?.total,color:_purple,icon:Icons.science_outlined,animationMs:anim),
              ]);
            });

            final trend = _Panel(fill:fit,title:'Production Trend (Actual / Planned)',
              icon:Icons.show_chart,child:_trend(data,anim));
            final batch = _Panel(fill:fit,title:'Batch Status',icon:Icons.donut_large,
              child:_donut(data==null?null:[
                _Slice('Completed',data.completed,_completedColor),_Slice('Pending',data.pending,_orange),
                _Slice('WIP',data.wip,_blue),_Slice('Closed',data.closed,_green),
                if(data.cancelled>0) _Slice('Cancelled',data.cancelled,_red),
                if(data.other>0) _Slice('Other',data.other,_purple),
              ],data?.total,anim));
            final qc = _Panel(fill:fit,title:'QC Result',icon:Icons.verified_outlined,
              child:data==null||data.qcPassed==null||data.qcFailed==null||data.qcPending==null
                ? const SizedBox(height:245,child:Center(child:Text('QC API not connected',style:TextStyle(color:_muted))))
                : _donut([
                  _Slice('Passed',data.qcPassed!,_green),_Slice('Failed',data.qcFailed!,_red),
                  _Slice('Pending',data.qcPending!,_gray),
                ],data.qcPassed!+data.qcFailed!+data.qcPending!,anim));
            final store = _Panel(fill:fit,title:'Store Summary (On-Hand Inventory)',
              icon:Icons.inventory_2_outlined,child:_store(data));
            final bars = _Panel(fill:fit,title:'Batch Completion (Last 7 Days)',
              icon:Icons.bar_chart,child:_bars(data,anim));

            final header = _header(medium,compact:fit);
            final footer = Text(
              _demo ? 'Illustrative figures • Demo mode' :
                'ExpressERP • Factory batch snapshot; charts by selected date range',
              textAlign:TextAlign.center,style:const TextStyle(color:_navy,fontSize:11),
            );
            final notices = <Widget>[
              if (_demo)
                _notice('DEMO PREVIEW • Sample data only • Not actual factory performance',Icons.science_outlined)
              else if (_orgError != null)
                _notice(_orgError!,Icons.warning_amber_rounded,action:_loadOrgs)
              else if (_error != null)
                _notice(_error!,Icons.warning_amber_rounded,action:_load)
              else if (_loading || _loadingOrgs)
                const LinearProgressIndicator(minHeight:3),
              if (!_demo && data?.chartDateWarning == true)
                _notice('Some batch dates are missing or unrecognized. Charts include only recorded, readable dates.',Icons.info_outline),
            ];

            if (fit) {
              return Padding(
                padding:const EdgeInsets.fromLTRB(14,10,14,10),
                child:Center(child:ConstrainedBox(
                  constraints:const BoxConstraints(maxWidth:1800),
                  child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                    header,
                    for(final notice in notices) ...[const SizedBox(height:6),notice],
                    SizedBox(height:gap),kpis(),SizedBox(height:gap),
                    Expanded(flex: 6,child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                      Expanded(flex:2,child:trend),SizedBox(width:gap),
                      Expanded(child:batch),SizedBox(width:gap),Expanded(child:qc),
                    ])),
                    SizedBox(height:gap),
                    Expanded(flex:4,child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                      Expanded(child:store),SizedBox(width:gap),Expanded(child:bars),
                    ])),
                    const SizedBox(height:6),footer,
                  ]),
                )),
              );
            }

            // Keep all content reachable at small browser sizes and high zoom.
            return SingleChildScrollView(
              padding:const EdgeInsets.all(14),
              child:Center(child:ConstrainedBox(
                constraints:const BoxConstraints(maxWidth:1800),
                child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                  header,
                  for(final notice in notices) ...[SizedBox(height:gap),notice],
                  SizedBox(height:gap),kpis(),SizedBox(height:gap),
                  LayoutBuilder(builder:(context,c) {
                    final w=c.maxWidth;
                    final wide=w>=1160;
                    final half=(w-gap)/2;
                    final quarter=(w-3*gap)/4;
                    return Wrap(spacing:gap,runSpacing:gap,children:[
                      SizedBox(width:wide?half:w,child:trend),
                      SizedBox(width:wide?quarter:medium?half:w,child:batch),
                      SizedBox(width:wide?quarter:medium?half:w,child:qc),
                    ]);
                  }),
                  SizedBox(height:gap),
                  LayoutBuilder(builder:(context,c) {
                    final w=medium?(c.maxWidth-gap)/2:c.maxWidth;
                    return Wrap(spacing:gap,runSpacing:gap,children:[
                      SizedBox(width:w,child:store),SizedBox(width:w,child:bars),
                    ]);
                  }),
                  SizedBox(height:gap),footer,
                ]),
              )),
            );
          })),
        ),
      ),
    );
  }

  Widget _header(bool medium,{bool compact=false}) {
    return Wrap(spacing:compact?12:18,runSpacing:compact?6:14,crossAxisAlignment:WrapCrossAlignment.center,
      alignment:WrapAlignment.spaceBetween,children:[
        Row(mainAxisSize:MainAxisSize.min,children:[
          IconButton(onPressed:(){ if (context.canPop()) {context.pop();} else {context.go('/dashboard-screen');}},
            tooltip:'Back to dashboard',icon:const Icon(Icons.arrow_back,color:Colors.white)),
          Image.asset('assets/images/company_logo_pran_rfl.png',height:compact?30:40,
            errorBuilder:(_,__,___)=>const Icon(Icons.factory,color:Colors.white,size:32)),
          const SizedBox(width:10),
          Text('ExpressERP',style:TextStyle(color:Colors.white,fontSize:compact?18:22,fontWeight:FontWeight.w800)),
        ]),
        Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Factory Dashboard',style:TextStyle(color:Colors.white,fontSize:compact?17:22,fontWeight:FontWeight.bold)),
          if(compact) Text(_session.userInfoModel?.userName??'',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w600)),
        ]),
        Wrap(spacing:compact?6:10,runSpacing:compact?4:8,crossAxisAlignment:WrapCrossAlignment.center,children:[
          SizedBox(width:compact?190:235,child:DropdownButtonFormField<int>(
            value:_orgs.any((x)=>x.organizationId==_org)?_org:null,
            isExpanded:true,decoration:const InputDecoration(labelText:'Factory',filled:true,fillColor:Colors.white,
              border:OutlineInputBorder(),isDense:true,contentPadding:EdgeInsets.symmetric(horizontal:10,vertical:8)),
            items:_orgs.map((x)=>DropdownMenuItem<int>(value:x.organizationId,
              child:Text(x.toString(),overflow:TextOverflow.ellipsis))).toList(),
            onChanged:_demo||_loadingOrgs?null:(value){setState(()=>_org=value);_load();},
          )),
          OutlinedButton.icon(style:OutlinedButton.styleFrom(backgroundColor:Colors.white,foregroundColor:_navy),
            onPressed:_demo?null:_pickDates,icon:const Icon(Icons.date_range),
            label:Text('${DateFormat('dd MMM yy').format(_range.start)} – ${DateFormat('dd MMM yy').format(_range.end)}')),
          IconButton(tooltip:'Refresh',onPressed:_demo||_loading||_loadingOrgs?null:(_org==null?_loadOrgs:_load),
            icon:Icon(Icons.refresh,color:compact?_navy:Colors.white)),
          FilledButton.tonal(onPressed:_toggleDemo,child:Text(_demo?'Exit demo':'Demo preview')),
        ]),
        if(!compact) Text(_session.userInfoModel?.userName??'',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600)),
      ]);
  }

  Widget _notice(String text,IconData icon,{VoidCallback? action}) => Container(
    padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),decoration:BoxDecoration(color:const Color(0xFFFFF3D8),borderRadius:BorderRadius.circular(12)),
    child:Row(children:[Icon(icon,color:_orange),const SizedBox(width:10),Expanded(child:Text(text,style:const TextStyle(color:_navy))),
      if(action!=null) TextButton(onPressed:action,child:const Text('Retry'))]));

  Widget _empty() => const Center(child:Text('Data unavailable',style:TextStyle(color:_muted)));

  Widget _trend(FactoryDashboardData? d,int anim) {
    if(d==null||d.trend.isEmpty)return SizedBox(height:245,child:_empty());
    return SizedBox(height:245,child:SfCartesianChart(
      margin:const EdgeInsets.all(4),
      legend:const Legend(isVisible:true,position:LegendPosition.top,textStyle:TextStyle(fontSize:10)),
      tooltipBehavior:TooltipBehavior(enable:true),
      primaryXAxis:const CategoryAxis(majorGridLines:MajorGridLines(width:0),labelIntersectAction:AxisLabelIntersectAction.hide),
      primaryYAxis:const NumericAxis(minimum:0),
      series:<CartesianSeries<FactoryTrend,String>>[
        SplineAreaSeries<FactoryTrend,String>(name:'Actual completion',dataSource:d.trend,xValueMapper:(x,_)=>x.label,yValueMapper:(x,_)=>x.completed,
          color:_blue.withOpacity(.21),borderColor:_blue,borderWidth:2.5,animationDuration:anim.toDouble(),markerSettings:const MarkerSettings(isVisible:true)),
        SplineAreaSeries<FactoryTrend,String>(name:'Current pending by planned start',dataSource:d.trend,xValueMapper:(x,_)=>x.label,yValueMapper:(x,_)=>x.pending,
          color:_orange.withOpacity(.16),borderColor:_orange,borderWidth:2,animationDuration:anim.toDouble(),markerSettings:const MarkerSettings(isVisible:true)),
      ],
    ));
  }
  Widget _donut(List<_Slice>? slices,int? total,int anim) {
    if(slices==null||total==null)return SizedBox(height:245,child:_empty());
    if(total==0)return const SizedBox(height:245,child:Center(child:Text('0 batches',style:TextStyle(color:_muted))));
    return SizedBox(height:245,child:Column(children:[
      Expanded(child:Stack(alignment:Alignment.center,children:[
        Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text(_number.format(total),style:const TextStyle(fontSize:23,fontWeight:FontWeight.w800,color:_navy)),
          const Text('Batches',style:TextStyle(color:_muted,fontSize:12)),
        ])),
        SfCircularChart(margin:EdgeInsets.zero,tooltipBehavior:TooltipBehavior(enable:true),
          series:<CircularSeries<_Slice,String>>[
            DoughnutSeries<_Slice,String>(dataSource:slices,xValueMapper:(s,_)=>s.label,yValueMapper:(s,_)=>s.count,
              pointColorMapper:(s,_)=>s.color,innerRadius:'70%',radius:'88%',animationDuration:anim.toDouble(),strokeColor:Colors.white,strokeWidth:1.5),
          ]),
      ])),
      Wrap(spacing:10,runSpacing:5,alignment:WrapAlignment.center,children:slices.map((s)=>Row(mainAxisSize:MainAxisSize.min,children:[
        Container(width:9,height:9,decoration:BoxDecoration(color:s.color,borderRadius:BorderRadius.circular(2))),
        const SizedBox(width:4),Text('${s.label} ${_number.format(s.count)}',style:const TextStyle(fontSize:11,color:_navy,fontWeight:FontWeight.w600)),
      ])).toList()),
    ]));
  }
  Widget _store(FactoryDashboardData? d) {
    if(d==null||d.store.isEmpty)return const SizedBox(height:190,child:Center(child:Text('Store API not connected',style:TextStyle(color:_muted))));
    return ConstrainedBox(constraints:const BoxConstraints(minHeight:190,maxHeight:250),
      child:Row(children:[
        Container(width:64,height:64,decoration:BoxDecoration(
          gradient:const LinearGradient(colors:[Color(0xFFFFD38B),_orange],begin:Alignment.topLeft,end:Alignment.bottomRight),
          borderRadius:BorderRadius.circular(18),boxShadow:const [BoxShadow(color:Color(0x335A3B12),blurRadius:12,offset:Offset(0,7))]),
          child:const Icon(Icons.inventory_2,color:Colors.white,size:38)),
        const SizedBox(width:12),
        Expanded(child:ListView.separated(shrinkWrap:true,itemCount:d.store.length,separatorBuilder:(_,__)=>const Divider(height:8),
          itemBuilder:(context,i){final s=d.store[i];return Row(children:[
            Expanded(child:Text(s.code,style:const TextStyle(color:_navy,fontWeight:FontWeight.w700))),
            Flexible(child:Text('${_number.format(s.quantity)} ${s.uom}',textAlign:TextAlign.right,style:const TextStyle(color:_navy))),
          ]); })),
      ]),
    );
  }
  Widget _bars(FactoryDashboardData? d,int anim) {
    if(d==null||d.completion.isEmpty)return SizedBox(height:190,child:_empty());
    return SizedBox(height:190,child:SfCartesianChart(
      margin:const EdgeInsets.all(4),
      tooltipBehavior:TooltipBehavior(enable:true),
      primaryXAxis:const CategoryAxis(majorGridLines:MajorGridLines(width:0)),
      primaryYAxis:const NumericAxis(minimum:0),
      series:<CartesianSeries<FactoryTrend,String>>[
        ColumnSeries<FactoryTrend,String>(dataSource:d.completion,xValueMapper:(x,_)=>x.label,yValueMapper:(x,_)=>x.completed,
          borderRadius:const BorderRadius.vertical(top:Radius.circular(6)),color:_blue,animationDuration:anim.toDouble(),
          dataLabelSettings:const DataLabelSettings(isVisible:true)),
      ],
    ));
  }
}

class _Slice {
  const _Slice(this.label,this.count,this.color);
  final String label; final int count; final Color color;
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title,required this.icon,required this.child,this.fill=false});
  final bool fill;
  final String title; final IconData icon; final Widget child;
  @override
  Widget build(BuildContext context)=>Container(
    padding:EdgeInsets.all(fill?10:15),
    decoration:BoxDecoration(
      gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Colors.white,Color(0xFFE9F2FF)]),
      borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white,width:1.4),
      boxShadow:const [BoxShadow(color:Color(0x29235389),blurRadius:15,offset:Offset(0,8)),BoxShadow(color:Color(0x66FFFFFF),blurRadius:3,offset:Offset(-2,-2))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:_blue,size:fill?18:22),const SizedBox(width:8),
        Expanded(child:Text(title,maxLines:2,style:TextStyle(fontSize:fill?14:16,color:_navy,fontWeight:FontWeight.w800)))]),
      SizedBox(height:fill?5:12),
      if(fill) Expanded(child:child) else child,
    ]),
  );
}

class _Kpi extends StatefulWidget {
  const _Kpi({required this.width,required this.height,required this.label,required this.value,required this.total,
    required this.color,required this.icon,required this.animationMs});
  final double width,height; final String label; final int? value,total;
  final Color color; final IconData icon; final int animationMs;
  @override State<_Kpi> createState()=>_KpiState();
}
class _KpiState extends State<_Kpi> {
  bool _hover = false;
  @override Widget build(BuildContext context) {
    final c=widget.color;
    final duration=Duration(milliseconds:widget.animationMs==0?0:220);
    return MouseRegion(onEnter:(_)=>setState(()=>_hover=true),onExit:(_)=>setState(()=>_hover=false),
      child:AnimatedContainer(duration:duration,width:widget.width,height:widget.height,
        transform:Matrix4.translationValues(0,_hover&&widget.animationMs>0?-4.0:0.0,0),
        padding:EdgeInsets.all(widget.height<100?10:16),
        decoration:BoxDecoration(
          gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
            colors:[Color.lerp(c,Colors.white,.20)!,c,Color.lerp(c,Colors.black,.17)!]),
          borderRadius:BorderRadius.circular(18),
          border:Border.all(color:Colors.white.withOpacity(_hover ? .78 : .3),width:1.3),
          boxShadow:[BoxShadow(color:c.withOpacity(_hover ? .52 : .28),blurRadius:_hover?22:12,offset:const Offset(0,8)),
            const BoxShadow(color:Color(0x22FFFFFF),blurRadius:2,offset:Offset(-1,-2))]),
        child:Row(children:[
          Container(width:widget.height<100?42:49,height:widget.height<100?42:49,decoration:BoxDecoration(
            gradient:LinearGradient(colors:[Color.lerp(c,Colors.white,.34)!,c],begin:Alignment.topLeft,end:Alignment.bottomRight),
            borderRadius:BorderRadius.circular(15),boxShadow:const [BoxShadow(color:Color(0x33000000),blurRadius:7,offset:Offset(0,4))]),
            child:Icon(widget.icon,color:Colors.white,size:28)),
          const SizedBox(width:12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Fit label and counter together within the card's real
                // inner height, including padding, border and text scaling.
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
            Text(widget.label,maxLines:2,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700,fontSize:14)),
            SizedBox(height:widget.height<100?2:5),
            FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,child:Row(children:[
              if(widget.value==null)const Text('—',style:TextStyle(fontSize:30,color:Colors.white,fontWeight:FontWeight.w900))
              else TweenAnimationBuilder<double>(key:ValueKey(widget.value),tween:Tween(begin:0,end:widget.value!.toDouble()),
                duration:Duration(milliseconds:widget.animationMs),curve:Curves.easeOutCubic,
                builder:(context,value,_)=>Text(_number.format(value.round()),style:TextStyle(fontSize:widget.height<100?27:32,color:Colors.white,fontWeight:FontWeight.w900))),
              if(widget.total!=null&&widget.total!>0&&widget.value!=null)...[
                const SizedBox(width:8),Container(padding:const EdgeInsets.symmetric(horizontal:7,vertical:4),
                  decoration:BoxDecoration(color:Colors.white.withOpacity(.20),borderRadius:BorderRadius.circular(20)),
                  child:Text('${(widget.value!*100/widget.total!).toStringAsFixed(1)}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w700,fontSize:12))),
              ],
            ])),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
