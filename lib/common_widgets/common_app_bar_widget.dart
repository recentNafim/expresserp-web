// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
//   const CommonAppBar({super.key, required this.appBartitle});
//   final String appBartitle;
//
//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       centerTitle: true,
//       // elevation: 4,
//       // shadowColor: Colors.grey,
//       surfaceTintColor: Colors.transparent,
//       title: Text(
//         appBartitle,
//         textAlign: TextAlign.center,
//         maxLines: 2,
//         style: textTheme.titleMedium!.copyWith(
//           color: appTheme.tertiary,
//           fontWeight: FontWeight.w700,
//         ),
//       ),
//       leadingWidth: 100,
//       toolbarHeight: 70,
//       leading: GestureDetector(
//         onTap: () {
//           context.pop();
//         },
//         child: Container(
//           decoration: BoxDecoration(
//             color: appTheme.tertiary,
//             borderRadius: const BorderRadius.only(
//               topRight: Radius.circular(40.0),
//               bottomRight: Radius.circular(40.0),
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 height: 25,
//                 width: 25,
//                 decoration: BoxDecoration(
//                   color: appTheme.tertiary,
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//                 child: Center(
//                   child: Icon(
//                     size: 15,
//                     Icons.arrow_back_ios_new_rounded,
//                     color: appTheme.white,
//                   ),
//                 ),
//               ),
//               Transform.rotate(
//                 angle: -3.14159 /
//                     2, // Angle in radians (e.g., -π/4 for 45 degrees counterclockwise)
//                 child: const Text(
//                   'Back',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 12, // You can set the font size here
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       backgroundColor: appTheme.white,
//     );
//   }
//
//   @override
//   Size get preferredSize => const Size.fromHeight(50.0);
// }










import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar({
    super.key,
    required this.appBartitle,
    this.height = 105,
  });

  final String appBartitle;
  final double height;

  static const Color _primary = Color(0xFF1D4ED8);
  static const Color _secondary = Color(0xFF0EA5E9);

  static const LinearGradient _headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      _primary,
      _secondary,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).viewPadding.top;
    final double totalHeight = statusBarHeight + height;

    final TextStyle titleStyle =
        Theme.of(context).textTheme.headlineSmall ??
            Theme.of(context).textTheme.titleLarge ??
            textTheme.titleMedium ??
            const TextStyle();

    return SizedBox(
      height: totalHeight,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: _CommonAppBarWaveClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: _headerGradient,
                ),
              ),
            ),
          ),
          Positioned(
            top: statusBarHeight + 4,
            left: 8,
            right: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () {
                    context.pop();
                  },
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      appBartitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(height);
}

class _CommonAppBarWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height * 0.82);

    path.cubicTo(
      size.width * 0.25,
      size.height * 0.68,
      size.width * 0.55,
      size.height * 0.92,
      size.width,
      size.height * 0.72,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant _CommonAppBarWaveClipper oldClipper) {
    return false;
  }
}
