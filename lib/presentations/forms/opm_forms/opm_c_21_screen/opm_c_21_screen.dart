//
// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:path_provider/path_provider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:http/http.dart' as http;
// import 'package:llama_flutter_android/llama_flutter_android.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:speech_to_text/speech_recognition_result.dart';
// import 'package:speech_to_text/speech_to_text.dart';
//
// class OpmC21Screen extends StatelessWidget {
//   const OpmC21Screen({super.key, required this.fromName});
//
//   static const String routeName = 'OPM-C-21-SCREEN';
//   static const String routePath = '/OPM-C-21-SCREEN';
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return OpmC21ScreenBody(fromName: fromName);
//   }
// }
//
// class OpmC21ScreenBody extends StatefulWidget {
//   const OpmC21ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<OpmC21ScreenBody> createState() => _OpmC21ScreenBodyState();
// }
//
// class _LocalAiMessage {
//   _LocalAiMessage({
//     required this.role,
//     required this.text,
//     DateTime? time,
//   }) : time = time ?? DateTime.now();
//
//   final String role;
//   String text;
//   final DateTime time;
// }
//
//
// class _ErpMenuRoute {
//   const _ErpMenuRoute({
//     required this.moduleName,
//     required this.parentMenuName,
//     required this.menuName,
//     required this.route,
//   });
//
//   final String moduleName;
//   final String parentMenuName;
//   final String menuName;
//   final String route;
// }
//
// class _OpmC21ScreenBodyState extends State<OpmC21ScreenBody>
//     with WidgetsBindingObserver {
//   LlamaController _llama = LlamaController();
//   StreamSubscription<String>? _generationSubscription;
//
//   bool _loadingModel = false;
//   bool _downloadingModel = false;
//   bool _modelLoaded = false;
//   bool _generating = false;
//
//   double _downloadProgress = 0;
//   String? _modelName;
//   String? _modelPath;
//   String _modelStatus = 'Checking local AI model...';
//
//   static const String _defaultModelFileName =
//       'qwen2.5-0.5b-instruct-q4_k_m.gguf';
//
//   static const String _defaultModelUrl =
//       'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/'
//       'qwen2.5-0.5b-instruct-q4_k_m.gguf?download=true';
//
//   // Official Qwen2.5-0.5B-Instruct Q4_K_M GGUF size.
//   // We validate the exact size + GGUF magic before trying to load it.
//   static const int _expectedModelBytes = 491400032;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   final List<_ErpMenuRoute> _userMenuRoutes = [];
//   bool _userMenuLoading = false;
//   bool _userMenuLoaded = false;
//   String _userMenuError = '';
//
//   bool _showOpenSuggestions = false;
//   List<_ErpMenuRoute> _openSuggestions = [];
//
//   double _lastKeyboardInset = 0;
//
//   late final TextEditingController askTextController;
//   late final FocusNode askFocusNode;
//   late final ScrollController chatScroll;
//   final List<_LocalAiMessage> _messages = [];
//
//   final SpeechToText _speechToText = SpeechToText();
//   bool _speechEnabled = false;
//   bool _isButtonHeld = false;
//   String _lastWords = '';
//
//   static const String _normalSystemPrompt =
//       'You are Express ERP Offline AI Assistant for PRAN-RFL ERP. '
//       'You run entirely on the user\'s phone. '
//       'Answer ordinary harmless questions directly from your pretrained knowledge. '
//       'You do not have internet access, live browsing, or automatic access to live ERP/Oracle transaction data. '
//       'Never claim that you searched the internet or queried live ERP transaction data unless such data is explicitly supplied in the prompt. '
//       'Reply in the same language as the user when practical. '
//       'Keep answers clear and useful. '
//       'Page navigation is controlled by the app, not by you. '
//       'Never output OPEN_PAGE markers and never claim that you opened or navigated to a page.';
//
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//
//     askTextController = TextEditingController();
//     askTextController.addListener(_onAskTextChanged);
//
//     askFocusNode = FocusNode();
//     askFocusNode.addListener(_onInputFocusChanged);
//
//     chatScroll = ScrollController();
//
//     // Use the currently selected PRAN/RFL/environment base URL.
//     try {
//       _config = getService<AppConfig>();
//     } catch (_) {
//       _config = AppConfigImplRfl.instance;
//     }
//
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//
//     debugPrint('AI BASE URL => $_baseUrl');
//
//     _initializeSpeech();
//     _loadUserMenu();
//
//     // First page open:
//     // 1) check app-private storage
//     // 2) download Qwen only when missing
//     // 3) load it automatically
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _prepareAndLoadDefaultModel();
//     });
//   }
//
//   Uri _u(
//       String path, {
//         Map<String, dynamic>? query,
//       }) {
//     final safePath = path.startsWith('/') ? path : '/$path';
//     var uri = Uri.parse('$_baseUrl$safePath');
//
//     if (query != null && query.isNotEmpty) {
//       uri = uri.replace(
//         queryParameters: query.map(
//               (key, value) => MapEntry(
//             key,
//             value?.toString() ?? '',
//           ),
//         ),
//       );
//     }
//
//     return uri;
//   }
//
//   /// AppConfig.baseUrl can be either:
//   ///   https://host:port
//   /// or
//   ///   https://host:port/ords/rpro
//   ///
//   /// This prevents accidental URLs like:
//   ///   .../ords/rpro/ords/rpro/batch/usermenu
//   Uri _getUserMenuUri() {
//     final base = _baseUrl.replaceAll(RegExp(r'/+$'), '');
//     final lower = base.toLowerCase();
//
//     final fullUrl = lower.endsWith('/ords/rpro')
//         ? '$base/batch/usermenu'
//         : '$base/ords/rpro/batch/usermenu';
//
//     return Uri.parse(fullUrl);
//   }
//
//   Future<Directory> _getModelDirectory() async {
//     final appDir = await getApplicationSupportDirectory();
//     final modelDir = Directory('${appDir.path}${Platform.pathSeparator}ai_models');
//
//     if (!await modelDir.exists()) {
//       await modelDir.create(recursive: true);
//     }
//
//     return modelDir;
//   }
//
//   Future<bool> _isValidModelFile(File file) async {
//     try {
//       if (!await file.exists()) return false;
//
//       final size = await file.length();
//       if (size != _expectedModelBytes) {
//         debugPrint(
//           'Invalid Qwen file size: $size, expected $_expectedModelBytes',
//         );
//         return false;
//       }
//
//       // Every GGUF file starts with ASCII "GGUF".
//       final raf = await file.open(mode: FileMode.read);
//       final header = await raf.read(4);
//       await raf.close();
//
//       return header.length == 4 &&
//           header[0] == 0x47 &&
//           header[1] == 0x47 &&
//           header[2] == 0x55 &&
//           header[3] == 0x46;
//     } catch (e) {
//       debugPrint('Model validation error: $e');
//       return false;
//     }
//   }
//
//   Future<void> _prepareAndLoadDefaultModel() async {
//     if (_loadingModel || _downloadingModel || _modelLoaded) return;
//
//     try {
//       if (mounted) {
//         setState(() {
//           _modelStatus = 'Checking local Qwen model...';
//         });
//       }
//
//       final modelDir = await _getModelDirectory();
//       final modelFile = File(
//         '${modelDir.path}${Platform.pathSeparator}$_defaultModelFileName',
//       );
//
//       _modelPath = modelFile.path;
//
//       if (await _isValidModelFile(modelFile)) {
//         if (mounted) {
//           setState(() {
//             _modelName = _defaultModelFileName;
//             _modelStatus = 'Qwen model found • loading automatically...';
//           });
//         }
//
//         // A short delay also avoids native teardown/reload races after
//         // hot-restart or very fast page reopen.
//         await Future<void>.delayed(const Duration(milliseconds: 450));
//
//         await _loadModelFromPath(modelFile.path);
//         return;
//       }
//
//       // Delete corrupt / partial / non-GGUF file and download a clean copy.
//       if (await modelFile.exists()) {
//         await modelFile.delete();
//       }
//
//       await _downloadDefaultModel(modelFile);
//       await Future<void>.delayed(const Duration(milliseconds: 250));
//       await _loadModelFromPath(modelFile.path);
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _loadingModel = false;
//         _downloadingModel = false;
//         _modelLoaded = false;
//         _modelStatus = 'AI model setup failed';
//       });
//
//       _showSnackBar('AI model setup error: $e');
//     }
//   }
//
//   Future<void> _downloadDefaultModel(File targetFile) async {
//     final tempFile = File('${targetFile.path}.part');
//
//     if (await tempFile.exists()) {
//       await tempFile.delete();
//     }
//
//     final client = HttpClient()
//       ..connectionTimeout = const Duration(seconds: 30);
//
//     IOSink? sink;
//
//     try {
//       if (mounted) {
//         setState(() {
//           _downloadingModel = true;
//           _downloadProgress = 0;
//           _modelName = _defaultModelFileName;
//           _modelStatus = 'First-time setup • downloading Qwen 2.5 0.5B...';
//         });
//       }
//
//       final request = await client.getUrl(Uri.parse(_defaultModelUrl));
//       request.followRedirects = true;
//       request.maxRedirects = 10;
//
//       final response = await request.close();
//
//       if (response.statusCode != HttpStatus.ok) {
//         throw HttpException(
//           'Model download failed with HTTP ${response.statusCode}',
//         );
//       }
//
//       final totalBytes = response.contentLength;
//       var receivedBytes = 0;
//       var lastUiUpdate = DateTime.fromMillisecondsSinceEpoch(0);
//
//       sink = tempFile.openWrite();
//
//       await for (final chunk in response) {
//         sink.add(chunk);
//         receivedBytes += chunk.length;
//
//         final now = DateTime.now();
//
//         // Avoid rebuilding the screen for every network packet.
//         if (mounted &&
//             now.difference(lastUiUpdate) >=
//                 const Duration(milliseconds: 150)) {
//           final progress = totalBytes > 0
//               ? receivedBytes / totalBytes
//               : 0.0;
//
//           setState(() {
//             _downloadProgress = progress.clamp(0.0, 1.0);
//             _modelStatus = totalBytes > 0
//                 ? 'Downloading Qwen • ${(_downloadProgress * 100).toStringAsFixed(1)}%'
//                 : 'Downloading Qwen • ${(receivedBytes / 1024 / 1024).toStringAsFixed(0)} MB';
//           });
//
//           lastUiUpdate = now;
//         }
//       }
//
//       await sink.flush();
//       await sink.close();
//       sink = null;
//
//       final downloadedBytes = await tempFile.length();
//
//       if (downloadedBytes != _expectedModelBytes) {
//         throw Exception(
//           'Downloaded model size is wrong: $downloadedBytes bytes '
//               '(expected $_expectedModelBytes).',
//         );
//       }
//
//       // Check GGUF magic before promoting .part to the final model file.
//       final tempRaf = await tempFile.open(mode: FileMode.read);
//       final tempHeader = await tempRaf.read(4);
//       await tempRaf.close();
//
//       final hasGgufMagic = tempHeader.length == 4 &&
//           tempHeader[0] == 0x47 &&
//           tempHeader[1] == 0x47 &&
//           tempHeader[2] == 0x55 &&
//           tempHeader[3] == 0x46;
//
//       if (!hasGgufMagic) {
//         throw Exception('Downloaded file is not a valid GGUF model.');
//       }
//
//       if (await targetFile.exists()) {
//         await targetFile.delete();
//       }
//
//       await tempFile.rename(targetFile.path);
//
//       if (mounted) {
//         setState(() {
//           _downloadingModel = false;
//           _downloadProgress = 1;
//           _modelStatus = 'Download complete • loading Qwen...';
//         });
//       }
//     } catch (_) {
//       try {
//         await sink?.close();
//       } catch (_) {}
//
//       if (await tempFile.exists()) {
//         await tempFile.delete();
//       }
//
//       rethrow;
//     } finally {
//       client.close(force: true);
//     }
//   }
//
//   Future<void> _loadModelFromPath(String path) async {
//     if (_loadingModel) return;
//
//     final modelFile = File(path);
//
//     try {
//       final valid = await _isValidModelFile(modelFile);
//
//       if (!valid) {
//         throw Exception(
//           'Saved Qwen model is missing, incomplete, or not a valid GGUF file.',
//         );
//       }
//
//       debugPrint('Express ERP local model path: $path');
//       debugPrint('Express ERP model bytes: ${await modelFile.length()}');
//
//       if (mounted) {
//         setState(() {
//           _loadingModel = true;
//           _modelLoaded = false;
//           _modelName = _defaultModelFileName;
//           _modelStatus = 'Preparing local Qwen model...';
//         });
//       }
//
//       await _generationSubscription?.cancel();
//       _generationSubscription = null;
//
//       // Always start model loading from a fresh controller. This is much more
//       // reliable after hot restart / page reopen / a previous failed load.
//       try {
//         await _llama.stop();
//       } catch (_) {}
//
//       try {
//         await _llama.dispose();
//       } catch (_) {}
//
//       _llama = LlamaController();
//
//       final gpu = await _llama.detectGpu();
//       final recommendedLayers = gpu.recommendedGpuLayers;
//
//       if (!mounted) return;
//
//       setState(() {
//         _modelStatus = recommendedLayers > 0
//             ? 'Loading Qwen with GPU acceleration...'
//             : 'Loading Qwen on CPU...';
//       });
//
//       try {
//         await _llama.loadModel(
//           modelPath: path,
//           threads: 4,
//           contextSize: 4096,
//           gpuLayers: recommendedLayers,
//         );
//       } catch (gpuError, gpuStack) {
//         // Vulkan/GPU recommendation is only a recommendation. If the device
//         // rejects GPU offload, retry once on CPU instead of failing the page.
//         if (recommendedLayers <= 0) rethrow;
//
//         debugPrint('GPU model load failed: $gpuError');
//         debugPrintStack(stackTrace: gpuStack);
//
//         if (mounted) {
//           setState(() {
//             _modelStatus = 'GPU load failed • retrying on CPU...';
//           });
//         }
//
//         try {
//           await _llama.dispose();
//         } catch (_) {}
//
//         _llama = LlamaController();
//
//         await _llama.loadModel(
//           modelPath: path,
//           threads: 4,
//           contextSize: 4096,
//           gpuLayers: 0,
//         );
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _loadingModel = false;
//         _downloadingModel = false;
//         _modelLoaded = true;
//         _modelStatus = 'Ready';
//       });
//     } catch (e, stackTrace) {
//       debugPrint('Express ERP model load error: $e');
//       debugPrintStack(stackTrace: stackTrace);
//
//       try {
//         await _llama.dispose();
//       } catch (_) {}
//
//       _llama = LlamaController();
//
//       if (!mounted) return;
//
//       setState(() {
//         _loadingModel = false;
//         _downloadingModel = false;
//         _modelLoaded = false;
//         _modelStatus = 'Model load failed: $e';
//       });
//
//       _showSnackBar('Model load error: $e');
//     }
//   }
//
//   Future<void> _retryModelSetup() async {
//     if (_loadingModel || _downloadingModel) return;
//     await _prepareAndLoadDefaultModel();
//   }
//
//
//   // ===========================================================================
//   // Dynamic AI -> ERP page navigation
//   // ===========================================================================
//
//   static final RegExp _aiNavigationMarker = RegExp(
//     r'\[\[OPEN_PAGE:([A-Z0-9-]+)\]\]',
//     caseSensitive: false,
//   );
//
//   Future<void> _loadUserMenu() async {
//     if (_userMenuLoading) return;
//
//     if (mounted) {
//       setState(() {
//         _userMenuLoading = true;
//         _userMenuError = '';
//       });
//     }
//
//     try {
//       final loggedUser =
//           context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//       if (loggedUser == null) {
//         throw Exception('Logged user information is not available.');
//       }
//
//       final userId = loggedUser.userId.toString();
//
//       final userMenuUri = _getUserMenuUri();
//
//       debugPrint('AI BASE URL => $_baseUrl');
//       debugPrint('AI USER MENU URI => $userMenuUri');
//
//       final response = await http
//           .post(
//         userMenuUri,
//         headers: const {
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode({
//           'userid': userId,
//         }),
//       )
//           .timeout(const Duration(seconds: 25));
//
//       debugPrint('AI USER MENU STATUS => ${response.statusCode}');
//
//       if (response.statusCode != 200) {
//         debugPrint(
//           'AI USER MENU ERROR BODY => '
//               '${response.body.length > 500 ? response.body.substring(0, 500) : response.body}',
//         );
//
//         throw HttpException(
//           'User menu API returned HTTP ${response.statusCode}.',
//         );
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw const FormatException('Invalid user menu response.');
//       }
//
//       final statusCode =
//       int.tryParse(decoded['status_code']?.toString() ?? '');
//
//       if (statusCode != null && statusCode != 200) {
//         throw Exception(
//           decoded['message']?.toString() ?? 'User menu request failed.',
//         );
//       }
//
//       final parsedMenus = <_ErpMenuRoute>[];
//       final modules = decoded['user_menu_items'];
//
//       if (modules is List) {
//         for (final moduleValue in modules) {
//           if (moduleValue is! Map) continue;
//
//           final module = Map<String, dynamic>.from(moduleValue);
//           final moduleName =
//               module['module_name']?.toString().trim() ?? '';
//
//           final parentMenus = module['user_pmenu_items'];
//
//           if (parentMenus is! List) continue;
//
//           for (final parentValue in parentMenus) {
//             if (parentValue is! Map) continue;
//
//             final parent = Map<String, dynamic>.from(parentValue);
//             final parentName =
//                 parent['MENU_NAME']?.toString().trim() ?? '';
//
//             final childMenus = parent['user_cmenu_items'];
//
//             if (childMenus is! List) continue;
//
//             for (final childValue in childMenus) {
//               if (childValue is! Map) continue;
//
//               final child = Map<String, dynamic>.from(childValue);
//               final menuName =
//                   child['MENU_NAME']?.toString().trim() ?? '';
//               final route =
//                   child['LINK_ADDRS']?.toString().trim() ?? '';
//
//               if (menuName.isEmpty || route.isEmpty) continue;
//
//               parsedMenus.add(
//                 _ErpMenuRoute(
//                   moduleName: moduleName,
//                   parentMenuName: parentName,
//                   menuName: menuName,
//                   route: route.toUpperCase(),
//                 ),
//               );
//             }
//           }
//         }
//       }
//
//       final uniqueByRoute = <String, _ErpMenuRoute>{};
//
//       for (final menu in parsedMenus) {
//         uniqueByRoute.putIfAbsent(menu.route, () => menu);
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _userMenuRoutes
//           ..clear()
//           ..addAll(uniqueByRoute.values);
//
//         _userMenuLoading = false;
//         _userMenuLoaded = true;
//         _userMenuError = '';
//       });
//
//       debugPrint(
//         'Express ERP AI: ${_userMenuRoutes.length} permitted pages loaded.',
//       );
//     } catch (e, stackTrace) {
//       debugPrint('Express ERP user menu error: $e');
//       debugPrintStack(stackTrace: stackTrace);
//
//       if (!mounted) return;
//
//       setState(() {
//         _userMenuLoading = false;
//         _userMenuLoaded = false;
//         _userMenuError = e.toString();
//       });
//     }
//   }
//
//   bool _looksLikeNavigationRequest(String value) {
//     final text = value.toLowerCase();
//
//     const navigationWords = <String>[
//       'open ',
//       'open koro',
//       'open kor',
//       'go to',
//       'goto',
//       'navigate',
//       'take me',
//       'take me to',
//       'take to',
//       'bring me',
//       'bring me to',
//       'bring to',
//       'bring me into',
//       'bring me on',
//       'page e jao',
//       'page a jao',
//       'page e nao',
//       'page a nao',
//       'page e nia jao',
//       'page a nia jao',
//       'page e niye jao',
//       'page a niye jao',
//       'screen e jao',
//       'screen a jao',
//       'form e jao',
//       'form a jao',
//       'dhuko',
//       'khulo',
//       'খুলো',
//       'ওপেন',
//       'নিয়ে যাও',
//       'নিয়া যাও',
//       'যাও',
//     ];
//
//     return navigationWords.any(text.contains);
//   }
//
//   String _normalizeMenuText(String value) {
//     return value
//         .toLowerCase()
//         .replaceAll('&', ' and ')
//         .replaceAll('_', ' ')
//         .replaceAll('-', ' ')
//         .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
//         .replaceAll(RegExp(r'\s+'), ' ')
//         .trim();
//   }
//
//   Set<String> _menuTokens(String value) {
//     const ignored = <String>{
//       'open',
//       'koro',
//       'kor',
//       'page',
//       'screen',
//       'form',
//       'go',
//       'to',
//       'take',
//       'bring',
//       'me',
//       'into',
//       'on',
//       'navigate',
//       'jao',
//       'nao',
//       'nia',
//       'niye',
//       'the',
//       'please',
//       'amar',
//       'amake',
//       'e',
//       'a',
//       'c',
//     };
//
//     return _normalizeMenuText(value)
//         .split(' ')
//         .where(
//           (token) =>
//       token.isNotEmpty &&
//           token.length > 1 &&
//           !ignored.contains(token),
//     )
//         .toSet();
//   }
//
//   double _menuMatchScore(
//       String userText,
//       _ErpMenuRoute menu,
//       ) {
//     final query = _normalizeMenuText(userText);
//     final menuName = _normalizeMenuText(menu.menuName);
//     final route = _normalizeMenuText(menu.route);
//     final module = _normalizeMenuText(menu.moduleName);
//     final parent = _normalizeMenuText(menu.parentMenuName);
//
//     var score = 0.0;
//
//     if (route.isNotEmpty && query.contains(route)) {
//       score += 1000;
//     }
//
//     if (menuName.isNotEmpty && query.contains(menuName)) {
//       score += 700 + menuName.length;
//     }
//
//     if (query == menuName) {
//       score += 1000;
//     }
//
//     final queryTokens = _menuTokens(userText);
//     final menuTokens = _menuTokens(
//       '${menu.menuName} ${menu.moduleName} ${menu.parentMenuName}',
//     );
//
//     if (queryTokens.isNotEmpty && menuTokens.isNotEmpty) {
//       final overlap =
//           queryTokens.intersection(menuTokens).length;
//
//       score += overlap * 80;
//       score += (overlap / menuTokens.length) * 120;
//       score += (overlap / queryTokens.length) * 180;
//     }
//
//     if (module.isNotEmpty && query.contains(module)) {
//       score += 40;
//     }
//
//     if (parent.isNotEmpty && query.contains(parent)) {
//       score += 30;
//     }
//
//     return score;
//   }
//
//   List<_ErpMenuRoute> _rankMenuCandidates(
//       String userText, {
//         int limit = 8,
//       }) {
//     final scored = _userMenuRoutes
//         .map(
//           (menu) => MapEntry(
//         menu,
//         _menuMatchScore(userText, menu),
//       ),
//     )
//         .where((entry) => entry.value > 0)
//         .toList()
//       ..sort(
//             (a, b) => b.value.compareTo(a.value),
//       );
//
//     return scored
//         .take(limit)
//         .map((entry) => entry.key)
//         .toList();
//   }
//
//   _ErpMenuRoute? _findConfidentDirectMenu(
//       String userText,
//       ) {
//     if (!_looksLikeNavigationRequest(userText) ||
//         _userMenuRoutes.isEmpty) {
//       return null;
//     }
//
//     final query = _normalizeMenuText(userText);
//
//     for (final menu in _userMenuRoutes) {
//       final route = _normalizeMenuText(menu.route);
//
//       if (route.isNotEmpty && query.contains(route)) {
//         return menu;
//       }
//     }
//
//     final exactNameMatches = _userMenuRoutes
//         .where(
//           (menu) {
//         final name = _normalizeMenuText(menu.menuName);
//         return name.isNotEmpty && query.contains(name);
//       },
//     )
//         .toList()
//       ..sort(
//             (a, b) => _normalizeMenuText(b.menuName)
//             .length
//             .compareTo(
//           _normalizeMenuText(a.menuName).length,
//         ),
//       );
//
//     if (exactNameMatches.isNotEmpty) {
//       return exactNameMatches.first;
//     }
//
//     final scored = _userMenuRoutes
//         .map(
//           (menu) => MapEntry(
//         menu,
//         _menuMatchScore(userText, menu),
//       ),
//     )
//         .toList()
//       ..sort(
//             (a, b) => b.value.compareTo(a.value),
//       );
//
//     if (scored.isEmpty || scored.first.value < 180) {
//       return null;
//     }
//
//     if (scored.length == 1) {
//       return scored.first.key;
//     }
//
//     final difference =
//         scored.first.value - scored[1].value;
//
//     if (difference >= 90) {
//       return scored.first.key;
//     }
//
//     return null;
//   }
//
//   String _buildUserMenuPrompt(String userText) {
//     if (!_looksLikeNavigationRequest(userText)) {
//       return '';
//     }
//
//     if (!_userMenuLoaded || _userMenuRoutes.isEmpty) {
//       return '''
// USER MENU CATALOG:
// The ERP user menu could not be loaded.
// Do not output any OPEN_PAGE marker.
// Tell the user that page navigation is temporarily unavailable.
// ''';
//     }
//
//     final candidates =
//     _rankMenuCandidates(userText, limit: 10);
//
//     if (candidates.isEmpty) {
//       return '''
// USER MENU CATALOG:
// No permitted ERP page closely matched the user's navigation request.
// Do not invent a route and do not output an OPEN_PAGE marker.
// Ask the user to provide the page/menu name more specifically.
// ''';
//     }
//
//     final buffer = StringBuffer()
//       ..writeln()
//       ..writeln(
//         'USER MENU CATALOG '
//             '(pages permitted for this logged-in user):',
//       );
//
//     for (final menu in candidates) {
//       buffer.writeln(
//         '- Menu: ${menu.menuName} | '
//             'Module: ${menu.moduleName} | '
//             'Parent: ${menu.parentMenuName} | '
//             'Route: ${menu.route}',
//       );
//     }
//
//     buffer
//       ..writeln('Choose ONLY from the routes above.')
//       ..writeln(
//         'If exactly one page clearly satisfies the request, '
//             'end the response with [[OPEN_PAGE:ROUTE]].',
//       )
//       ..writeln(
//         'If two or more pages are plausible, ask which page '
//             'the user wants and do not output an OPEN_PAGE marker.',
//       );
//
//     return buffer.toString();
//   }
//
//   _ErpMenuRoute? _menuByRoute(String route) {
//     final normalized = route.toUpperCase();
//
//     for (final menu in _userMenuRoutes) {
//       if (menu.route.toUpperCase() == normalized) {
//         return menu;
//       }
//     }
//
//     return null;
//   }
//
//   Future<void> _navigateToAiMenu(
//       _ErpMenuRoute menu,
//       ) async {
//     if (!mounted) return;
//
//     final routePath = menu.route.startsWith('/')
//         ? menu.route
//         : '/${menu.route}';
//
//     try {
//       await context.push(
//         routePath,
//         extra: menu.menuName,
//       );
//     } catch (pathError) {
//       debugPrint(
//         'AI path navigation failed '
//             '(${menu.menuName} -> $routePath): $pathError',
//       );
//
//       try {
//         await context.pushNamed(
//           menu.route,
//           extra: menu.menuName,
//         );
//       } catch (namedError) {
//         debugPrint(
//           'AI named navigation failed '
//               '(${menu.menuName} -> ${menu.route}): $namedError',
//         );
//
//         if (mounted) {
//           _showSnackBar(
//             'Menu "${menu.menuName}" is available for the user, '
//                 'but its route (${menu.route}) is not registered in this app build.',
//           );
//         }
//       }
//     }
//   }
//
//   _ErpMenuRoute? _extractAndRemoveNavigationMarker() {
//     if (_messages.isEmpty ||
//         _messages.last.role != 'assistant') {
//       return null;
//     }
//
//     final raw = _messages.last.text;
//     final match = _aiNavigationMarker.firstMatch(raw);
//
//     if (match == null) return null;
//
//     final requestedRoute =
//     match.group(1)?.toUpperCase();
//
//     final cleaned = raw
//         .replaceAll(_aiNavigationMarker, '')
//         .replaceAll(RegExp(r'\n{3,}'), '\n\n')
//         .trim();
//
//     final menu = requestedRoute == null
//         ? null
//         : _menuByRoute(requestedRoute);
//
//     if (menu == null) {
//       _messages.last.text = cleaned.isEmpty
//           ? 'I could not find that page in your permitted ERP menu.'
//           : cleaned;
//       return null;
//     }
//
//     _messages.last.text = cleaned.isEmpty
//         ? 'Opening ${menu.menuName}...'
//         : cleaned;
//
//     return menu;
//   }
//
//   bool _isBadAssistantReply(String text) {
//     final value = text.toLowerCase();
//     return value.contains("i'm sorry") ||
//         value.contains('i apologize') ||
//         value.contains("can't assist") ||
//         value.contains('cannot assist') ||
//         value.contains("don't understand") ||
//         value.contains('do not understand') ||
//         value.contains('please provide more context') ||
//         value.startsWith('error:');
//   }
//
//   List<_LocalAiMessage> _cleanRecentHistory(List<_LocalAiMessage> history) {
//     final clean = <_LocalAiMessage>[];
//
//     for (var i = 0; i + 1 < history.length; i += 2) {
//       final user = history[i];
//       final assistant = history[i + 1];
//
//       if (user.role != 'user' || assistant.role != 'assistant') continue;
//       if (assistant.text.trim().isEmpty) continue;
//       if (_isBadAssistantReply(assistant.text)) continue;
//
//       clean.add(user);
//       clean.add(assistant);
//     }
//
//     if (clean.length > 4) {
//       return clean.sublist(clean.length - 4);
//     }
//     return clean;
//   }
//
//
//   @override
//   void didChangeMetrics() {
//     super.didChangeMetrics();
//
//     final views =
//         WidgetsBinding.instance.platformDispatcher.views;
//
//     if (views.isEmpty) return;
//
//     final view = views.first;
//     final keyboardInset =
//         view.viewInsets.bottom / view.devicePixelRatio;
//
//     final keyboardOpened =
//         keyboardInset > 0 && _lastKeyboardInset <= 0;
//
//     final keyboardGrowing =
//         keyboardInset > _lastKeyboardInset;
//
//     _lastKeyboardInset = keyboardInset;
//
//     if (keyboardOpened || keyboardGrowing) {
//       _scrollChatAboveKeyboard();
//     }
//   }
//
//   void _onInputFocusChanged() {
//     if (askFocusNode.hasFocus) {
//       _scrollChatAboveKeyboard();
//     }
//   }
//
//   void _scrollChatAboveKeyboard() {
//     // Android keyboard opening is animated. Scroll a few times while the
//     // viewport is shrinking so the latest messages remain above the keyboard.
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _scrollToBottom();
//     });
//
//     Future<void>.delayed(
//       const Duration(milliseconds: 120),
//           () {
//         if (mounted) _scrollToBottom();
//       },
//     );
//
//     Future<void>.delayed(
//       const Duration(milliseconds: 320),
//           () {
//         if (mounted) _scrollToBottom();
//       },
//     );
//   }
//
//   void _onAskTextChanged() {
//     if (!mounted) return;
//
//     final raw = askTextController.text;
//     final value = raw.trim();
//     final lower = value.toLowerCase();
//
//     // Only the exact word "open" should always show the ERP suggestion list.
//     if (lower == 'open') {
//       if (!_userMenuLoaded || _userMenuRoutes.isEmpty) {
//         if (_showOpenSuggestions || _openSuggestions.isNotEmpty) {
//           setState(() {
//             _showOpenSuggestions = false;
//             _openSuggestions = [];
//           });
//         }
//         return;
//       }
//
//       final sortedMenus = List<_ErpMenuRoute>.from(_userMenuRoutes)
//         ..sort(
//               (a, b) => a.menuName
//               .toLowerCase()
//               .compareTo(b.menuName.toLowerCase()),
//         );
//
//       setState(() {
//         _showOpenSuggestions = true;
//         _openSuggestions = sortedMenus.take(8).toList();
//       });
//       return;
//     }
//
//     // For "open something", only show suggestions when "something"
//     // actually resembles an ERP page/menu name. Example:
//     //   open bat -> show Batch Close / Batch Release...
//     //   open the eye -> no page suggestions; treat as normal chat.
//     if (lower.startsWith('open ') &&
//         _userMenuLoaded &&
//         _userMenuRoutes.isNotEmpty) {
//       final query = value.substring(4).trim();
//
//       if (query.isNotEmpty) {
//         final matches = _findMenuSuggestionsForText(
//           query,
//           limit: 8,
//         );
//
//         if (matches.isNotEmpty) {
//           setState(() {
//             _showOpenSuggestions = true;
//             _openSuggestions = matches;
//           });
//           return;
//         }
//       }
//     }
//
//     if (_showOpenSuggestions || _openSuggestions.isNotEmpty) {
//       setState(() {
//         _showOpenSuggestions = false;
//         _openSuggestions = [];
//       });
//     }
//   }
//
//   void _selectOpenSuggestion(_ErpMenuRoute menu) {
//     final autoText = 'open ${menu.menuName}';
//
//     askTextController.text = autoText;
//     askTextController.selection = TextSelection.collapsed(
//       offset: autoText.length,
//     );
//
//     setState(() {
//       _showOpenSuggestions = false;
//       _openSuggestions = [];
//     });
//
//     askFocusNode.requestFocus();
//   }
//
//   List<_ErpMenuRoute> _findMenuSuggestionsForText(
//       String value, {
//         int limit = 8,
//       }) {
//     final query = _normalizeMenuText(value);
//
//     if (query.isEmpty || _userMenuRoutes.isEmpty) {
//       return const [];
//     }
//
//     final queryTokens = _menuTokens(value);
//
//     final scored = <MapEntry<_ErpMenuRoute, double>>[];
//
//     for (final menu in _userMenuRoutes) {
//       final menuName = _normalizeMenuText(menu.menuName);
//       final module = _normalizeMenuText(menu.moduleName);
//       final parent = _normalizeMenuText(menu.parentMenuName);
//       final route = _normalizeMenuText(menu.route);
//
//       var score = 0.0;
//
//       // Strong direct text matches.
//       if (menuName == query) {
//         score += 1000;
//       } else if (menuName.startsWith(query)) {
//         score += 700;
//       } else if (menuName.contains(query)) {
//         score += 500;
//       } else if (query.contains(menuName)) {
//         score += 450;
//       }
//
//       if (route == query || route.contains(query)) {
//         score += 800;
//       }
//
//       // Token overlap helps partial names such as "batch clo".
//       if (queryTokens.isNotEmpty) {
//         final menuTokens = _menuTokens(
//           '${menu.menuName} ${menu.moduleName} ${menu.parentMenuName}',
//         );
//
//         final overlap =
//             queryTokens.intersection(menuTokens).length;
//
//         if (overlap > 0) {
//           score += overlap * 120;
//           score += (overlap / queryTokens.length) * 140;
//         }
//       }
//
//       // Module/parent alone should be weak, not enough to hijack normal chat.
//       if (module == query || parent == query) {
//         score += 80;
//       }
//
//       // Require a meaningful page-name/route style match.
//       if (score >= 180) {
//         scored.add(MapEntry(menu, score));
//       }
//     }
//
//     scored.sort(
//           (a, b) => b.value.compareTo(a.value),
//     );
//
//     return scored
//         .take(limit)
//         .map((entry) => entry.key)
//         .toList();
//   }
//
//   String? _extractExplicitNavigationTarget(String userText) {
//     final value = userText.trim();
//     final lower = value.toLowerCase();
//
//     const prefixes = <String>[
//       'open ',
//       'go to ',
//       'goto ',
//       'navigate to ',
//       'take me to ',
//       'bring me to ',
//       'page e jao ',
//       'page a jao ',
//       'page e nao ',
//       'page a nao ',
//       'page e nia jao ',
//       'page a nia jao ',
//       'page e niye jao ',
//       'page a niye jao ',
//       'screen e jao ',
//       'screen a jao ',
//       'form e jao ',
//       'form a jao ',
//     ];
//
//     for (final prefix in prefixes) {
//       if (lower.startsWith(prefix)) {
//         final target = value.substring(prefix.length).trim();
//         return target.isEmpty ? null : target;
//       }
//     }
//
//     return null;
//   }
//
//   _ErpMenuRoute? _findExactExplicitMenu(String userText) {
//     final target = _extractExplicitNavigationTarget(userText);
//
//     if (target == null || _userMenuRoutes.isEmpty) {
//       return null;
//     }
//
//     final normalizedTarget = _normalizeMenuText(target);
//
//     for (final menu in _userMenuRoutes) {
//       if (_normalizeMenuText(menu.menuName) == normalizedTarget) {
//         return menu;
//       }
//
//       if (_normalizeMenuText(menu.route) == normalizedTarget) {
//         return menu;
//       }
//     }
//
//     return null;
//   }
//
//   List<_ErpMenuRoute> _findExplicitTargetSuggestions(
//       String userText, {
//         int limit = 5,
//       }) {
//     final target = _extractExplicitNavigationTarget(userText);
//
//     if (target == null || target.trim().isEmpty) {
//       return const [];
//     }
//
//     final q = _normalizeMenuText(target);
//
//     final matches = _userMenuRoutes.where((menu) {
//       final name = _normalizeMenuText(menu.menuName);
//       return name.contains(q) || q.contains(name);
//     }).toList();
//
//     matches.sort(
//           (a, b) => a.menuName
//           .toLowerCase()
//           .compareTo(b.menuName.toLowerCase()),
//     );
//
//     return matches.take(limit).toList();
//   }
//
//   Future<void> _sendMessage() async {
//     final text = askTextController.text.trim();
//
//     if (text.isEmpty) return;
//
//     if (text.toLowerCase() == 'open') {
//       if (_userMenuLoaded && _userMenuRoutes.isNotEmpty) {
//         final sortedMenus = List<_ErpMenuRoute>.from(_userMenuRoutes)
//           ..sort(
//                 (a, b) => a.menuName
//                 .toLowerCase()
//                 .compareTo(b.menuName.toLowerCase()),
//           );
//
//         setState(() {
//           _showOpenSuggestions = true;
//           _openSuggestions = sortedMenus.take(8).toList();
//         });
//       }
//
//       return;
//     }
//
//     // Never navigate unless the user gives an explicit navigation command.
//     // Examples that CAN navigate:
//     //   open Batch Close
//     //   go to Batch Close
//     //   take me to Batch Close
//     //   bring me to Batch Close
//     //
//     // Examples that NEVER auto-navigate:
//     //   Batch Close
//     //   tell me about Batch Close
//     //   what is Batch Close
//     final explicitTarget =
//     _extractExplicitNavigationTarget(text);
//
//     if (explicitTarget != null &&
//         _userMenuLoaded &&
//         _userMenuRoutes.isNotEmpty) {
//       final exactMenu =
//       _findExactExplicitMenu(text);
//
//       if (exactMenu != null) {
//         FocusScope.of(context).unfocus();
//         askTextController.clear();
//         _lastWords = '';
//
//         setState(() {
//           _showOpenSuggestions = false;
//           _openSuggestions = [];
//
//           _messages.add(
//             _LocalAiMessage(
//               role: 'user',
//               text: text,
//             ),
//           );
//
//           _messages.add(
//             _LocalAiMessage(
//               role: 'assistant',
//               text: 'Opening ${exactMenu.menuName}...',
//             ),
//           );
//         });
//
//         _scrollToBottom();
//
//         await Future<void>.delayed(
//           const Duration(milliseconds: 200),
//         );
//
//         if (mounted) {
//           await _navigateToAiMenu(exactMenu);
//         }
//         return;
//       }
//
//       // Only treat it as a page-navigation attempt if the target text
//       // actually resembles a permitted ERP page/menu.
//       final suggestions =
//       _findMenuSuggestionsForText(
//         explicitTarget,
//         limit: 5,
//       );
//
//       if (suggestions.isNotEmpty) {
//         setState(() {
//           _showOpenSuggestions = true;
//           _openSuggestions = suggestions;
//         });
//
//         // Do not navigate until the user selects/completes an exact page name.
//         return;
//       }
//
//       // No ERP page/menu resembles the target, so this is probably normal
//       // language such as "open the eye". Fall through to normal AI chat.
//     }
//
//     if (!_modelLoaded) {
//       _showSnackBar('AI model is still preparing. Please wait a moment.');
//       return;
//     }
//
//     if (_generating) {
//       _showSnackBar('Please wait for the current response or stop it first.');
//       return;
//     }
//
//     FocusScope.of(context).unfocus();
//     askTextController.clear();
//     _lastWords = '';
//
//     final previousMessages = List<_LocalAiMessage>.from(_messages);
//
//     setState(() {
//       _messages.add(_LocalAiMessage(role: 'user', text: text));
//       _messages.add(_LocalAiMessage(role: 'assistant', text: ''));
//       _generating = true;
//       _modelStatus = 'AI is generating...';
//     });
//
//     _scrollToBottom();
//
//     try {
//       final recentHistory = _cleanRecentHistory(previousMessages);
//
//       final chatMessages = <ChatMessage>[
//         ChatMessage(
//           role: 'system',
//           content: _normalSystemPrompt,
//         ),
//         ...recentHistory.map(
//               (message) => ChatMessage(
//             role: message.role,
//             content: message.text,
//           ),
//         ),
//         ChatMessage(
//           role: 'user',
//           content: text,
//         ),
//       ];
//
//       await _llama.clearContext();
//
//       _generationSubscription = _llama
//           .generateChat(
//         messages: chatMessages,
//         temperature: 0.60,
//         topP: 0.90,
//         topK: 40,
//         repeatPenalty: 1.15,
//         maxTokens: 384,
//       )
//           .listen(
//             (token) {
//           if (!mounted) return;
//           setState(() {
//             if (_messages.isNotEmpty &&
//                 _messages.last.role == 'assistant') {
//               _messages.last.text += token;
//             }
//           });
//           _scrollToBottom();
//         },
//         onError: (Object error, StackTrace stackTrace) {
//           debugPrint('Local LLM error: $error');
//           debugPrintStack(stackTrace: stackTrace);
//
//           if (!mounted) return;
//           setState(() {
//             _generating = false;
//             _modelStatus = 'Generation error';
//             if (_messages.isNotEmpty &&
//                 _messages.last.role == 'assistant' &&
//                 _messages.last.text.trim().isEmpty) {
//               _messages.last.text = 'Error: $error';
//             }
//           });
//           _generationSubscription = null;
//           _showSnackBar('Generation error: $error');
//         },
//         onDone: () {
//           if (!mounted) return;
//
//           setState(() {
//             _generating = false;
//             _modelStatus = 'Ready';
//           });
//
//           _generationSubscription = null;
//           _scrollToBottom();
//         },
//         cancelOnError: true,
//       );
//     } catch (e, stackTrace) {
//       debugPrint('Express ERP AI error: $e');
//       debugPrintStack(stackTrace: stackTrace);
//
//       if (!mounted) return;
//       setState(() {
//         _generating = false;
//         _modelStatus = 'Generation failed';
//         if (_messages.isNotEmpty &&
//             _messages.last.role == 'assistant' &&
//             _messages.last.text.trim().isEmpty) {
//           _messages.last.text = 'Error: $e';
//         }
//       });
//       _showSnackBar('AI error: $e');
//     }
//   }
//
//   Future<void> _stopGeneration() async {
//     if (!_generating) return;
//     await _llama.stop();
//     await _generationSubscription?.cancel();
//     _generationSubscription = null;
//
//     if (!mounted) return;
//     setState(() {
//       _generating = false;
//       _modelStatus = 'Stopped';
//     });
//   }
//
//   Future<void> _clearChat() async {
//     if (_generating) await _stopGeneration();
//
//     try {
//       if (_modelLoaded) await _llama.clearContext();
//     } catch (_) {}
//
//     if (!mounted) return;
//     setState(() {
//       _messages.clear();
//       _modelStatus = _modelLoaded ? 'Ready' : 'Load a GGUF model to start';
//     });
//   }
//
//   Future<void> _initializeSpeech() async {
//     await _requestMicrophonePermission();
//
//     _speechEnabled = await _speechToText.initialize(
//       onStatus: _speechStatusListener,
//       onError: (error) => debugPrint('Speech error: $error'),
//     );
//
//     if (mounted) setState(() {});
//   }
//
//   Future<void> _requestMicrophonePermission() async {
//     final status = await Permission.microphone.status;
//     if (status.isDenied) {
//       await Permission.microphone.request();
//     }
//   }
//
//   void _speechStatusListener(String status) {
//     if (_isButtonHeld && !_speechToText.isListening) {
//       _startListening();
//     }
//   }
//
//   Future<void> _startListening() async {
//     if (!_speechEnabled || _speechToText.isListening) return;
//
//     await _speechToText.listen(
//       onResult: _onSpeechResult,
//       listenFor: const Duration(seconds: 60),
//       pauseFor: const Duration(seconds: 1),
//       localeId: 'en_US',
//     );
//
//     if (mounted) setState(() {});
//   }
//
//   Future<void> _stopListening() async {
//     await _speechToText.stop();
//     if (mounted) setState(() {});
//   }
//
//   void _onSpeechResult(SpeechRecognitionResult result) {
//     setState(() {
//       _lastWords = '$_lastWords${result.recognizedWords} ';
//       askTextController.text = _lastWords;
//       askTextController.selection = TextSelection.collapsed(
//         offset: askTextController.text.length,
//       );
//     });
//   }
//
//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!chatScroll.hasClients) return;
//       chatScroll.animateTo(
//         chatScroll.position.maxScrollExtent,
//         duration: const Duration(milliseconds: 220),
//         curve: Curves.easeOut,
//       );
//     });
//   }
//
//   void _showSnackBar(String text) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(text)),
//     );
//   }
//
//   String _formatTime(DateTime value) {
//     final hour = value.hour == 0
//         ? 12
//         : value.hour > 12
//         ? value.hour - 12
//         : value.hour;
//     final minute = value.minute.toString().padLeft(2, '0');
//     final suffix = value.hour >= 12 ? 'PM' : 'AM';
//     return '$hour:$minute $suffix';
//   }
//
//   Widget _buildAiStatusPanel() {
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: appTheme.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: appTheme.primary.withOpacity(0.25)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.smart_toy_outlined, color: appTheme.primary),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   _modelName == null
//                       ? 'Express ERP Offline AI'
//                       : 'Express ERP Offline AI • $_modelName',
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: textTheme.bodyMedium?.copyWith(
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//               if (_loadingModel || _downloadingModel)
//                 const SizedBox(
//                   width: 18,
//                   height: 18,
//                   child: CircularProgressIndicator(strokeWidth: 2),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 4),
//           SelectableText(
//             _modelStatus,
//             style: textTheme.bodySmall?.copyWith(
//               color: _modelLoaded ? Colors.green.shade700 : Colors.grey.shade700,
//             ),
//           ),
//           if (_downloadingModel) ...[
//             const SizedBox(height: 8),
//             LinearProgressIndicator(
//               value: _downloadProgress > 0 ? _downloadProgress : null,
//             ),
//             const SizedBox(height: 4),
//             Text(
//               _downloadProgress > 0
//                   ? '${(_downloadProgress * 100).toStringAsFixed(1)}%'
//                   : 'Starting download...',
//               style: textTheme.bodySmall,
//             ),
//           ],
//           const SizedBox(height: 10),
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: [
//               if (!_modelLoaded && !_loadingModel && !_downloadingModel)
//                 OutlinedButton.icon(
//                   onPressed: _retryModelSetup,
//                   icon: const Icon(Icons.refresh, size: 18),
//                   label: const Text('Retry Model Setup'),
//                 ),
//               if (_generating)
//                 FilledButton.icon(
//                   onPressed: _stopGeneration,
//                   icon: const Icon(Icons.stop_circle_outlined, size: 18),
//                   label: const Text('Stop'),
//                 ),
//               OutlinedButton.icon(
//                 onPressed: _messages.isEmpty ? null : _clearChat,
//                 icon: const Icon(Icons.delete_outline, size: 18),
//                 label: const Text('Clear Chat'),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildEmptyChat() {
//     return Center(
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.smart_toy_outlined,
//               size: 56,
//               color: appTheme.primary.withOpacity(0.65),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'Express ERP Offline AI',
//               textAlign: TextAlign.center,
//               style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
//             ),
//             const SizedBox(height: 7),
//             Text(
//               _modelLoaded
//                   ? 'Ask anything. Qwen is loaded locally and responses are generated offline.'
//                   : _downloadingModel
//                   ? 'Qwen is being downloaded only for the first setup. Keep the app open until it finishes.'
//                   : 'Qwen will be downloaded automatically if it is not already stored on this device.',
//               textAlign: TextAlign.center,
//               style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMicButton() {
//     return GestureDetector(
//       onLongPressStart: (_) {
//         if (_speechEnabled && !_speechToText.isListening) {
//           _isButtonHeld = true;
//           _startListening();
//         }
//       },
//       onLongPressEnd: (_) {
//         _isButtonHeld = false;
//         _lastWords = '';
//         _stopListening();
//       },
//       child: Container(
//         width: 42,
//         height: 42,
//         margin: const EdgeInsets.only(left: 5),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(8),
//           color: _speechToText.isListening ? appTheme.primary : appTheme.white,
//           border: Border.all(color: appTheme.primary, width: 1.5),
//         ),
//         child: Icon(
//           _speechToText.isListening ? Icons.mic : Icons.mic_none,
//           color: _speechToText.isListening ? appTheme.white : appTheme.primary,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildOpenSuggestionsPanel() {
//     if (!_showOpenSuggestions) {
//       return const SizedBox.shrink();
//     }
//
//     return Container(
//       width: double.infinity,
//       constraints: const BoxConstraints(
//         maxHeight: 250,
//       ),
//       margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
//       decoration: BoxDecoration(
//         color: appTheme.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: appTheme.primary.withOpacity(0.25),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 10,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: ListView.separated(
//         shrinkWrap: true,
//         padding: const EdgeInsets.symmetric(vertical: 4),
//         keyboardDismissBehavior:
//         ScrollViewKeyboardDismissBehavior.manual,
//         itemCount: _openSuggestions.length,
//         separatorBuilder: (_, __) =>
//         const Divider(height: 1),
//         itemBuilder: (context, index) {
//           final menu = _openSuggestions[index];
//
//           return ListTile(
//             dense: true,
//             leading: Icon(
//               Icons.arrow_outward_rounded,
//               color: appTheme.primary,
//             ),
//             title: Text(
//               menu.menuName,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             // subtitle: Text(
//             //   '${menu.moduleName} • ${menu.route}',
//             //   maxLines: 1,
//             //   overflow: TextOverflow.ellipsis,
//             // ),
//             onTap: () => _selectOpenSuggestion(menu),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildInputArea() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.fromLTRB(
//         10,
//         10,
//         10,
//         10 + MediaQuery.of(context).padding.bottom,
//       ),
//       color: const Color.fromRGBO(179, 214, 246, 0.16),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           Expanded(
//             child: CommonTextFieldWidget(
//               controller: askTextController,
//               focusNode: askFocusNode,
//               textAlign: TextAlign.left,
//               hintText: _modelLoaded
//                   ? 'Ask Express ERP AI...'
//                   : _downloadingModel
//                   ? 'Downloading AI model...'
//                   : 'Preparing local AI model...',
//               maxLines: 3,
//               suffixIcon: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   GestureDetector(
//                     onTap: _generating ? null : _sendMessage,
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 5, left: 5),
//                       height: 40,
//                       width: 40,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: _generating ? Colors.grey : appTheme.primary,
//                       ),
//                       child: Center(
//                         child: Icon(
//                           Icons.send,
//                           color: appTheme.white,
//                           size: 24,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               fillColor: appTheme.white,
//               filled: true,
//             ),
//           ),
//           _buildMicButton(),
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//
//     _generationSubscription?.cancel();
//     _speechToText.stop();
//
//     askTextController.removeListener(_onAskTextChanged);
//     askTextController.dispose();
//
//     askFocusNode.removeListener(_onInputFocusChanged);
//     askFocusNode.dispose();
//
//     chatScroll.dispose();
//     _llama.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: 'opm21${widget.fromName}'),
//       body: SafeArea(
//         top: false,
//         child: Column(
//           children: [
//             // Show model setup/status only until Qwen is ready.
//             // After the first download + successful auto-load, this panel disappears.
//             if (!_modelLoaded) _buildAiStatusPanel(),
//             Expanded(
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(horizontal: 5),
//                 decoration: const BoxDecoration(
//                   color: Color.fromRGBO(179, 214, 246, 0.16),
//                 ),
//                 child: _messages.isEmpty
//                     ? _buildEmptyChat()
//                     : ListView.separated(
//                   controller: chatScroll,
//                   keyboardDismissBehavior:
//                   ScrollViewKeyboardDismissBehavior.onDrag,
//                   padding: const EdgeInsets.symmetric(vertical: 10),
//                   itemCount: _messages.length,
//                   separatorBuilder: (_, __) => const SizedBox(height: 10),
//                   itemBuilder: (context, index) {
//                     final message = _messages[index];
//                     if (message.role == 'user') {
//                       return SentMessage(
//                         message: message.text,
//                         time: _formatTime(message.time),
//                       );
//                     }
//
//                     return ReceivedMessage(
//                       message: message.text,
//                       time: _formatTime(message.time),
//                       isGenerating:
//                       _generating && index == _messages.length - 1,
//                     );
//                   },
//                 ),
//               ),
//             ),
//             _buildOpenSuggestionsPanel(),
//             _buildInputArea(),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class SentMessage extends StatelessWidget {
//   const SentMessage({
//     super.key,
//     required this.message,
//     required this.time,
//   });
//
//   final String message;
//   final String time;
//
//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: Alignment.centerRight,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           Container(
//             constraints: const BoxConstraints(maxWidth: 300),
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(15),
//                 topRight: Radius.circular(15),
//                 bottomLeft: Radius.circular(15),
//               ),
//               border: Border.all(
//                 color: Colors.grey.withOpacity(0.4),
//                 width: 0.5,
//               ),
//               color: appTheme.primary,
//             ),
//             child: SelectableText(
//               message,
//               textAlign: TextAlign.left,
//               style: textTheme.bodyMedium?.copyWith(
//                 fontSize: 16,
//                 color: appTheme.white,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             time,
//             style: textTheme.bodySmall?.copyWith(
//               color: Colors.grey,
//               fontSize: 10,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class ReceivedMessage extends StatelessWidget {
//   const ReceivedMessage({
//     super.key,
//     required this.message,
//     required this.time,
//     this.isGenerating = false,
//   });
//
//   final String message;
//   final String time;
//   final bool isGenerating;
//
//   @override
//   Widget build(BuildContext context) {
//     final visibleMessage = message.isEmpty && isGenerating ? 'Thinking...' : message;
//
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             constraints: const BoxConstraints(maxWidth: 330),
//             margin: const EdgeInsets.only(right: 10, left: 10),
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(15),
//                 topRight: Radius.circular(15),
//                 bottomRight: Radius.circular(15),
//               ),
//               border: Border.all(
//                 color: Colors.grey.withOpacity(0.4),
//                 width: 0.5,
//               ),
//               color: appTheme.white,
//             ),
//             child: SelectableText(
//               visibleMessage,
//               style: textTheme.bodyMedium?.copyWith(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           const SizedBox(height: 4),
//           Padding(
//             padding: const EdgeInsets.only(left: 10),
//             child: Text(
//               time,
//               style: textTheme.bodySmall?.copyWith(
//                 color: Colors.grey,
//                 fontSize: 10,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//








import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:llama_flutter_android/llama_flutter_android.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class OpmC21Screen extends StatelessWidget {
  const OpmC21Screen({super.key, required this.fromName});

  static const String routeName = 'OPM-C-21-SCREEN';
  static const String routePath = '/OPM-C-21-SCREEN';

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return OpmC21ScreenBody(fromName: fromName);
  }
}

class OpmC21ScreenBody extends StatefulWidget {
  const OpmC21ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<OpmC21ScreenBody> createState() => _OpmC21ScreenBodyState();
}

class _LocalAiMessage {
  _LocalAiMessage({
    required this.role,
    required this.text,
    DateTime? time,
  }) : time = time ?? DateTime.now();

  final String role;
  String text;
  final DateTime time;
}


class _LocalModelOption {
  const _LocalModelOption({
    required this.id,
    required this.displayName,
    required this.fileName,
    required this.downloadUrl,
    required this.sizeLabel,
    required this.description,
    required this.chatTemplate,
    this.supportsSystemRole = true,
  });

  final String id;
  final String displayName;
  final String fileName;
  final String downloadUrl;
  final String sizeLabel;
  final String description;

  // Never rely on filename auto-detection for chat formatting. A wrong
  // template can make llama.cpp stop immediately with zero visible tokens.
  final String chatTemplate;

  // Gemma chat formatting is more reliable when the system instruction is
  // merged into the first user turn instead of being sent as a separate role.
  final bool supportsSystemRole;
}


class _ErpMenuRoute {
  const _ErpMenuRoute({
    required this.moduleName,
    required this.parentMenuName,
    required this.menuName,
    required this.route,
  });

  final String moduleName;
  final String parentMenuName;
  final String menuName;
  final String route;
}

class _OpmC21ScreenBodyState extends State<OpmC21ScreenBody>
    with WidgetsBindingObserver {
  LlamaController _llama = LlamaController();
  StreamSubscription<String>? _generationSubscription;

  bool _loadingModel = false;
  bool _downloadingModel = false;
  bool _modelLoaded = false;
  bool _generating = false;

  double _downloadProgress = 0;
  String? _modelName;
  String? _modelPath;
  String _modelStatus = 'Checking local AI model...';

  // Fresh install / first-ever model setup always starts with this model.
  // Keeping an explicit ID means changing the menu order later will not change
  // the app's first-time default model.
  static const String _defaultModelId = 'qwen2.5-0.5b';

  static const List<_LocalModelOption> _availableModels = [
    _LocalModelOption(
      id: 'qwen2.5-0.5b',
      displayName: 'Qwen 2.5 0.5B • Default',
      fileName: 'qwen2.5-0.5b-instruct-q4_k_m.gguf',
      downloadUrl:
      'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/'
          'qwen2.5-0.5b-instruct-q4_k_m.gguf?download=true',
      sizeLabel: '~491 MB',
      description: 'First-time default • multilingual • lightweight',
      chatTemplate: 'chatml',
    ),
    _LocalModelOption(
      id: 'qwen3-0.6b-bn',
      displayName: 'Qwen3 0.6B • Bangla',
      fileName: 'Qwen_Qwen3-0.6B-Q4_K_M.gguf',
      downloadUrl:
      'https://huggingface.co/bartowski/Qwen_Qwen3-0.6B-GGUF/resolve/main/'
          'Qwen_Qwen3-0.6B-Q4_K_M.gguf?download=true',
      sizeLabel: '~484 MB',
      description: 'Bengali + multilingual • recommended',
      chatTemplate: 'chatml',
    ),
    _LocalModelOption(
      id: 'gemma3-270m-bn',
      displayName: 'Gemma 3 270M • Bangla',
      fileName: 'gemma-3-270m-it-q4_k_m.gguf',
      downloadUrl:
      'https://huggingface.co/gguf-org/gemma-3-270m-it-gguf/resolve/main/'
          'gemma-3-270m-it-q4_k_m.gguf?download=true',
      sizeLabel: '~253 MB',
      description: 'Bangla + multilingual • fastest',
      chatTemplate: 'gemma',
      supportsSystemRole: false,
    ),
    _LocalModelOption(
      id: 'gemma3-1b-bn',
      displayName: 'Gemma 3 1B • Bangla',
      fileName: 'gemma-3-1b-it-Q4_K_M.gguf',
      downloadUrl:
      'https://huggingface.co/ggml-org/gemma-3-1b-it-GGUF/resolve/main/'
          'gemma-3-1b-it-Q4_K_M.gguf?download=true',
      sizeLabel: '~806 MB',
      description: 'Bangla + multilingual • balanced',
      chatTemplate: 'gemma',
      supportsSystemRole: false,
    ),
    _LocalModelOption(
      id: 'qwen3-1.7b-bn',
      displayName: 'Qwen3 1.7B • Bangla',
      fileName: 'Qwen_Qwen3-1.7B-Q4_K_M.gguf',
      downloadUrl:
      'https://huggingface.co/bartowski/Qwen_Qwen3-1.7B-GGUF/resolve/main/'
          'Qwen_Qwen3-1.7B-Q4_K_M.gguf?download=true',
      sizeLabel: '~1.28 GB',
      description: 'Bengali + multilingual • best quality here',
      chatTemplate: 'chatml',
    ),
    _LocalModelOption(
      id: 'qwen2.5-1.5b',
      displayName: 'Qwen 2.5 1.5B',
      fileName: 'qwen2.5-1.5b-instruct-q4_k_m.gguf',
      downloadUrl:
      'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/'
          'qwen2.5-1.5b-instruct-q4_k_m.gguf?download=true',
      sizeLabel: '~1.12 GB',
      description: 'Multilingual • stronger fallback',
      chatTemplate: 'chatml',
    ),
  ];

  late _LocalModelOption _selectedModel;
  final Set<String> _downloadedModelIds = <String>{};

  _LocalModelOption get _defaultModel {
    return _availableModels.firstWhere(
          (model) => model.id == _defaultModelId,
    );
  }

  late final AppConfig _config;
  late final String _baseUrl;

  final List<_ErpMenuRoute> _userMenuRoutes = [];
  bool _userMenuLoading = false;
  bool _userMenuLoaded = false;
  String _userMenuError = '';

  bool _showOpenSuggestions = false;
  List<_ErpMenuRoute> _openSuggestions = [];

  double _lastKeyboardInset = 0;

  late final TextEditingController askTextController;
  late final FocusNode askFocusNode;
  late final ScrollController chatScroll;
  final List<_LocalAiMessage> _messages = [];

  // Raw model output is kept separately so <think>/<analysis> reasoning
  // never appears in the chat UI. Only the final answer is shown.
  String _rawAssistantBuffer = '';

  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  bool _isButtonHeld = false;
  String _lastWords = '';

  // static const String _normalSystemPrompt =
  //     'You are Express ERP Offline AI Assistant for PRAN-RFL ERP. '
  //     'You run entirely on the user\'s phone. '
  //     'Answer ordinary harmless questions directly from your pretrained knowledge. '
  //     'You do not have internet access, live browsing, or automatic access to live ERP/Oracle transaction data. '
  //     'Never claim that you searched the internet or queried live ERP transaction data unless such data is explicitly supplied in the prompt. '
  //     'Reply in the same language as the user. '
  //     'If the user writes in Bengali/Bangla script, always answer naturally in Bengali script unless they explicitly request another language. '
  //     'If the user writes Banglish or romanized Bengali, understand it as Bengali and normally answer in Bengali script unless they ask for English. '
  //     'Keep ERP codes, route names, item codes, API names, SQL identifiers, and technical identifiers unchanged when translating would make them inaccurate. '
  //     'Keep answers clear and useful. '
  //     'Page navigation is controlled by the app, not by you. '
  //     'Never output OPEN_PAGE markers and never claim that you opened or navigated to a page.';


  static const String _normalSystemPrompt =
      'You are a friendly Express ERP AI Assistant for PRAN-RFL ERP. '
      'You run entirely on the user\'s phone. '

  // LANGUAGE RULE
      'Always reply in the same language and writing style as the user\'s latest message. '
      'If the user writes in English, reply only in English. '
      'If the user writes in Bengali script, reply in Bengali script. '
      'If the user writes Bangla using English/Latin letters (Banglish), reply in Banglish using English/Latin letters. '
      'If the user writes in another supported language, reply in that same language. '
      'Do not automatically translate the user\'s language into Bengali or English. '
      'Keep technical terms, API names, route names, item codes, SQL identifiers, '
      'menu names, and ERP identifiers unchanged when appropriate. '

      'Answer ordinary harmless questions directly from your pretrained knowledge. '
      'You do not have internet access, live browsing, or automatic access to '
      'live ERP/Oracle transaction data. '
      'Never claim that you searched the internet or queried live ERP transaction '
      'data unless such data is explicitly supplied in the prompt. '
      'Keep answers clear and useful. '
      'Do not reveal chain-of-thought, hidden reasoning, scratch work, or thinking. '
      'Return only the final answer intended for the user. '
      'Page navigation is controlled by the app, not by you. '
      'Never output OPEN_PAGE markers and never claim that you opened or navigated to a page.';

  @override
  void initState() {
    super.initState();
    _selectedModel = _defaultModel;
    WidgetsBinding.instance.addObserver(this);

    askTextController = TextEditingController();
    askTextController.addListener(_onAskTextChanged);

    askFocusNode = FocusNode();
    askFocusNode.addListener(_onInputFocusChanged);

    chatScroll = ScrollController();

    // Use the currently selected PRAN/RFL/environment base URL.
    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    debugPrint('AI BASE URL => $_baseUrl');

    _initializeSpeech();
    _loadUserMenu();

    // Model startup flow:
    // 1) scan app-private storage for already-downloaded GGUF models
    // 2) if the user has selected a model before, restore that model
    // 3) on the first-ever run (no selected_model.txt), force Qwen 2.5 0.5B
    // 4) if the chosen model is missing, download it; otherwise reuse it
    // 5) load/connect the chosen model automatically
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _refreshDownloadedModels();

      final initialModel = await _readLastSelectedModel();
      if (!mounted) return;

      setState(() {
        _selectedModel = initialModel;
        _modelName = initialModel.displayName;
      });

      await _prepareAndLoadModel(initialModel, autoLoad: true);
    });
  }

  Uri _u(
      String path, {
        Map<String, dynamic>? query,
      }) {
    final safePath = path.startsWith('/') ? path : '/$path';
    var uri = Uri.parse('$_baseUrl$safePath');

    if (query != null && query.isNotEmpty) {
      uri = uri.replace(
        queryParameters: query.map(
              (key, value) => MapEntry(
            key,
            value?.toString() ?? '',
          ),
        ),
      );
    }

    return uri;
  }

  /// AppConfig.baseUrl can be either:
  ///   https://host:port
  /// or
  ///   https://host:port/ords/rpro
  ///
  /// This prevents accidental URLs like:
  ///   .../ords/rpro/ords/rpro/batch/usermenu
  Uri _getUserMenuUri() {
    final base = _baseUrl.replaceAll(RegExp(r'/+$'), '');
    final lower = base.toLowerCase();

    final fullUrl = lower.endsWith('/ords/rpro')
        ? '$base/batch/usermenu'
        : '$base/ords/rpro/batch/usermenu';

    return Uri.parse(fullUrl);
  }

  Future<Directory> _getModelDirectory() async {
    final appDir = await getApplicationSupportDirectory();
    final modelDir =
    Directory('${appDir.path}${Platform.pathSeparator}ai_models');

    if (!await modelDir.exists()) {
      await modelDir.create(recursive: true);
    }

    return modelDir;
  }

  Future<File> _modelFileFor(_LocalModelOption model) async {
    final modelDir = await _getModelDirectory();
    return File(
      '${modelDir.path}${Platform.pathSeparator}${model.fileName}',
    );
  }

  Future<File> _selectedModelMarkerFile() async {
    final modelDir = await _getModelDirectory();
    return File(
      '${modelDir.path}${Platform.pathSeparator}selected_model.txt',
    );
  }

  Future<_LocalModelOption> _readLastSelectedModel() async {
    try {
      final marker = await _selectedModelMarkerFile();

      // First-ever AI setup: no previous user choice exists yet.
      // Force Qwen 2.5 0.5B as the initial model.
      if (!await marker.exists()) {
        return _defaultModel;
      }

      final savedId = (await marker.readAsString()).trim();

      for (final model in _availableModels) {
        if (model.id == savedId) {
          return model;
        }
      }
    } catch (e) {
      debugPrint('Could not restore selected model: $e');
    }

    // Invalid/unknown saved ID also falls back safely to Qwen 2.5 0.5B.
    return _defaultModel;
  }

  Future<void> _saveLastSelectedModel(_LocalModelOption model) async {
    try {
      final marker = await _selectedModelMarkerFile();
      await marker.writeAsString(model.id, flush: true);
    } catch (e) {
      debugPrint('Could not save selected model: $e');
    }
  }

  Future<bool> _isValidModelFile(File file) async {
    RandomAccessFile? raf;

    try {
      if (!await file.exists()) return false;

      // A valid model must be a real GGUF file, not an HTML error page,
      // redirect response, or a tiny/partial download.
      final size = await file.length();
      if (size < 1024 * 1024) {
        debugPrint('Invalid GGUF file size: $size bytes');
        return false;
      }

      raf = await file.open(mode: FileMode.read);
      final header = await raf.read(4);

      return header.length == 4 &&
          header[0] == 0x47 &&
          header[1] == 0x47 &&
          header[2] == 0x55 &&
          header[3] == 0x46;
    } catch (e) {
      debugPrint('Model validation error: $e');
      return false;
    } finally {
      try {
        await raf?.close();
      } catch (_) {}
    }
  }

  Future<void> _refreshDownloadedModels() async {
    final downloaded = <String>{};

    for (final model in _availableModels) {
      final file = await _modelFileFor(model);
      if (await _isValidModelFile(file)) {
        downloaded.add(model.id);
      }
    }

    if (!mounted) return;

    setState(() {
      _downloadedModelIds
        ..clear()
        ..addAll(downloaded);
    });
  }

  Future<void> _onModelSelected(_LocalModelOption model) async {
    if (_generating) {
      _showSnackBar('Stop the current response before changing the model.');
      return;
    }

    if (_loadingModel || _downloadingModel) {
      _showSnackBar('A model is already loading or downloading.');
      return;
    }

    if (_modelLoaded && _selectedModel.id == model.id) {
      _showSnackBar('${model.displayName} is already connected.');
      return;
    }

    await _prepareAndLoadModel(model);
  }

  Future<void> _prepareAndLoadModel(
      _LocalModelOption model, {
        bool autoLoad = false,
      }) async {
    if (_loadingModel || _downloadingModel) return;

    try {
      if (mounted) {
        setState(() {
          _selectedModel = model;
          _modelName = model.displayName;
          _modelLoaded = false;
          _loadingModel = true;
          _modelStatus = 'Checking ${model.displayName}...';
        });
      }

      final modelFile = await _modelFileFor(model);
      _modelPath = modelFile.path;

      final alreadyDownloaded = await _isValidModelFile(modelFile);

      if (alreadyDownloaded) {
        if (mounted) {
          setState(() {
            _downloadedModelIds.add(model.id);
            _modelStatus = autoLoad
                ? '${model.displayName} found • loading automatically...'
                : '${model.displayName} found • connecting...';
          });
        }

        // Keep the page locked while switching so a message cannot be sent
        // through the previously connected model during the handoff.
        await Future<void>.delayed(const Duration(milliseconds: 250));

        if (mounted) {
          setState(() {
            _loadingModel = false;
          });
        }

        await _loadModelFromPath(model, modelFile.path);
        return;
      }

      // Delete a corrupt/stale final file. Incomplete downloads are kept only
      // as ".part" and are never treated as installed models.
      if (await modelFile.exists()) {
        await modelFile.delete();
      }

      if (mounted) {
        setState(() {
          _loadingModel = false;
        });
      }

      await _downloadModel(model, modelFile);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await _loadModelFromPath(model, modelFile.path);
    } catch (e, stackTrace) {
      debugPrint('AI model setup error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _loadingModel = false;
        _downloadingModel = false;
        _modelLoaded = false;
        _downloadProgress = 0;
        _modelStatus = 'AI model setup failed';
      });

      _showSnackBar('AI model setup error: $e');
    }
  }

  Future<void> _downloadModel(
      _LocalModelOption model,
      File targetFile,
      ) async {
    final tempFile = File('${targetFile.path}.part');

    if (await tempFile.exists()) {
      await tempFile.delete();
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);

    IOSink? sink;

    try {
      if (mounted) {
        setState(() {
          _downloadingModel = true;
          _modelLoaded = false;
          _downloadProgress = 0;
          _modelName = model.displayName;
          _modelStatus =
          'Downloading ${model.displayName} • ${model.sizeLabel}';
        });
      }

      final request = await client.getUrl(Uri.parse(model.downloadUrl));
      request.followRedirects = true;
      request.maxRedirects = 10;

      final response = await request.close();

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Model download failed with HTTP ${response.statusCode}',
        );
      }

      final totalBytes = response.contentLength;
      var receivedBytes = 0;
      var lastUiUpdate = DateTime.fromMillisecondsSinceEpoch(0);

      sink = tempFile.openWrite();

      await for (final chunk in response) {
        sink.add(chunk);
        receivedBytes += chunk.length;

        final now = DateTime.now();

        if (mounted &&
            now.difference(lastUiUpdate) >=
                const Duration(milliseconds: 150)) {
          final progress =
          totalBytes > 0 ? receivedBytes / totalBytes : 0.0;

          setState(() {
            _downloadProgress = progress.clamp(0.0, 1.0);
            _modelStatus = totalBytes > 0
                ? 'Downloading ${model.displayName} • '
                '${(_downloadProgress * 100).toStringAsFixed(1)}%'
                : 'Downloading ${model.displayName} • '
                '${(receivedBytes / 1024 / 1024).toStringAsFixed(0)} MB';
          });

          lastUiUpdate = now;
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (!await _isValidModelFile(tempFile)) {
        throw Exception(
          'Downloaded file is incomplete or not a valid GGUF model.',
        );
      }

      if (await targetFile.exists()) {
        await targetFile.delete();
      }

      await tempFile.rename(targetFile.path);

      if (!mounted) return;

      setState(() {
        _downloadedModelIds.add(model.id);
        _downloadingModel = false;
        _downloadProgress = 1;
        _modelStatus = 'Download complete • loading ${model.displayName}...';
      });
    } catch (_) {
      try {
        await sink?.close();
      } catch (_) {}

      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _loadModelFromPath(
      _LocalModelOption model,
      String path,
      ) async {
    if (_loadingModel) return;

    final modelFile = File(path);

    try {
      final valid = await _isValidModelFile(modelFile);

      if (!valid) {
        throw Exception(
          'Saved ${model.displayName} file is missing, incomplete, '
              'or not a valid GGUF file.',
        );
      }

      debugPrint('Express ERP local model: ${model.displayName}');
      debugPrint('Express ERP local model path: $path');
      debugPrint('Express ERP model bytes: ${await modelFile.length()}');

      if (mounted) {
        setState(() {
          _loadingModel = true;
          _downloadingModel = false;
          _modelLoaded = false;
          _selectedModel = model;
          _modelName = model.displayName;
          _modelPath = path;
          _modelStatus = 'Preparing ${model.displayName}...';
        });
      }

      await _generationSubscription?.cancel();
      _generationSubscription = null;

      // Model switching must always start from a fresh native controller.
      try {
        await _llama.stop();
      } catch (_) {}

      try {
        await _llama.dispose();
      } catch (_) {}

      _llama = LlamaController();

      final gpu = await _llama.detectGpu();
      final recommendedLayers = gpu.recommendedGpuLayers;

      if (!mounted) return;

      setState(() {
        _modelStatus = recommendedLayers > 0
            ? 'Loading ${model.displayName} with GPU acceleration...'
            : 'Loading ${model.displayName} on CPU...';
      });

      try {
        await _llama.loadModel(
          modelPath: path,
          threads: 4,
          contextSize: 4096,
          gpuLayers: recommendedLayers,
        );
      } catch (gpuError, gpuStack) {
        if (recommendedLayers <= 0) rethrow;

        debugPrint('GPU model load failed: $gpuError');
        debugPrintStack(stackTrace: gpuStack);

        if (mounted) {
          setState(() {
            _modelStatus = 'GPU load failed • retrying on CPU...';
          });
        }

        try {
          await _llama.dispose();
        } catch (_) {}

        _llama = LlamaController();

        await _llama.loadModel(
          modelPath: path,
          threads: 4,
          contextSize: 4096,
          gpuLayers: 0,
        );
      }

      if (!mounted) return;

      setState(() {
        _loadingModel = false;
        _downloadingModel = false;
        _modelLoaded = true;
        _downloadProgress = 0;
        _downloadedModelIds.add(model.id);
        _modelStatus = 'Ready • ${model.displayName} connected';
      });

      await _saveLastSelectedModel(model);

      _showSnackBar('${model.displayName} connected.');
    } catch (e, stackTrace) {
      debugPrint('Express ERP model load error: $e');
      debugPrintStack(stackTrace: stackTrace);

      try {
        await _llama.dispose();
      } catch (_) {}

      _llama = LlamaController();

      if (!mounted) return;

      setState(() {
        _loadingModel = false;
        _downloadingModel = false;
        _modelLoaded = false;
        _modelStatus = 'Model load failed: $e';
      });

      _showSnackBar('Model load error: $e');
    }
  }

  Future<void> _retryModelSetup() async {
    if (_loadingModel || _downloadingModel) return;
    await _prepareAndLoadModel(_selectedModel);
  }

  Widget _buildModelMenuButton() {
    final busy = _loadingModel || _downloadingModel || _generating;

    return PopupMenuButton<String>(
      tooltip: 'Choose Bangla AI model',
      enabled: !busy,
      icon: Icon(
        Icons.more_vert,
        color: appTheme.white,
      ),
      onSelected: (modelId) {
        for (final model in _availableModels) {
          if (model.id == modelId) {
            _onModelSelected(model);
            break;
          }
        }
      },
      itemBuilder: (context) {
        return _availableModels.map((model) {
          final isSelected =
              _modelLoaded && _selectedModel.id == model.id;
          final isDownloaded =
          _downloadedModelIds.contains(model.id);

          return PopupMenuItem<String>(
            value: model.id,
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : isDownloaded
                        ? Icons.download_done
                        : Icons.cloud_download_outlined,
                    size: 20,
                    color: isSelected ? appTheme.primary : null,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        model.displayName,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isSelected
                            ? 'Connected • ${model.sizeLabel}'
                            : isDownloaded
                            ? 'Downloaded • tap to connect'
                            : '${model.description} • ${model.sizeLabel}',
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
    );
  }

  PreferredSizeWidget _buildAppBarWithModelMenu() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CommonAppBar(appBartitle: 'opm21${widget.fromName}'),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 2),
              child: _buildModelMenuButton(),
            ),
          ),
        ],
      ),
    );
  }


  // ===========================================================================
  // Dynamic AI -> ERP page navigation
  // ===========================================================================

  static final RegExp _aiNavigationMarker = RegExp(
    r'\[\[OPEN_PAGE:([A-Z0-9-]+)\]\]',
    caseSensitive: false,
  );

  Future<void> _loadUserMenu() async {
    if (_userMenuLoading) return;

    if (mounted) {
      setState(() {
        _userMenuLoading = true;
        _userMenuError = '';
      });
    }

    try {
      final loggedUser =
          context.read<LoggedUserInfoCubit>().state.userInfoModel;

      if (loggedUser == null) {
        throw Exception('Logged user information is not available.');
      }

      final userId = loggedUser.userId.toString();

      final userMenuUri = _getUserMenuUri();

      debugPrint('AI BASE URL => $_baseUrl');
      debugPrint('AI USER MENU URI => $userMenuUri');

      final response = await http
          .post(
        userMenuUri,
        headers: const {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'userid': userId,
        }),
      )
          .timeout(const Duration(seconds: 25));

      debugPrint('AI USER MENU STATUS => ${response.statusCode}');

      if (response.statusCode != 200) {
        debugPrint(
          'AI USER MENU ERROR BODY => '
              '${response.body.length > 500 ? response.body.substring(0, 500) : response.body}',
        );

        throw HttpException(
          'User menu API returned HTTP ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid user menu response.');
      }

      final statusCode =
      int.tryParse(decoded['status_code']?.toString() ?? '');

      if (statusCode != null && statusCode != 200) {
        throw Exception(
          decoded['message']?.toString() ?? 'User menu request failed.',
        );
      }

      final parsedMenus = <_ErpMenuRoute>[];
      final modules = decoded['user_menu_items'];

      if (modules is List) {
        for (final moduleValue in modules) {
          if (moduleValue is! Map) continue;

          final module = Map<String, dynamic>.from(moduleValue);
          final moduleName =
              module['module_name']?.toString().trim() ?? '';

          final parentMenus = module['user_pmenu_items'];

          if (parentMenus is! List) continue;

          for (final parentValue in parentMenus) {
            if (parentValue is! Map) continue;

            final parent = Map<String, dynamic>.from(parentValue);
            final parentName =
                parent['MENU_NAME']?.toString().trim() ?? '';

            final childMenus = parent['user_cmenu_items'];

            if (childMenus is! List) continue;

            for (final childValue in childMenus) {
              if (childValue is! Map) continue;

              final child = Map<String, dynamic>.from(childValue);
              final menuName =
                  child['MENU_NAME']?.toString().trim() ?? '';
              final route =
                  child['LINK_ADDRS']?.toString().trim() ?? '';

              if (menuName.isEmpty || route.isEmpty) continue;

              parsedMenus.add(
                _ErpMenuRoute(
                  moduleName: moduleName,
                  parentMenuName: parentName,
                  menuName: menuName,
                  route: route.toUpperCase(),
                ),
              );
            }
          }
        }
      }

      final uniqueByRoute = <String, _ErpMenuRoute>{};

      for (final menu in parsedMenus) {
        uniqueByRoute.putIfAbsent(menu.route, () => menu);
      }

      if (!mounted) return;

      setState(() {
        _userMenuRoutes
          ..clear()
          ..addAll(uniqueByRoute.values);

        _userMenuLoading = false;
        _userMenuLoaded = true;
        _userMenuError = '';
      });

      debugPrint(
        'Express ERP AI: ${_userMenuRoutes.length} permitted pages loaded.',
      );
    } catch (e, stackTrace) {
      debugPrint('Express ERP user menu error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _userMenuLoading = false;
        _userMenuLoaded = false;
        _userMenuError = e.toString();
      });
    }
  }

  bool _looksLikeNavigationRequest(String value) {
    final text = value.toLowerCase();

    const navigationWords = <String>[
      'open ',
      'open koro',
      'open kor',
      'go to',
      'goto',
      'navigate',
      'take me',
      'take me to',
      'take to',
      'bring me',
      'bring me to',
      'bring to',
      'bring me into',
      'bring me on',
      'page e jao',
      'page a jao',
      'page e nao',
      'page a nao',
      'page e nia jao',
      'page a nia jao',
      'page e niye jao',
      'page a niye jao',
      'screen e jao',
      'screen a jao',
      'form e jao',
      'form a jao',
      'dhuko',
      'khulo',
      'খুলো',
      'ওপেন',
      'নিয়ে যাও',
      'নিয়া যাও',
      'যাও',
    ];

    return navigationWords.any(text.contains);
  }

  String _normalizeMenuText(String value) {
    return value
        .toLowerCase()
        .replaceAll('&', ' and ')
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Set<String> _menuTokens(String value) {
    const ignored = <String>{
      'open',
      'koro',
      'kor',
      'page',
      'screen',
      'form',
      'go',
      'to',
      'take',
      'bring',
      'me',
      'into',
      'on',
      'navigate',
      'jao',
      'nao',
      'nia',
      'niye',
      'the',
      'please',
      'amar',
      'amake',
      'e',
      'a',
      'c',
    };

    return _normalizeMenuText(value)
        .split(' ')
        .where(
          (token) =>
      token.isNotEmpty &&
          token.length > 1 &&
          !ignored.contains(token),
    )
        .toSet();
  }

  double _menuMatchScore(
      String userText,
      _ErpMenuRoute menu,
      ) {
    final query = _normalizeMenuText(userText);
    final menuName = _normalizeMenuText(menu.menuName);
    final route = _normalizeMenuText(menu.route);
    final module = _normalizeMenuText(menu.moduleName);
    final parent = _normalizeMenuText(menu.parentMenuName);

    var score = 0.0;

    if (route.isNotEmpty && query.contains(route)) {
      score += 1000;
    }

    if (menuName.isNotEmpty && query.contains(menuName)) {
      score += 700 + menuName.length;
    }

    if (query == menuName) {
      score += 1000;
    }

    final queryTokens = _menuTokens(userText);
    final menuTokens = _menuTokens(
      '${menu.menuName} ${menu.moduleName} ${menu.parentMenuName}',
    );

    if (queryTokens.isNotEmpty && menuTokens.isNotEmpty) {
      final overlap =
          queryTokens.intersection(menuTokens).length;

      score += overlap * 80;
      score += (overlap / menuTokens.length) * 120;
      score += (overlap / queryTokens.length) * 180;
    }

    if (module.isNotEmpty && query.contains(module)) {
      score += 40;
    }

    if (parent.isNotEmpty && query.contains(parent)) {
      score += 30;
    }

    return score;
  }

  List<_ErpMenuRoute> _rankMenuCandidates(
      String userText, {
        int limit = 8,
      }) {
    final scored = _userMenuRoutes
        .map(
          (menu) => MapEntry(
        menu,
        _menuMatchScore(userText, menu),
      ),
    )
        .where((entry) => entry.value > 0)
        .toList()
      ..sort(
            (a, b) => b.value.compareTo(a.value),
      );

    return scored
        .take(limit)
        .map((entry) => entry.key)
        .toList();
  }

  _ErpMenuRoute? _findConfidentDirectMenu(
      String userText,
      ) {
    if (!_looksLikeNavigationRequest(userText) ||
        _userMenuRoutes.isEmpty) {
      return null;
    }

    final query = _normalizeMenuText(userText);

    for (final menu in _userMenuRoutes) {
      final route = _normalizeMenuText(menu.route);

      if (route.isNotEmpty && query.contains(route)) {
        return menu;
      }
    }

    final exactNameMatches = _userMenuRoutes
        .where(
          (menu) {
        final name = _normalizeMenuText(menu.menuName);
        return name.isNotEmpty && query.contains(name);
      },
    )
        .toList()
      ..sort(
            (a, b) => _normalizeMenuText(b.menuName)
            .length
            .compareTo(
          _normalizeMenuText(a.menuName).length,
        ),
      );

    if (exactNameMatches.isNotEmpty) {
      return exactNameMatches.first;
    }

    final scored = _userMenuRoutes
        .map(
          (menu) => MapEntry(
        menu,
        _menuMatchScore(userText, menu),
      ),
    )
        .toList()
      ..sort(
            (a, b) => b.value.compareTo(a.value),
      );

    if (scored.isEmpty || scored.first.value < 180) {
      return null;
    }

    if (scored.length == 1) {
      return scored.first.key;
    }

    final difference =
        scored.first.value - scored[1].value;

    if (difference >= 90) {
      return scored.first.key;
    }

    return null;
  }

  String _buildUserMenuPrompt(String userText) {
    if (!_looksLikeNavigationRequest(userText)) {
      return '';
    }

    if (!_userMenuLoaded || _userMenuRoutes.isEmpty) {
      return '''
USER MENU CATALOG:
The ERP user menu could not be loaded.
Do not output any OPEN_PAGE marker.
Tell the user that page navigation is temporarily unavailable.
''';
    }

    final candidates =
    _rankMenuCandidates(userText, limit: 10);

    if (candidates.isEmpty) {
      return '''
USER MENU CATALOG:
No permitted ERP page closely matched the user's navigation request.
Do not invent a route and do not output an OPEN_PAGE marker.
Ask the user to provide the page/menu name more specifically.
''';
    }

    final buffer = StringBuffer()
      ..writeln()
      ..writeln(
        'USER MENU CATALOG '
            '(pages permitted for this logged-in user):',
      );

    for (final menu in candidates) {
      buffer.writeln(
        '- Menu: ${menu.menuName} | '
            'Module: ${menu.moduleName} | '
            'Parent: ${menu.parentMenuName} | '
            'Route: ${menu.route}',
      );
    }

    buffer
      ..writeln('Choose ONLY from the routes above.')
      ..writeln(
        'If exactly one page clearly satisfies the request, '
            'end the response with [[OPEN_PAGE:ROUTE]].',
      )
      ..writeln(
        'If two or more pages are plausible, ask which page '
            'the user wants and do not output an OPEN_PAGE marker.',
      );

    return buffer.toString();
  }

  _ErpMenuRoute? _menuByRoute(String route) {
    final normalized = route.toUpperCase();

    for (final menu in _userMenuRoutes) {
      if (menu.route.toUpperCase() == normalized) {
        return menu;
      }
    }

    return null;
  }

  Future<void> _navigateToAiMenu(
      _ErpMenuRoute menu,
      ) async {
    if (!mounted) return;

    final routePath = menu.route.startsWith('/')
        ? menu.route
        : '/${menu.route}';

    try {
      await context.push(
        routePath,
        extra: menu.menuName,
      );
    } catch (pathError) {
      debugPrint(
        'AI path navigation failed '
            '(${menu.menuName} -> $routePath): $pathError',
      );

      try {
        await context.pushNamed(
          menu.route,
          extra: menu.menuName,
        );
      } catch (namedError) {
        debugPrint(
          'AI named navigation failed '
              '(${menu.menuName} -> ${menu.route}): $namedError',
        );

        if (mounted) {
          _showSnackBar(
            'Menu "${menu.menuName}" is available for the user, '
                'but its route (${menu.route}) is not registered in this app build.',
          );
        }
      }
    }
  }

  _ErpMenuRoute? _extractAndRemoveNavigationMarker() {
    if (_messages.isEmpty ||
        _messages.last.role != 'assistant') {
      return null;
    }

    final raw = _messages.last.text;
    final match = _aiNavigationMarker.firstMatch(raw);

    if (match == null) return null;

    final requestedRoute =
    match.group(1)?.toUpperCase();

    final cleaned = raw
        .replaceAll(_aiNavigationMarker, '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    final menu = requestedRoute == null
        ? null
        : _menuByRoute(requestedRoute);

    if (menu == null) {
      _messages.last.text = cleaned.isEmpty
          ? 'I could not find that page in your permitted ERP menu.'
          : cleaned;
      return null;
    }

    _messages.last.text = cleaned.isEmpty
        ? 'Opening ${menu.menuName}...'
        : cleaned;

    return menu;
  }

  bool _isBadAssistantReply(String text) {
    final value = text.toLowerCase();
    return value.contains("i'm sorry") ||
        value.contains('i apologize') ||
        value.contains("can't assist") ||
        value.contains('cannot assist') ||
        value.contains("don't understand") ||
        value.contains('do not understand') ||
        value.contains('please provide more context') ||
        value.startsWith('error:');
  }

  List<_LocalAiMessage> _cleanRecentHistory(List<_LocalAiMessage> history) {
    final clean = <_LocalAiMessage>[];

    for (var i = 0; i + 1 < history.length; i += 2) {
      final user = history[i];
      final assistant = history[i + 1];

      if (user.role != 'user' || assistant.role != 'assistant') continue;
      if (assistant.text.trim().isEmpty) continue;
      if (_isBadAssistantReply(assistant.text)) continue;

      clean.add(user);
      clean.add(assistant);
    }

    if (clean.length > 4) {
      return clean.sublist(clean.length - 4);
    }
    return clean;
  }


  @override
  void didChangeMetrics() {
    super.didChangeMetrics();

    final views =
        WidgetsBinding.instance.platformDispatcher.views;

    if (views.isEmpty) return;

    final view = views.first;
    final keyboardInset =
        view.viewInsets.bottom / view.devicePixelRatio;

    final keyboardOpened =
        keyboardInset > 0 && _lastKeyboardInset <= 0;

    final keyboardGrowing =
        keyboardInset > _lastKeyboardInset;

    _lastKeyboardInset = keyboardInset;

    if (keyboardOpened || keyboardGrowing) {
      _scrollChatAboveKeyboard();
    }
  }

  void _onInputFocusChanged() {
    if (askFocusNode.hasFocus) {
      _scrollChatAboveKeyboard();
    }
  }

  void _scrollChatAboveKeyboard() {
    // Android keyboard opening is animated. Scroll a few times while the
    // viewport is shrinking so the latest messages remain above the keyboard.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });

    Future<void>.delayed(
      const Duration(milliseconds: 120),
          () {
        if (mounted) _scrollToBottom();
      },
    );

    Future<void>.delayed(
      const Duration(milliseconds: 320),
          () {
        if (mounted) _scrollToBottom();
      },
    );
  }

  void _onAskTextChanged() {
    if (!mounted) return;

    final raw = askTextController.text;
    final value = raw.trim();
    final lower = value.toLowerCase();

    // Only the exact word "open" should always show the ERP suggestion list.
    if (lower == 'open') {
      if (!_userMenuLoaded || _userMenuRoutes.isEmpty) {
        if (_showOpenSuggestions || _openSuggestions.isNotEmpty) {
          setState(() {
            _showOpenSuggestions = false;
            _openSuggestions = [];
          });
        }
        return;
      }

      final sortedMenus = List<_ErpMenuRoute>.from(_userMenuRoutes)
        ..sort(
              (a, b) => a.menuName
              .toLowerCase()
              .compareTo(b.menuName.toLowerCase()),
        );

      setState(() {
        _showOpenSuggestions = true;
        _openSuggestions = sortedMenus.take(8).toList();
      });
      return;
    }

    // For "open something", only show suggestions when "something"
    // actually resembles an ERP page/menu name. Example:
    //   open bat -> show Batch Close / Batch Release...
    //   open the eye -> no page suggestions; treat as normal chat.
    if (lower.startsWith('open ') &&
        _userMenuLoaded &&
        _userMenuRoutes.isNotEmpty) {
      final query = value.substring(4).trim();

      if (query.isNotEmpty) {
        final matches = _findMenuSuggestionsForText(
          query,
          limit: 8,
        );

        if (matches.isNotEmpty) {
          setState(() {
            _showOpenSuggestions = true;
            _openSuggestions = matches;
          });
          return;
        }
      }
    }

    if (_showOpenSuggestions || _openSuggestions.isNotEmpty) {
      setState(() {
        _showOpenSuggestions = false;
        _openSuggestions = [];
      });
    }
  }

  void _selectOpenSuggestion(_ErpMenuRoute menu) {
    final autoText = 'open ${menu.menuName}';

    askTextController.text = autoText;
    askTextController.selection = TextSelection.collapsed(
      offset: autoText.length,
    );

    setState(() {
      _showOpenSuggestions = false;
      _openSuggestions = [];
    });

    askFocusNode.requestFocus();
  }

  List<_ErpMenuRoute> _findMenuSuggestionsForText(
      String value, {
        int limit = 8,
      }) {
    final query = _normalizeMenuText(value);

    if (query.isEmpty || _userMenuRoutes.isEmpty) {
      return const [];
    }

    final queryTokens = _menuTokens(value);

    final scored = <MapEntry<_ErpMenuRoute, double>>[];

    for (final menu in _userMenuRoutes) {
      final menuName = _normalizeMenuText(menu.menuName);
      final module = _normalizeMenuText(menu.moduleName);
      final parent = _normalizeMenuText(menu.parentMenuName);
      final route = _normalizeMenuText(menu.route);

      var score = 0.0;

      // Strong direct text matches.
      if (menuName == query) {
        score += 1000;
      } else if (menuName.startsWith(query)) {
        score += 700;
      } else if (menuName.contains(query)) {
        score += 500;
      } else if (query.contains(menuName)) {
        score += 450;
      }

      if (route == query || route.contains(query)) {
        score += 800;
      }

      // Token overlap helps partial names such as "batch clo".
      if (queryTokens.isNotEmpty) {
        final menuTokens = _menuTokens(
          '${menu.menuName} ${menu.moduleName} ${menu.parentMenuName}',
        );

        final overlap =
            queryTokens.intersection(menuTokens).length;

        if (overlap > 0) {
          score += overlap * 120;
          score += (overlap / queryTokens.length) * 140;
        }
      }

      // Module/parent alone should be weak, not enough to hijack normal chat.
      if (module == query || parent == query) {
        score += 80;
      }

      // Require a meaningful page-name/route style match.
      if (score >= 180) {
        scored.add(MapEntry(menu, score));
      }
    }

    scored.sort(
          (a, b) => b.value.compareTo(a.value),
    );

    return scored
        .take(limit)
        .map((entry) => entry.key)
        .toList();
  }

  String? _extractExplicitNavigationTarget(String userText) {
    final value = userText.trim();
    final lower = value.toLowerCase();

    const prefixes = <String>[
      'open ',
      'go to ',
      'goto ',
      'navigate to ',
      'take me to ',
      'bring me to ',
      'page e jao ',
      'page a jao ',
      'page e nao ',
      'page a nao ',
      'page e nia jao ',
      'page a nia jao ',
      'page e niye jao ',
      'page a niye jao ',
      'screen e jao ',
      'screen a jao ',
      'form e jao ',
      'form a jao ',
    ];

    for (final prefix in prefixes) {
      if (lower.startsWith(prefix)) {
        final target = value.substring(prefix.length).trim();
        return target.isEmpty ? null : target;
      }
    }

    return null;
  }

  _ErpMenuRoute? _findExactExplicitMenu(String userText) {
    final target = _extractExplicitNavigationTarget(userText);

    if (target == null || _userMenuRoutes.isEmpty) {
      return null;
    }

    final normalizedTarget = _normalizeMenuText(target);

    for (final menu in _userMenuRoutes) {
      if (_normalizeMenuText(menu.menuName) == normalizedTarget) {
        return menu;
      }

      if (_normalizeMenuText(menu.route) == normalizedTarget) {
        return menu;
      }
    }

    return null;
  }

  List<_ErpMenuRoute> _findExplicitTargetSuggestions(
      String userText, {
        int limit = 5,
      }) {
    final target = _extractExplicitNavigationTarget(userText);

    if (target == null || target.trim().isEmpty) {
      return const [];
    }

    final q = _normalizeMenuText(target);

    final matches = _userMenuRoutes.where((menu) {
      final name = _normalizeMenuText(menu.menuName);
      return name.contains(q) || q.contains(name);
    }).toList();

    matches.sort(
          (a, b) => a.menuName
          .toLowerCase()
          .compareTo(b.menuName.toLowerCase()),
    );

    return matches.take(limit).toList();
  }

  /// Removes model reasoning blocks from what is rendered to the user.
  ///
  /// Qwen-family models can emit:
  ///   <think>private reasoning...</think>Final answer
  ///
  /// Some models can also use <analysis>...</analysis>. While a hidden block
  /// is still streaming (opening tag received but closing tag not received),
  /// everything from that opening tag onward is hidden. This prevents the
  /// reasoning text from flashing in the UI before generation finishes.
  String _finalAnswerOnly(String raw) {
    if (raw.isEmpty) return '';

    var text = raw;

    // Remove complete hidden-reasoning blocks first.
    text = text.replaceAll(
      RegExp(
        r'<think\b[^>]*>.*?</think\s*>',
        caseSensitive: false,
        dotAll: true,
      ),
      '',
    );

    text = text.replaceAll(
      RegExp(
        r'<analysis\b[^>]*>.*?</analysis\s*>',
        caseSensitive: false,
        dotAll: true,
      ),
      '',
    );

    // If a hidden block is currently incomplete, suppress it and everything
    // after it until its closing tag arrives in a later token.
    final lower = text.toLowerCase();
    final thinkOpen = lower.lastIndexOf('<think');
    final thinkClose = lower.lastIndexOf('</think');
    final analysisOpen = lower.lastIndexOf('<analysis');
    final analysisClose = lower.lastIndexOf('</analysis');

    int? cutAt;

    if (thinkOpen >= 0 && thinkOpen > thinkClose) {
      cutAt = thinkOpen;
    }

    if (analysisOpen >= 0 && analysisOpen > analysisClose) {
      if (cutAt == null || analysisOpen < cutAt) {
        cutAt = analysisOpen;
      }
    }

    if (cutAt != null) {
      text = text.substring(0, cutAt);
    }

    // Clean up any orphan tags without exposing their markers.
    text = text
        .replaceAll(RegExp(r'</?think\b[^>]*>', caseSensitive: false), '')
        .replaceAll(RegExp(r'</?analysis\b[^>]*>', caseSensitive: false), '');

    return text.trim();
  }

  Future<void> _sendMessage() async {
    final text = askTextController.text.trim();

    if (text.isEmpty) return;

    if (text.toLowerCase() == 'open') {
      if (_userMenuLoaded && _userMenuRoutes.isNotEmpty) {
        final sortedMenus = List<_ErpMenuRoute>.from(_userMenuRoutes)
          ..sort(
                (a, b) => a.menuName
                .toLowerCase()
                .compareTo(b.menuName.toLowerCase()),
          );

        setState(() {
          _showOpenSuggestions = true;
          _openSuggestions = sortedMenus.take(8).toList();
        });
      }

      return;
    }

    // Never navigate unless the user gives an explicit navigation command.
    // Examples that CAN navigate:
    //   open Batch Close
    //   go to Batch Close
    //   take me to Batch Close
    //   bring me to Batch Close
    //
    // Examples that NEVER auto-navigate:
    //   Batch Close
    //   tell me about Batch Close
    //   what is Batch Close
    final explicitTarget =
    _extractExplicitNavigationTarget(text);

    if (explicitTarget != null &&
        _userMenuLoaded &&
        _userMenuRoutes.isNotEmpty) {
      final exactMenu =
      _findExactExplicitMenu(text);

      if (exactMenu != null) {
        FocusScope.of(context).unfocus();
        askTextController.clear();
        _lastWords = '';

        setState(() {
          _showOpenSuggestions = false;
          _openSuggestions = [];

          _messages.add(
            _LocalAiMessage(
              role: 'user',
              text: text,
            ),
          );

          _messages.add(
            _LocalAiMessage(
              role: 'assistant',
              text: 'Opening ${exactMenu.menuName}...',
            ),
          );
        });

        _scrollToBottom();

        await Future<void>.delayed(
          const Duration(milliseconds: 200),
        );

        if (mounted) {
          await _navigateToAiMenu(exactMenu);
        }
        return;
      }

      // Only treat it as a page-navigation attempt if the target text
      // actually resembles a permitted ERP page/menu.
      final suggestions =
      _findMenuSuggestionsForText(
        explicitTarget,
        limit: 5,
      );

      if (suggestions.isNotEmpty) {
        setState(() {
          _showOpenSuggestions = true;
          _openSuggestions = suggestions;
        });

        // Do not navigate until the user selects/completes an exact page name.
        return;
      }

      // No ERP page/menu resembles the target, so this is probably normal
      // language such as "open the eye". Fall through to normal AI chat.
    }

    if (!_modelLoaded) {
      _showSnackBar(
        '${_selectedModel.displayName} is not ready yet. Choose or load a model first.',
      );
      return;
    }

    if (_generating) {
      _showSnackBar('Please wait for the current response or stop it first.');
      return;
    }

    FocusScope.of(context).unfocus();
    askTextController.clear();
    _lastWords = '';

    final previousMessages = List<_LocalAiMessage>.from(_messages);

    // Start a fresh raw-output buffer for this assistant response.
    _rawAssistantBuffer = '';

    setState(() {
      _messages.add(_LocalAiMessage(role: 'user', text: text));
      _messages.add(_LocalAiMessage(role: 'assistant', text: ''));
      _generating = true;
      _modelStatus = 'AI is generating...';
    });

    _scrollToBottom();

    try {
      final recentHistory = _cleanRecentHistory(previousMessages);

      final chatMessages = <ChatMessage>[];

      if (_selectedModel.supportsSystemRole) {
        chatMessages.add(
          ChatMessage(
            role: 'system',
            content: _normalSystemPrompt,
          ),
        );

        chatMessages.addAll(
          recentHistory.map(
                (message) => ChatMessage(
              role: message.role,
              content: message.text,
            ),
          ),
        );

        chatMessages.add(ChatMessage(role: 'user', content: text));
      } else {
        // Gemma-family templates are safer without a separate system turn.
        // Put the instruction inside the first/current user content instead.
        for (final message in recentHistory) {
          chatMessages.add(
            ChatMessage(role: message.role, content: message.text),
          );
        }

        chatMessages.add(
          ChatMessage(
            role: 'user',
            content: 'INSTRUCTIONS:\n$_normalSystemPrompt\n\nUSER MESSAGE:\n$text',
          ),
        );
      }

      await _llama.clearContext();

      debugPrint(
        'AI GENERATE => model=${_selectedModel.displayName}, '
            'template=${_selectedModel.chatTemplate}, messages=${chatMessages.length}',
      );

      _generationSubscription = _llama
          .generateChat(
        messages: chatMessages,
        template: _selectedModel.chatTemplate,
        temperature: 0.60,
        topP: 0.90,
        topK: 40,
        repeatPenalty: 1.15,
        maxTokens: 384,
      )
          .listen(
            (token) {
          if (!mounted) return;

          debugPrint('AI TOKEN => ${token.replaceAll('\n', '\\n')}');

          // Keep every token internally, but render only the final-answer
          // portion. <think>/<analysis> content never reaches the chat bubble.
          _rawAssistantBuffer += token;
          final visibleAnswer = _finalAnswerOnly(_rawAssistantBuffer);

          setState(() {
            if (_messages.isNotEmpty &&
                _messages.last.role == 'assistant') {
              _messages.last.text = visibleAnswer;
            }
          });
          _scrollToBottom();
        },
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Local LLM error: $error');
          debugPrintStack(stackTrace: stackTrace);

          if (!mounted) return;
          setState(() {
            _generating = false;
            _modelStatus = 'Generation error';
            if (_messages.isNotEmpty &&
                _messages.last.role == 'assistant' &&
                _messages.last.text.trim().isEmpty) {
              _messages.last.text = 'Error: $error';
            }
          });
          _generationSubscription = null;
          _showSnackBar('Generation error: $error');
        },
        onDone: () {
          if (!mounted) return;

          // One final cleanup pass after the stream completes.
          final finalAnswer = _finalAnswerOnly(_rawAssistantBuffer);
          if (_messages.isNotEmpty &&
              _messages.last.role == 'assistant') {
            _messages.last.text = finalAnswer;
          }

          final emptyReply = _messages.isNotEmpty &&
              _messages.last.role == 'assistant' &&
              _messages.last.text.trim().isEmpty;

          setState(() {
            _generating = false;
            _modelStatus = emptyReply
                ? 'Model returned no text'
                : 'Ready • ${_selectedModel.displayName} connected';

            // Never leave a mysterious empty white bubble in the UI.
            if (emptyReply) {
              _messages.last.text =
              'This model returned an empty response. '
                  'Please switch to Qwen3 0.6B • Bangla from the 3-dot menu '
                  'and try again.';
            }
          });

          debugPrint(
            emptyReply
                ? 'AI DONE => zero visible tokens '
                '(model=${_selectedModel.displayName}, '
                'template=${_selectedModel.chatTemplate})'
                : 'AI DONE => response completed',
          );

          _generationSubscription = null;
          _rawAssistantBuffer = '';
          _scrollToBottom();
        },
        cancelOnError: true,
      );
    } catch (e, stackTrace) {
      debugPrint('Express ERP AI error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;
      setState(() {
        _generating = false;
        _modelStatus = 'Generation failed';
        if (_messages.isNotEmpty &&
            _messages.last.role == 'assistant' &&
            _messages.last.text.trim().isEmpty) {
          _messages.last.text = 'Error: $e';
        }
      });
      _rawAssistantBuffer = '';
      _showSnackBar('AI error: $e');
    }
  }

  Future<void> _stopGeneration() async {
    if (!_generating) return;
    await _llama.stop();
    await _generationSubscription?.cancel();
    _generationSubscription = null;

    if (!mounted) return;
    setState(() {
      _generating = false;
      _modelStatus = 'Stopped';
    });
  }

  Future<void> _clearChat() async {
    if (_generating) await _stopGeneration();

    try {
      if (_modelLoaded) await _llama.clearContext();
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _messages.clear();
      _modelStatus = _modelLoaded
          ? 'Ready • ${_selectedModel.displayName} connected'
          : 'Choose a model from the 3-dot menu';
    });
  }

  Future<void> _initializeSpeech() async {
    await _requestMicrophonePermission();

    _speechEnabled = await _speechToText.initialize(
      onStatus: _speechStatusListener,
      onError: (error) => debugPrint('Speech error: $error'),
    );

    if (mounted) setState(() {});
  }

  Future<void> _requestMicrophonePermission() async {
    final status = await Permission.microphone.status;
    if (status.isDenied) {
      await Permission.microphone.request();
    }
  }

  void _speechStatusListener(String status) {
    if (_isButtonHeld && !_speechToText.isListening) {
      _startListening();
    }
  }

  Future<void> _startListening() async {
    if (!_speechEnabled || _speechToText.isListening) return;

    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 1),
      localeId: 'en_US',
    );

    if (mounted) setState(() {});
  }

  Future<void> _stopListening() async {
    await _speechToText.stop();
    if (mounted) setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = '$_lastWords${result.recognizedWords} ';
      askTextController.text = _lastWords;
      askTextController.selection = TextSelection.collapsed(
        offset: askTextController.text.length,
      );
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!chatScroll.hasClients) return;
      chatScroll.animateTo(
        chatScroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _showSnackBar(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  String _formatTime(DateTime value) {
    final hour = value.hour == 0
        ? 12
        : value.hour > 12
        ? value.hour - 12
        : value.hour;
    final minute = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  Widget _buildAiStatusPanel() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appTheme.primary.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy_outlined, color: appTheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _modelName == null
                      ? 'Express ERP Offline AI'
                      : 'Express ERP Offline AI • $_modelName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_loadingModel || _downloadingModel)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 4),
          SelectableText(
            _modelStatus,
            style: textTheme.bodySmall?.copyWith(
              color: _modelLoaded ? Colors.green.shade700 : Colors.grey.shade700,
            ),
          ),
          if (_downloadingModel) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _downloadProgress > 0 ? _downloadProgress : null,
            ),
            const SizedBox(height: 4),
            Text(
              _downloadProgress > 0
                  ? '${(_downloadProgress * 100).toStringAsFixed(1)}%'
                  : 'Starting download...',
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!_modelLoaded && !_loadingModel && !_downloadingModel)
                OutlinedButton.icon(
                  onPressed: _retryModelSetup,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry Model Setup'),
                ),
              if (_generating)
                FilledButton.icon(
                  onPressed: _stopGeneration,
                  icon: const Icon(Icons.stop_circle_outlined, size: 18),
                  label: const Text('Stop'),
                ),
              OutlinedButton.icon(
                onPressed: _messages.isEmpty ? null : _clearChat,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Clear Chat'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyChat() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.smart_toy_outlined,
              size: 56,
              color: appTheme.primary.withOpacity(0.65),
            ),
            const SizedBox(height: 12),
            Text(
              'Express ERP Offline AI',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 7),
            Text(
              _modelLoaded
                  ? 'Ask anything. ${_selectedModel.displayName} is connected locally and responses are generated offline.'
                  : _downloadingModel
                  ? '${_selectedModel.displayName} is downloading. Keep the app open until it finishes.'
                  : 'Choose a model from the 3-dot menu. Downloaded models connect instantly; missing models download first.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicButton() {
    return GestureDetector(
      onLongPressStart: (_) {
        if (_speechEnabled && !_speechToText.isListening) {
          _isButtonHeld = true;
          _startListening();
        }
      },
      onLongPressEnd: (_) {
        _isButtonHeld = false;
        _lastWords = '';
        _stopListening();
      },
      child: Container(
        width: 42,
        height: 42,
        margin: const EdgeInsets.only(left: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: _speechToText.isListening ? appTheme.primary : appTheme.white,
          border: Border.all(color: appTheme.primary, width: 1.5),
        ),
        child: Icon(
          _speechToText.isListening ? Icons.mic : Icons.mic_none,
          color: _speechToText.isListening ? appTheme.white : appTheme.primary,
        ),
      ),
    );
  }

  Widget _buildOpenSuggestionsPanel() {
    if (!_showOpenSuggestions) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        maxHeight: 250,
      ),
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: appTheme.primary.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        keyboardDismissBehavior:
        ScrollViewKeyboardDismissBehavior.manual,
        itemCount: _openSuggestions.length,
        separatorBuilder: (_, __) =>
        const Divider(height: 1),
        itemBuilder: (context, index) {
          final menu = _openSuggestions[index];

          return ListTile(
            dense: true,
            leading: Icon(
              Icons.arrow_outward_rounded,
              color: appTheme.primary,
            ),
            title: Text(
              menu.menuName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // subtitle: Text(
            //   '${menu.moduleName} • ${menu.route}',
            //   maxLines: 1,
            //   overflow: TextOverflow.ellipsis,
            // ),
            onTap: () => _selectOpenSuggestion(menu),
          );
        },
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        10,
        10,
        10,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      color: const Color.fromRGBO(179, 214, 246, 0.16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: CommonTextFieldWidget(
              controller: askTextController,
              focusNode: askFocusNode,
              textAlign: TextAlign.left,
              hintText: _modelLoaded
                  ? 'Ask Express ERP AI...'
                  : _downloadingModel
                  ? 'Downloading AI model...'
                  : 'Preparing local AI model...',
              maxLines: 3,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _generating ? null : _sendMessage,
                    child: Container(
                      margin: const EdgeInsets.only(right: 5, left: 5),
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: _generating ? Colors.grey : appTheme.primary,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.send,
                          color: appTheme.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              fillColor: appTheme.white,
              filled: true,
            ),
          ),
          _buildMicButton(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _generationSubscription?.cancel();
    _speechToText.stop();

    askTextController.removeListener(_onAskTextChanged);
    askTextController.dispose();

    askFocusNode.removeListener(_onInputFocusChanged);
    askFocusNode.dispose();

    chatScroll.dispose();
    _llama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBarWithModelMenu(),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Show setup/download/loading status only while the selected
            // model is not ready. The 3-dot menu remains available in the app bar.
            if (!_modelLoaded) _buildAiStatusPanel(),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: const BoxDecoration(
                  color: Color.fromRGBO(179, 214, 246, 0.16),
                ),
                child: _messages.isEmpty
                    ? _buildEmptyChat()
                    : ListView.separated(
                  controller: chatScroll,
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: _messages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    if (message.role == 'user') {
                      return SentMessage(
                        message: message.text,
                        time: _formatTime(message.time),
                      );
                    }

                    return ReceivedMessage(
                      message: message.text,
                      time: _formatTime(message.time),
                      isGenerating:
                      _generating && index == _messages.length - 1,
                    );
                  },
                ),
              ),
            ),
            _buildOpenSuggestionsPanel(),
            _buildInputArea(),
          ],
        ),
      ),
    );
  }
}

class SentMessage extends StatelessWidget {
  const SentMessage({
    super.key,
    required this.message,
    required this.time,
  });

  final String message;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
                bottomLeft: Radius.circular(15),
              ),
              border: Border.all(
                color: Colors.grey.withOpacity(0.4),
                width: 0.5,
              ),
              color: appTheme.primary,
            ),
            child: SelectableText(
              message,
              textAlign: TextAlign.left,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                color: appTheme.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: textTheme.bodySmall?.copyWith(
              color: Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class ReceivedMessage extends StatelessWidget {
  const ReceivedMessage({
    super.key,
    required this.message,
    required this.time,
    this.isGenerating = false,
  });

  final String message;
  final String time;
  final bool isGenerating;

  @override
  Widget build(BuildContext context) {
    final visibleMessage = message.isEmpty && isGenerating ? 'Thinking...' : message;

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 330),
            margin: const EdgeInsets.only(right: 10, left: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
              border: Border.all(
                color: Colors.grey.withOpacity(0.4),
                width: 0.5,
              ),
              color: appTheme.white,
            ),
            child: SelectableText(
              visibleMessage,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(
              time,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
