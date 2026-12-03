// import 'package:get_it/get_it.dart';
// import 'package:pran_rfl_erp/app_data/api_service/http_service.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository_impl.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_database_service.dart';
// import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
// import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo_impl.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:sqflite/sqflite.dart';
//
// GetIt getIt = GetIt.instance;
//
// T getService<T extends Object>() {
//   return getIt<T>();
// }
//
// abstract class DIContainer {
//   static Future<void> configureRemoteServices({String env = ""}) async {
//     switch (env) {
//       case 'PRAN':
//         getIt.registerSingleton<AppConfig>(AppConfigImplPran.instance);
//         break;
//       case 'RFL':
//         getIt.registerSingleton<AppConfig>(AppConfigImplRfl.instance);
//         break;
//       default:
//         getIt.registerSingleton<AppConfig>(AppConfigImpl.instance);
//         break;
//     }
//
//     getIt.registerLazySingleton<HttpService>(
//       () => HttpService(appConfig: getIt<AppConfig>()),
//     );
//
//     getIt.registerLazySingleton<DataRepo>(
//       () => DataRepoImpl(
//         localDataRepository: getIt<LocalDataRepository>(),
//         httpService: getIt<HttpService>(),
//       ),
//     );
//   }
//
//   static Future<void> configureLocalServices() async {
//     getIt.registerLazySingleton<LocalDatabase>(
//       () => LocalDatabase.instance,
//     );
//
//     Database localdatabase = await getIt<LocalDatabase>().database;
//     getIt.registerLazySingleton<LocalDataRepository>(
//       () => LocalDataRepositoryImpl(localDatabase: localdatabase),
//     );
//   }
//
//   static void dispose() {
//     getIt.reset();
//   }
// }



import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:pran_rfl_erp/app_data/api_service/http_service.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository_impl.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_database_service.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo_impl.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:sqflite/sqflite.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/web_session_repository.dart';

final GetIt getIt = GetIt.instance;

T getService<T extends Object>() {
  return getIt<T>();
}

abstract class DIContainer {
  /// API থেকে পাওয়া dynamic base URL দিয়ে
  /// remote services configure করবে।
  static Future<void> configureRemoteServices({
    required String baseUrl,
  }) async {
    final String normalizedBaseUrl = _normalizeBaseUrl(baseUrl);

    if (normalizedBaseUrl.isEmpty) {
      throw ArgumentError(
        'Base URL cannot be empty.',
      );
    }

    final Uri? uri = Uri.tryParse(normalizedBaseUrl);

    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw ArgumentError(
        'Invalid base URL: $baseUrl',
      );
    }

    /*
     * নতুন company select করলে পুরোনো remote services
     * unregister করতে হবে।
     *
     * Dependency order-এর উল্টোভাবে unregister করা হয়েছে:
     * DataRepo -> HttpService -> AppConfig
     */

    if (getIt.isRegistered<DataRepo>()) {
      await getIt.unregister<DataRepo>();
    }

    if (getIt.isRegistered<HttpService>()) {
      await getIt.unregister<HttpService>();
    }

    if (getIt.isRegistered<AppConfig>()) {
      await getIt.unregister<AppConfig>();
    }

    /*
     * Singleton AppConfig-এর ভিতরে নতুন dynamic URL set হবে।
     */
    final AppConfigImpl appConfig = AppConfigImpl.instance;

    appConfig.setBaseUrl(normalizedBaseUrl);

    getIt.registerSingleton<AppConfig>(
      appConfig,
    );

    getIt.registerLazySingleton<HttpService>(
          () => HttpService(
        appConfig: getIt<AppConfig>(),
      ),
    );

    getIt.registerLazySingleton<DataRepo>(
          () {
        if (!getIt.isRegistered<LocalDataRepository>()) {
          throw StateError(
            'LocalDataRepository is not configured. '
                'Call DIContainer.configureLocalServices() first.',
          );
        }

        return DataRepoImpl(
          localDataRepository: getIt<LocalDataRepository>(),
          httpService: getIt<HttpService>(),
        );
      },
    );
  }

  static Future<void> configureLocalServices() async {
    if (kIsWeb) {
      if (!getIt.isRegistered<LocalDataRepository>()) {
        getIt.registerSingleton<LocalDataRepository>(WebSessionRepository());
      }
      return;
    }

    /*
     * configureLocalServices একাধিকবার call হলেও
     * duplicate registration হবে না।
     */

    if (!getIt.isRegistered<LocalDatabase>()) {
      getIt.registerLazySingleton<LocalDatabase>(
            () => LocalDatabase.instance,
      );
    }

    if (!getIt.isRegistered<LocalDataRepository>()) {
      final Database localDatabase =
      await getIt<LocalDatabase>().database;

      getIt.registerLazySingleton<LocalDataRepository>(
            () => LocalDataRepositoryImpl(
          localDatabase: localDatabase,
        ),
      );
    }
  }

  static String _normalizeBaseUrl(String baseUrl) {
    String normalizedUrl = baseUrl.trim();

    while (normalizedUrl.endsWith('/')) {
      normalizedUrl = normalizedUrl.substring(
        0,
        normalizedUrl.length - 1,
      );
    }

    return normalizedUrl;
  }

  static Future<void> disposeRemoteServices() async {
    if (getIt.isRegistered<DataRepo>()) {
      await getIt.unregister<DataRepo>();
    }

    if (getIt.isRegistered<HttpService>()) {
      await getIt.unregister<HttpService>();
    }

    if (getIt.isRegistered<AppConfig>()) {
      await getIt.unregister<AppConfig>();
    }
  }

  static Future<void> dispose() async {
    await getIt.reset();
  }
}
