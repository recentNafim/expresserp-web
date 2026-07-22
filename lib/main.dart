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
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//
//   await FirebaseNotificationHelper.initialize(
//     config: const NotificationHelperConfig(
//       debug: true,
//       channelId: 'high_importance_channel',
//       channelName: 'High Importance Notifications',
//       channelDescription: 'Used for important ExpressERP notifications.',
//       cloudFunctionName: 'sendNotification',
//       cloudFunctionRegion: 'us-central1',
//       requestPermissionOnInit: true,
//       enableForegroundLocalNotification: true,
//       handleInitialMessage: true,
//       emitInitialToken: true,
//     ),
//     onNotificationTap: (payload) {
//       debugPrint('Notification tapped payload: $payload');
//
//       // Example route:
//       // final screen = payload['screen'];
//       // if (screen == 'home') {
//       //   AppNavigation.router.go('/');
//       // }
//     },
//     onTokenChanged: (token) {
//       debugPrint('FCM Token Changed: $token');
//
//       // ekhane token ta tomar server/db te save korba
//       // Example:
//       // saveFcmTokenToServer(token);
//     },
//   );
//
//   final token = await FirebaseNotificationHelper.getToken();
//   debugPrint('+++++++++++++++++++FCM Token: $token');
//
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//   ]);
//
//   await DIContainer.configureLocalServices();
//   await Hive.initFlutter();
//
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => UserMenuBloc(getService())),
//         BlocProvider(create: (context) => LoggedUserInfoCubit(getService())),
//         BlocProvider(create: (context) => UserOrgBloc(getService())),
//       ],
//       child: MaterialApp.router(
//         title: 'ExpressERP',
//         debugShowCheckedModeBanner: false,
//         theme: AppTheme.lightTheme,
//         darkTheme: AppTheme.lightTheme,
//         themeMode: ThemeMode.system,
//         routerConfig: AppNavigation.router,
//       ),
//     );
//   }
// }




import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_notification_helper/firebase_notification_helper.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await DIContainer.configureLocalServices();
  await Hive.initFlutter();

  // App আগে চালু হবে
  runApp(const MyApp());

  // Firebase fail করলেও app বন্ধ হবে না
  unawaited(_initializeFirebaseNotification());
}

Future<void> _initializeFirebaseNotification() async {
  try {
    // Firebase আগে initialize হবে
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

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
      onNotificationTap: (payload) {
        debugPrint('Notification tapped payload: $payload');

        // Example:
        // final screen = payload['screen'];
        // if (screen == 'home') {
        //   AppNavigation.router.go('/');
        // }
      },
      onTokenChanged: (token) {
        debugPrint('FCM Token Changed: $token');

        // Token server/database-এ save করতে পারবেন
        // saveFcmTokenToServer(token);
      },
    );

    // Token retrieval আলাদাভাবে safe try-catch-এর মধ্যে
    try {
      final token = await FirebaseNotificationHelper.getToken();
      debugPrint('+++++++++++++++++++ FCM Token: $token');
    } catch (error, stackTrace) {
      debugPrint('FCM token পাওয়া যায়নি: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    debugPrint('Firebase notification initialized successfully');
  } catch (error, stackTrace) {
    debugPrint('Firebase notification initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);

    // এখানে rethrow করা যাবে না।
    // তাহলে Firebase fail করলেও app চলবে।
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => UserMenuBloc(getService()),
        ),
        BlocProvider(
          create: (context) => LoggedUserInfoCubit(getService()),
        ),
        BlocProvider(
          create: (context) => UserOrgBloc(getService()),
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
