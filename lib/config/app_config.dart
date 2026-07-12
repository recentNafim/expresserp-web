// abstract class AppConfig {
//   final String baseUrl;
//
//   AppConfig({
//     required this.baseUrl,
//   });
// }
//
// class AppConfigImpl extends AppConfig {
//   AppConfigImpl._({
//     required super.baseUrl,
//   });
//
//   // Create a singleton
//   static final AppConfigImpl _instance = AppConfigImpl._(
//     baseUrl: '',
//   );
//   static AppConfigImpl get instance => _instance;
// }
//
// class AppConfigImplPran extends AppConfig {
//   AppConfigImplPran._({
//     required super.baseUrl,
//   });
//
//   // Create a singleton
//   static final AppConfigImplPran _instance = AppConfigImplPran._(
//     baseUrl: 'https://bpro.prangroup.com:8022',
//   );
//   static AppConfigImplPran get instance => _instance;
// }
//
// class AppConfigImplRfl extends AppConfig {
//   AppConfigImplRfl._({
//     required super.baseUrl,
//   });
//
//   // Create a singleton
//   static final AppConfigImplRfl _instance = AppConfigImplRfl._(
//     baseUrl: 'https://ego.rflgroupbd.com:8077',
//   );
//   static AppConfigImplRfl get instance => _instance;
// }







abstract class AppConfig {
  String get baseUrl;
}

/// Main dynamic AppConfig
///
/// API থেকে পাওয়া selected company-এর base URL
/// runtime-এ এখানে set হবে।
class AppConfigImpl implements AppConfig {
  AppConfigImpl._();

  static final AppConfigImpl _instance = AppConfigImpl._();

  static AppConfigImpl get instance => _instance;

  String _baseUrl = '';

  @override
  String get baseUrl => _baseUrl;

  bool get hasBaseUrl => _baseUrl.trim().isNotEmpty;

  void setBaseUrl(String baseUrl) {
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

    _baseUrl = normalizedBaseUrl;
  }

  void clearBaseUrl() {
    _baseUrl = '';
  }

  static String _normalizeBaseUrl(String baseUrl) {
    String normalizedBaseUrl = baseUrl.trim();

    while (normalizedBaseUrl.endsWith('/')) {
      normalizedBaseUrl = normalizedBaseUrl.substring(
        0,
        normalizedBaseUrl.length - 1,
      );
    }

    return normalizedBaseUrl;
  }
}

/// Backward-compatible PRAN config
///
/// পুরোনো page-এ নিচের code থাকলেও কাজ করবে:
///
/// final _config = AppConfigImplPran.instance;
class AppConfigImplPran implements AppConfig {
  AppConfigImplPran._();

  static final AppConfigImplPran _instance =
  AppConfigImplPran._();

  static AppConfigImplPran get instance => _instance;

  static const String _defaultPranBaseUrl =
      'https://bpro.prangroup.com:8022';

  @override
  String get baseUrl {
    final String dynamicBaseUrl =
        AppConfigImpl.instance.baseUrl;

    /*
     * Dynamic URL আগে set করা থাকলে সেটিই ব্যবহার করবে।
     * না থাকলে পুরোনো PRAN URL fallback হিসেবে ব্যবহার করবে।
     */
    if (dynamicBaseUrl.trim().isNotEmpty) {
      return dynamicBaseUrl;
    }

    return _defaultPranBaseUrl;
  }

  void setBaseUrl(String baseUrl) {
    AppConfigImpl.instance.setBaseUrl(baseUrl);
  }

  void clearBaseUrl() {
    AppConfigImpl.instance.clearBaseUrl();
  }
}

/// Backward-compatible RFL config
///
/// পুরোনো page-এ নিচের code থাকলেও কাজ করবে:
///
/// final _config = AppConfigImplRfl.instance;
class AppConfigImplRfl implements AppConfig {
  AppConfigImplRfl._();

  static final AppConfigImplRfl _instance =
  AppConfigImplRfl._();

  static AppConfigImplRfl get instance => _instance;

  static const String _defaultRflBaseUrl =
      'https://ego.rflgroupbd.com:8077';

  @override
  String get baseUrl {
    final String dynamicBaseUrl =
        AppConfigImpl.instance.baseUrl;

    /*
     * Selected company-এর dynamic URL set থাকলে
     * সেটিই ব্যবহার করবে।
     *
     * URL set না থাকলে পুরোনো RFL URL fallback হবে।
     */
    if (dynamicBaseUrl.trim().isNotEmpty) {
      return dynamicBaseUrl;
    }

    return _defaultRflBaseUrl;
  }

  void setBaseUrl(String baseUrl) {
    AppConfigImpl.instance.setBaseUrl(baseUrl);
  }

  void clearBaseUrl() {
    AppConfigImpl.instance.clearBaseUrl();
  }
}