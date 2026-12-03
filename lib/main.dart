
import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_notification_helper/firebase_notification_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/adapters.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/core/route/router.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';

import 'firebase_options.dart';

/// ===============================================================
/// SSL Certificate Temporary Fix
/// ===============================================================
///
/// Server-এর SSL certificate chain ঠিক না থাকায় Flutter-এ
/// CERTIFICATE_VERIFY_FAILED আসছে.
///
/// এখানে শুধুমাত্র আমাদের নির্দিষ্ট ERP server-গুলোর
/// invalid/unverified certificate allow করা হচ্ছে.
///
/// IMPORTANT:
/// Server-এর SSL certificate/full chain ঠিক হয়ে গেলে
/// এই HttpOverrides remove করে দেওয়া উচিত.
///
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);

    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) {
      debugPrint('==============================================');
      debugPrint('SSL Certificate verification failed');
      debugPrint('Host: $host');
      debugPrint('Port: $port');
      debugPrint('Subject: ${cert.subject}');
      debugPrint('Issuer: ${cert.issuer}');
      debugPrint('==============================================');

      /// শুধু আমাদের known ERP servers allow করবো
      final allowedHosts = <String>{
        'e102.ideolive.com',
        'e501.sihirbox.com',
        'e502.sihirbox.com',
        'ego.rflgroupbd.com',
        'bpro.prangroup.com',
      };

      if (allowedHosts.contains(host)) {
        debugPrint('SSL certificate temporarily accepted for: $host');
        return true;
      }

      /// অন্য কোনো invalid certificate accept হবে না
      debugPrint('SSL certificate rejected for: $host');
      return false;
    };

    return client;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // Let Flutter display the standard text-selection toolbar (including
    // Paste) for editable TextField/TextFormField widgets throughout the web
    // app. Keep the built-in Ctrl/Cmd+V shortcuts, input formatters and
    // read-only/disabled state; never read the clipboard automatically.
    try {
      await BrowserContextMenu.disableContextMenu();
    } catch (error) {
      // Clipboard/context-menu support must not prevent ERP startup.
      debugPrint('Web text context menu setup failed: $error');
    }

    try {
      await Hive.initFlutter();
      await DIContainer.configureLocalServices();
      runApp(const MyApp());
    } catch (error, stackTrace) {
      debugPrint('Web startup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      runApp(const _WebStartupError());
    }
    return;
  }


  // =============================================================
  // SSL FIX
  // API client/service initialize হওয়ার আগেই দিতে হবে
  // =============================================================
  HttpOverrides.global = MyHttpOverrides();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  /// Local services configure
  await DIContainer.configureLocalServices();

  /// Hive initialize
  await Hive.initFlutter();

  // =============================================================
  // App আগে চালু হবে
  // =============================================================
  runApp(const MyApp());

  // =============================================================
  // Firebase fail করলেও app বন্ধ হবে না
  // =============================================================
  unawaited(_initializeFirebaseNotification());
}

Future<void> _initializeFirebaseNotification() async {
  try {
    // ===========================================================
    // Firebase আগে initialize হবে
    // ===========================================================
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    // ===========================================================
    // Firebase Notification Helper
    // ===========================================================
    await FirebaseNotificationHelper.initialize(
      config: const NotificationHelperConfig(
        debug: true,
        channelId: 'high_importance_channel',
        channelName: 'High Importance Notifications',
        channelDescription:
        'Used for important ExpressERP notifications.',
        cloudFunctionName: 'sendNotification',
        cloudFunctionRegion: 'us-central1',
        requestPermissionOnInit: true,
        enableForegroundLocalNotification: true,
        handleInitialMessage: true,
        emitInitialToken: true,
      ),

      // =========================================================
      // Notification click
      // =========================================================
      onNotificationTap: (payload) {
        debugPrint('Notification tapped payload: $payload');

        // Example:
        //
        // final screen = payload['screen'];
        //
        // if (screen == 'home') {
        //   AppNavigation.router.go('/');
        // }
      },

      // =========================================================
      // FCM Token Change
      // =========================================================
      onTokenChanged: (token) {
        debugPrint('FCM Token Changed: $token');

        // Token server/database-এ save করতে পারবেন
        //
        // saveFcmTokenToServer(token);
      },
    );

    // ===========================================================
    // Token retrieval
    // ===========================================================
    try {
      final token = await FirebaseNotificationHelper.getToken();

      debugPrint(
        '+++++++++++++++++++ FCM Token: $token',
      );
    } catch (error, stackTrace) {
      debugPrint(
        'FCM token পাওয়া যায়নি: $error',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );
    }

    debugPrint(
      'Firebase notification initialized successfully',
    );
  } catch (error, stackTrace) {
    debugPrint(
      'Firebase notification initialization failed: $error',
    );

    debugPrintStack(
      stackTrace: stackTrace,
    );

    // এখানে rethrow করা যাবে না।
    // তাহলে Firebase fail করলেও app চলবে।
  }
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => UserMenuBloc(
            getService(),
          ),
        ),
        BlocProvider(
          create: (context) => LoggedUserInfoCubit(
            getService(),
          ),
        ),
        BlocProvider(
          create: (context) => UserOrgBloc(
            getService(),
          ),
        ),
      ],
      child: MaterialApp.router(
        title: 'ExpressERP',

        debugShowCheckedModeBanner: false,

        theme: AppTheme.lightTheme,

        darkTheme: AppTheme.lightTheme,

        themeMode: ThemeMode.system,

        routerConfig: AppNavigation.router,
      ),
    );
  }
}



// import 'dart:async';
// import 'dart:io';
//
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_notification_helper/firebase_notification_helper.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:hive_flutter/adapters.dart';
//
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/core/route/router.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_menu_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
//
// import 'firebase_options.dart';
//
// /// ===============================================================
// /// SSL Certificate Temporary Fix
// /// ===============================================================
// ///
// /// Server-এর SSL certificate chain ঠিক না থাকায় Flutter-এ
// /// CERTIFICATE_VERIFY_FAILED আসতে পারে.
// ///
// /// এখানে শুধুমাত্র নির্দিষ্ট ERP server-গুলোর
// /// invalid/unverified certificate allow করা হচ্ছে.
// ///
// /// IMPORTANT:
// /// Server-এর SSL certificate/full chain ঠিক হয়ে গেলে
// /// এই HttpOverrides remove করে দেওয়া উচিত.
// ///
// class MyHttpOverrides extends HttpOverrides {
//   @override
//   HttpClient createHttpClient(SecurityContext? context) {
//     final client = super.createHttpClient(context);
//
//     client.badCertificateCallback =
//         (X509Certificate cert, String host, int port) {
//       debugPrint('==============================================');
//       debugPrint('SSL Certificate verification failed');
//       debugPrint('Host: $host');
//       debugPrint('Port: $port');
//       debugPrint('Subject: ${cert.subject}');
//       debugPrint('Issuer: ${cert.issuer}');
//       debugPrint('==============================================');
//
//       /// শুধু known ERP servers allow করা হবে
//       final allowedHosts = <String>{
//         'e102.ideolive.com',
//         'e501.sihirbox.com',
//         'e502.sihirbox.com',
//         'ego.rflgroupbd.com',
//         'bpro.prangroup.com',
//       };
//
//       if (allowedHosts.contains(host)) {
//         debugPrint(
//           'SSL certificate temporarily accepted for: $host',
//         );
//
//         return true;
//       }
//
//       /// অন্য invalid certificate accept হবে না
//       debugPrint(
//         'SSL certificate rejected for: $host',
//       );
//
//       return false;
//     };
//
//     return client;
//   }
// }
//
// /// ===============================================================
// /// MAIN
// /// ===============================================================
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // =============================================================
//   // SSL FIX
//   // API service initialize হওয়ার আগেই দিতে হবে
//   // =============================================================
//   HttpOverrides.global = MyHttpOverrides();
//
//   // =============================================================
//   // DEVICE DETECTION + ORIENTATION
//   //
//   // Mobile  -> Portrait
//   // Tablet  -> Landscape
//   // =============================================================
//   await _setDeviceOrientation();
//
//   // =============================================================
//   // LOCAL SERVICES
//   // =============================================================
//   await DIContainer.configureLocalServices();
//
//   // =============================================================
//   // HIVE INITIALIZE
//   // =============================================================
//   await Hive.initFlutter();
//
//   // =============================================================
//   // RUN APP
//   // =============================================================
//   runApp(
//     const MyApp(),
//   );
//
//   // =============================================================
//   // FIREBASE NOTIFICATION
//   // Firebase fail করলেও app বন্ধ হবে না
//   // =============================================================
//   unawaited(
//     _initializeFirebaseNotification(),
//   );
// }
//
// /// ===============================================================
// /// DEVICE TYPE DETECTION + ORIENTATION
// /// ===============================================================
// ///
// /// shortestSide:
// ///
// /// < 600  => Mobile
// /// >= 600 => Tablet
// ///
// /// Mobile  -> Portrait
// /// Tablet  -> Landscape
// ///
// Future<void> _setDeviceOrientation() async {
//   try {
//     final view =
//         WidgetsBinding.instance.platformDispatcher.views.first;
//
//     final physicalSize = view.physicalSize;
//     final devicePixelRatio = view.devicePixelRatio;
//
//     // Logical device size
//     final logicalWidth =
//         physicalSize.width / devicePixelRatio;
//
//     final logicalHeight =
//         physicalSize.height / devicePixelRatio;
//
//     // Orientation যাই থাকুক,
//     // shortest side দিয়ে device category detect করা হবে
//     final shortestSide =
//     logicalWidth < logicalHeight
//         ? logicalWidth
//         : logicalHeight;
//
//     // Flutter responsive design-এ widely used tablet breakpoint
//     final bool isTablet = shortestSide >= 600;
//
//     debugPrint('');
//     debugPrint('==============================================');
//     debugPrint('DEVICE INFORMATION');
//     debugPrint('==============================================');
//     debugPrint('Physical Width  : ${physicalSize.width}');
//     debugPrint('Physical Height : ${physicalSize.height}');
//     debugPrint('Pixel Ratio     : $devicePixelRatio');
//     debugPrint('Logical Width   : $logicalWidth');
//     debugPrint('Logical Height  : $logicalHeight');
//     debugPrint('Shortest Side   : $shortestSide');
//
//     if (isTablet) {
//       // =========================================================
//       // TABLET / TAB
//       // FORCE LANDSCAPE
//       // =========================================================
//       debugPrint('Device Type     : TABLET');
//       debugPrint('Orientation     : LANDSCAPE');
//       debugPrint('==============================================');
//       debugPrint('');
//
//       await SystemChrome.setPreferredOrientations([
//         DeviceOrientation.landscapeLeft,
//         DeviceOrientation.landscapeRight,
//       ]);
//     } else {
//       // =========================================================
//       // MOBILE
//       // FORCE PORTRAIT
//       // =========================================================
//       debugPrint('Device Type     : MOBILE');
//       debugPrint('Orientation     : PORTRAIT');
//       debugPrint('==============================================');
//       debugPrint('');
//
//       await SystemChrome.setPreferredOrientations([
//         DeviceOrientation.portraitUp,
//       ]);
//     }
//   } catch (error, stackTrace) {
//     debugPrint(
//       'Device orientation setup failed: $error',
//     );
//
//     debugPrintStack(
//       stackTrace: stackTrace,
//     );
//
//     // Detection fail করলে safe fallback হিসেবে portrait
//     await SystemChrome.setPreferredOrientations([
//       DeviceOrientation.portraitUp,
//     ]);
//   }
// }
//
// /// ===============================================================
// /// FIREBASE NOTIFICATION INITIALIZE
// /// ===============================================================
// Future<void> _initializeFirebaseNotification() async {
//   try {
//     // ===========================================================
//     // FIREBASE INITIALIZE
//     // ===========================================================
//     if (Firebase.apps.isEmpty) {
//       await Firebase.initializeApp(
//         options: DefaultFirebaseOptions.currentPlatform,
//       );
//     }
//
//     // ===========================================================
//     // FIREBASE NOTIFICATION HELPER
//     // ===========================================================
//     await FirebaseNotificationHelper.initialize(
//       config: const NotificationHelperConfig(
//         debug: true,
//         channelId: 'high_importance_channel',
//         channelName: 'High Importance Notifications',
//         channelDescription:
//         'Used for important ExpressERP notifications.',
//         cloudFunctionName: 'sendNotification',
//         cloudFunctionRegion: 'us-central1',
//         requestPermissionOnInit: true,
//         enableForegroundLocalNotification: true,
//         handleInitialMessage: true,
//         emitInitialToken: true,
//       ),
//
//       // =========================================================
//       // NOTIFICATION CLICK
//       // =========================================================
//       onNotificationTap: (payload) {
//         debugPrint(
//           'Notification tapped payload: $payload',
//         );
//
//         // Example:
//         //
//         // final screen = payload['screen'];
//         //
//         // if (screen == 'home') {
//         //   AppNavigation.router.go('/');
//         // }
//       },
//
//       // =========================================================
//       // FCM TOKEN CHANGE
//       // =========================================================
//       onTokenChanged: (token) {
//         debugPrint(
//           'FCM Token Changed: $token',
//         );
//
//         // Token server/database-এ save করতে পারবেন
//         //
//         // saveFcmTokenToServer(token);
//       },
//     );
//
//     // ===========================================================
//     // TOKEN RETRIEVAL
//     // ===========================================================
//     try {
//       final token =
//       await FirebaseNotificationHelper.getToken();
//
//       debugPrint(
//         '+++++++++++++++++++ FCM Token: $token',
//       );
//     } catch (error, stackTrace) {
//       debugPrint(
//         'FCM token পাওয়া যায়নি: $error',
//       );
//
//       debugPrintStack(
//         stackTrace: stackTrace,
//       );
//     }
//
//     debugPrint(
//       'Firebase notification initialized successfully',
//     );
//   } catch (error, stackTrace) {
//     debugPrint(
//       'Firebase notification initialization failed: $error',
//     );
//
//     debugPrintStack(
//       stackTrace: stackTrace,
//     );
//
//     // এখানে rethrow করা যাবে না।
//     // Firebase fail করলেও app চলবে।
//   }
// }
//
// /// ===============================================================
// /// APP
// /// ===============================================================
// class MyApp extends StatelessWidget {
//   const MyApp({
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => UserMenuBloc(
//             getService(),
//           ),
//         ),
//         BlocProvider(
//           create: (context) => LoggedUserInfoCubit(
//             getService(),
//           ),
//         ),
//         BlocProvider(
//           create: (context) => UserOrgBloc(
//             getService(),
//           ),
//         ),
//       ],
//       child: MaterialApp.router(
//         title: 'ExpressERP',
//
//         debugShowCheckedModeBanner: false,
//
//         theme: AppTheme.lightTheme,
//
//         darkTheme: AppTheme.lightTheme,
//
//         themeMode: ThemeMode.system,
//
//         routerConfig: AppNavigation.router,
//       ),
//     );
//   }
// }

class _WebStartupError extends StatelessWidget {
  const _WebStartupError();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Express ERP could not start. Reload the browser and check the developer console.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
