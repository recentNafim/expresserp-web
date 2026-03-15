//
//
// import 'dart:math' as math;
// import 'package:flutter/material.dart';
//
// import '../../../core/theme/app_theme.dart';
//
// class OpmDashSmWidget extends StatelessWidget {
//   const OpmDashSmWidget({
//     super.key,
//     required this.data,
//     required this.lable,
//     this.onTap,
//     this.height = 240,
//   });
//
//   final Map<String, dynamic> data;
//   final String lable;
//   final void Function()? onTap;
//   final double height;
//
//   double _toDouble(dynamic v) {
//     if (v == null) return 0.0;
//     if (v is num) return v.toDouble();
//     if (v is String) {
//       final cleaned = v.replaceAll('%', '').trim();
//       return double.tryParse(cleaned) ?? 0.0;
//     }
//     return 0.0;
//   }
//
//   bool _isMutedKey(String key) {
//     final k = key.trim().toLowerCase();
//     return k == 'made(%)'.toLowerCase() || k == 'due(%)'.toLowerCase();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final made = _toDouble(data['Made(%)']);
//     final due = _toDouble(data['Due(%)']);
//     final showChart = (made + due) > 0.0;
//
//     // ✅ filter out Made(%) and Due(%) rows from list
//     final filteredEntries =
//     data.entries.where((e) => !_isMutedKey(e.key)).toList();
//
//     return SizedBox(
//       height: height,
//       child: Material(
//         borderRadius: BorderRadius.circular(8),
//         elevation: 15,
//         clipBehavior: Clip.antiAlias,
//         child: GestureDetector(
//           onTap: onTap,
//           child: Container(
//             padding: const EdgeInsets.all(5),
//             decoration: BoxDecoration(
//               color: appTheme.primary.withOpacity(0.3),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: appTheme.white,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Column(
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.symmetric(vertical: 6),
//                     decoration: BoxDecoration(color: appTheme.primary),
//                     child: Center(
//                       child: Text(
//                         lable,
//                         style: textTheme.bodyMedium!.copyWith(
//                           color: appTheme.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   Expanded(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 5),
//                       child: SingleChildScrollView(
//                         physics: const BouncingScrollPhysics(),
//                         child: Column(
//                           children: [
//                             ...List.generate(
//                               filteredEntries.length,
//                                   (index) {
//                                 final entry = filteredEntries[index];
//                                 return Padding(
//                                   padding:
//                                   const EdgeInsets.symmetric(vertical: 2),
//                                   child: Row(
//                                     children: [
//                                       Expanded(
//                                         child: Text(
//                                           entry.key,
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: textTheme.bodySmall!.copyWith(
//                                             fontSize: 13,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(width: 8),
//                                       Text(
//                                         entry.value.toString(),
//                                         style: textTheme.bodySmall!.copyWith(
//                                           fontSize: 13,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               },
//                             ),
//
//                             if (showChart) ...[
//                               const SizedBox(height: 10),
//                               MadeDuePieChart(
//                                 made: made,
//                                 due: due,
//                                 madeColor: Colors.green,
//                                 dueColor: Colors.amber,
//                               ),
//                               const SizedBox(height: 8),
//                             ],
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class MadeDuePieChart extends StatelessWidget {
//   const MadeDuePieChart({
//     super.key,
//     required this.made,
//     required this.due,
//     required this.madeColor,
//     required this.dueColor,
//   });
//
//   final double made;
//   final double due;
//   final Color madeColor;
//   final Color dueColor;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         SizedBox(
//           width: 60,
//           height: 60,
//           child: CustomPaint(
//             painter: _PiePainter(
//               made: made,
//               due: due,
//               madeColor: madeColor,
//               dueColor: dueColor,
//             ),
//             child: const SizedBox.expand(),
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: const [
//               _LegendRow(color: Colors.green, text: "Made"),
//               SizedBox(height: 6),
//               _LegendRow(color: Colors.amber, text: "Due"),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _LegendRow extends StatelessWidget {
//   const _LegendRow({required this.color, required this.text});
//
//   final Color color;
//   final String text;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Container(
//           width: 10,
//           height: 10,
//           decoration: BoxDecoration(color: color, shape: BoxShape.circle),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             text,
//             style: textTheme.bodySmall!.copyWith(
//               fontSize: 13,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _PiePainter extends CustomPainter {
//   _PiePainter({
//     required this.made,
//     required this.due,
//     required this.madeColor,
//     required this.dueColor,
//   });
//
//   final double made;
//   final double due;
//   final Color madeColor;
//   final Color dueColor;
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final total = made + due;
//     if (total <= 0) return;
//
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = math.min(size.width, size.height) / 2;
//
//     final strokeWidth = radius * 0.35;
//     final rect =
//     Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);
//
//     final madeSweep = (made / total) * math.pi * 2;
//     final dueSweep = (due / total) * math.pi * 2;
//
//     final paint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth
//       ..strokeCap = StrokeCap.butt;
//
//     double start = -math.pi / 2;
//
//     paint.color = madeColor;
//     canvas.drawArc(rect, start, madeSweep, false, paint);
//
//     start += madeSweep;
//     paint.color = dueColor;
//     canvas.drawArc(rect, start, dueSweep, false, paint);
//
//
//
//
//
//     // ✅ Center text: Made(%)
//     final tp = TextPainter(
//       text: TextSpan(
//         text: "${made.toStringAsFixed(0)}%", // ✅ Made(%) in middle
//         style: textTheme.bodySmall?.copyWith(
//           fontWeight: FontWeight.w900,
//           fontSize: 12,
//           color: Colors.black87,
//         ),
//       ),
//       textAlign: TextAlign.center,
//       textDirection: TextDirection.ltr,
//     )..layout();
//
//     tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
//
//
//
//
//
//     // (do nothing)
//   }
//
//   @override
//   bool shouldRepaint(covariant _PiePainter oldDelegate) {
//     return oldDelegate.made != made ||
//         oldDelegate.due != due ||
//         oldDelegate.madeColor != madeColor ||
//         oldDelegate.dueColor != dueColor;
//   }
// }
//



















import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class OpmDashSmWidget extends StatelessWidget {
  const OpmDashSmWidget({
    super.key,
    required this.data,
    required this.lable,
    this.onTap,
    this.height = 240,
  });

  final Map<String, dynamic> data;
  final String lable;
  final void Function()? onTap;
  final double height;

  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    if (v is String) {
      final cleaned = v.replaceAll('%', '').replaceAll(',', '').trim();
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }

  bool _isPercentKey(String key) {
    final k = key.trim().toLowerCase();
    return k == 'made(%)'.toLowerCase() ||
        k == 'due(%)'.toLowerCase() ||
        k == 'complete %'.toLowerCase() ||
        k == 'pending %'.toLowerCase() ||
        k == 'task_com_p'.toLowerCase() ||
        k == 'task_pending_p'.toLowerCase();
  }

  String _formatValue(dynamic value) {
    if (value == null) return "0";

    if (value is int) {
      return _commaFormat(value.toString());
    }

    if (value is double) {
      if (value == value.roundToDouble()) {
        return _commaFormat(value.toInt().toString());
      }
      return value.toStringAsFixed(2);
    }

    if (value is num) {
      final d = value.toDouble();
      if (d == d.roundToDouble()) {
        return _commaFormat(d.toInt().toString());
      }
      return d.toStringAsFixed(2);
    }

    final str = value.toString();
    final numeric = num.tryParse(str.replaceAll(',', ''));
    if (numeric != null) {
      if (numeric is int || numeric == numeric.roundToDouble()) {
        return _commaFormat(numeric.toInt().toString());
      }
      return numeric.toStringAsFixed(2);
    }

    return str;
  }

  String _commaFormat(String value) {
    final isNegative = value.startsWith('-');
    final pure = isNegative ? value.substring(1) : value;

    final chars = pure.split('').reversed.toList();
    final buffer = StringBuffer();

    for (int i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(chars[i]);
    }

    final result = buffer.toString().split('').reversed.join();
    return isNegative ? '-$result' : result;
  }

  double _getMadeValue() {
    return _toDouble(
      data['Made(%)'] ??
          data['Complete %'] ??
          data['Task_Com_p'] ??
          data['Made %'],
    );
  }

  double _getDueValue() {
    return _toDouble(
      data['Due(%)'] ??
          data['Pending %'] ??
          data['Task_Pending_P'] ??
          data['Due %'],
    );
  }

  @override
  Widget build(BuildContext context) {
    final made = _getMadeValue();
    final due = _getDueValue();
    final showChart = (made + due) > 0.0;

    final filteredEntries =
    data.entries.where((e) => !_isPercentKey(e.key)).toList();

    return SizedBox(
      height: height,
      child: Material(
        borderRadius: BorderRadius.circular(8),
        elevation: 15,
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: appTheme.primary.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: appTheme.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(color: appTheme.primary),
                    child: Center(
                      child: Text(
                        lable,
                        style: textTheme.bodyMedium!.copyWith(
                          color: appTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            ...List.generate(
                              filteredEntries.length,
                                  (index) {
                                final entry = filteredEntries[index];
                                return Padding(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          entry.key,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall!.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _formatValue(entry.value),
                                        style: textTheme.bodySmall!.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            if (showChart) ...[
                              const SizedBox(height: 10),
                              MadeDuePieChart(
                                made: made,
                                due: due,
                                madeColor: Colors.green,
                                dueColor: Colors.amber,
                                centerText: "${made.toStringAsFixed(0)}%",
                                madeText:
                                lable == "Task Status" ? "Complete" : "Made",
                                dueText:
                                lable == "Task Status" ? "Pending" : "Due",
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MadeDuePieChart extends StatelessWidget {
  const MadeDuePieChart({
    super.key,
    required this.made,
    required this.due,
    required this.madeColor,
    required this.dueColor,
    required this.centerText,
    required this.madeText,
    required this.dueText,
  });

  final double made;
  final double due;
  final Color madeColor;
  final Color dueColor;
  final String centerText;
  final String madeText;
  final String dueText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CustomPaint(
            painter: _PiePainter(
              made: made,
              due: due,
              madeColor: madeColor,
              dueColor: dueColor,
              centerText: centerText,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LegendRow(color: Colors.green, text: madeText),
              const SizedBox(height: 6),
              _LegendRow(color: Colors.amber, text: dueText),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodySmall!.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter({
    required this.made,
    required this.due,
    required this.madeColor,
    required this.dueColor,
    required this.centerText,
  });

  final double made;
  final double due;
  final Color madeColor;
  final Color dueColor;
  final String centerText;

  @override
  void paint(Canvas canvas, Size size) {
    final total = made + due;
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    final strokeWidth = radius * 0.35;
    final rect =
    Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    final madeSweep = (made / total) * math.pi * 2;
    final dueSweep = (due / total) * math.pi * 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    double start = -math.pi / 2;

    paint.color = madeColor;
    canvas.drawArc(rect, start, madeSweep, false, paint);

    start += madeSweep;
    paint.color = dueColor;
    canvas.drawArc(rect, start, dueSweep, false, paint);

    final tp = TextPainter(
      text: TextSpan(
        text: centerText,
        style: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w900,
          fontSize: 12,
          color: Colors.black87,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) {
    return oldDelegate.made != made ||
        oldDelegate.due != due ||
        oldDelegate.madeColor != madeColor ||
        oldDelegate.dueColor != dueColor ||
        oldDelegate.centerText != centerText;
  }
}




