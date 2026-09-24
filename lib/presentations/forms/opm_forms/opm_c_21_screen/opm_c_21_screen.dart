
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gpt_engine/flutter_gpt_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import 'config/ai_performance_config.dart';
import 'data/local_model_catalog.dart';
import 'helpers/ai_request_router.dart';
import 'helpers/ai_stream_accumulator.dart';
import 'helpers/conversation_helper.dart';
import 'helpers/erp_menu_matcher.dart';
import 'helpers/prompt_builder.dart';
import 'models/erp_menu_route.dart';
import 'models/erp_task_info.dart';
import 'models/local_ai_message.dart';
import 'models/local_model_option.dart';
import 'services/erp_menu_service.dart';
import 'services/erp_task_service.dart';
import 'services/local_model_storage_service.dart';
import 'widgets/ai_status_panel.dart';
import 'widgets/chat_input_area.dart';
import 'widgets/chat_message_bubbles.dart';
import 'widgets/empty_chat.dart';
import 'widgets/mic_button.dart';
import 'widgets/model_menu_button.dart';
import 'widgets/open_suggestions_panel.dart';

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


class _OpmC21ScreenBodyState extends State<OpmC21ScreenBody>
    with WidgetsBindingObserver {
  late final LocalLlmClient _gpt = LocalLlmClient(
    config: const LocalLlmConfig(
      // The real ERP/system instruction is supplied per request so it can
      // include the logged-in user's name and live task context.
      systemPrompt: 'You are a helpful Express ERP AI assistant.',
      threads: 4,
      contextSize: AiPerformanceConfig.contextSize,
      gpuLayers: null, // auto-detect GPU, package falls back to CPU
      temperature: 0.60,
      topP: 0.90,
      topK: 40,
      repeatPenalty: 1.15,
      maxTokens: AiPerformanceConfig.maxTokens,
      maxHistoryMessages: AiPerformanceConfig.maxHistoryMessages,
    ),

    // flutter_gpt_engine ^0.0.4 web-search configuration.
    // No API key is required by this package implementation.
    webSearchConfig: const WebSearchConfig(
      enabled: true,
      useWikipedia: true,
      useGoogle: true,
      directUrlFetch: true,
      useOfficialSourceHints: true,
      maxResults: AiPerformanceConfig.webMaxResults,
      maxPageCharacters: AiPerformanceConfig.webMaxPageCharacters,
      maxTotalContextCharacters: AiPerformanceConfig.webMaxTotalContextCharacters,
      timeout: AiPerformanceConfig.webTimeout,
    ),
  );

  bool _loadingModel = false;
  bool _downloadingModel = false;
  bool _modelLoaded = false;
  bool _generating = false;

  double _downloadProgress = 0;
  String? _modelName;
  String? _modelPath;
  String _modelStatus = 'Checking local AI model...';

  static const List<LocalModelOption> _availableModels =
      LocalModelCatalog.availableModels;

  final ErpTaskService _taskService = ErpTaskService();
  final ErpMenuService _menuService = const ErpMenuService();
  final LocalModelStorageService _modelStorage =
  const LocalModelStorageService();
  late LocalModelOption _selectedModel;
  final Set<String> _downloadedModelIds = <String>{};

  LocalModelOption get _defaultModel => LocalModelCatalog.defaultModel;

  late final AppConfig _config;
  late final String _baseUrl;

  final List<ErpMenuRoute> _userMenuRoutes = [];
  bool _userMenuLoading = false;
  bool _userMenuLoaded = false;
  String _userMenuError = '';

  bool _showOpenSuggestions = false;
  List<ErpMenuRoute> _openSuggestions = [];

  double _lastKeyboardInset = 0;
  bool _scrollFrameScheduled = false;

  late final TextEditingController askTextController;
  late final FocusNode askFocusNode;
  late final ScrollController chatScroll;
  final List<LocalAiMessage> _messages = [];

  // Accumulates raw model output and throttles expensive UI/sanitizer work.
  final AiStreamAccumulator _streamAccumulator = AiStreamAccumulator();
  final ValueNotifier<String> _streamingAnswer = ValueNotifier<String>('');

  late final String _loggedUserName;
  late final String _baseSystemPrompt;

  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  bool _isButtonHeld = false;
  String _lastWords = '';


  // ==========================================================================
  // NATURAL CONVERSATION / ERP TASK STATE
  // ==========================================================================

  bool _waitingForWellbeingReply = false;

  // Keep the greeting/wellbeing flow alive for a few user turns.
  // Example:
  // User: hi
  // AI: Hi Sahidul! How are you?
  // User: how are you?
  // AI: I'm fine...
  // User: fine
  // -> "fine" must still trigger the task API.
  int _wellbeingReplyTurnsRemaining = 0;

  bool _taskLoading = false;
  String? _taskError;
  List<ErpTaskInfo> _pendingTasks = <ErpTaskInfo>[];

  String _getLoggedUserName() {
    try {
      final dynamic loggedUser =
          context.read<LoggedUserInfoCubit>().state.userInfoModel;

      if (loggedUser == null) {
        debugPrint('AI USER NAME => Not found');
        return '';
      }

      final List<dynamic Function()> nameGetters = <dynamic Function()>[
            () => loggedUser.userName,
            () => loggedUser.username,
            () => loggedUser.fullName,
            () => loggedUser.name,
            () => loggedUser.employeeName,
            () => loggedUser.personName,
            () => loggedUser.displayName,
      ];

      for (final getter in nameGetters) {
        try {
          final value = getter();
          final name = value?.toString().trim() ?? '';
          if (name.isNotEmpty && name.toLowerCase() != 'null') {
            debugPrint('AI USER NAME => $name');
            return name;
          }
        } catch (_) {}
      }

      try {
        final dynamic json = loggedUser.toJson();
        if (json is Map) {
          const possibleKeys = <String>[
            'USER_NAME', 'user_name', 'userName', 'username',
            'FULL_NAME', 'full_name', 'fullName',
            'NAME', 'name',
            'EMPLOYEE_NAME', 'employee_name', 'employeeName',
            'PERSON_NAME', 'person_name', 'personName',
            'DISPLAY_NAME', 'display_name', 'displayName',
          ];

          for (final key in possibleKeys) {
            final value = json[key];
            final name = value?.toString().trim() ?? '';
            if (name.isNotEmpty && name.toLowerCase() != 'null') {
              debugPrint('AI USER NAME => $name');
              return name;
            }
          }
        }
      } catch (_) {}

      debugPrint('AI USER NAME => Not found');
      return '';
    } catch (e) {
      debugPrint('AI USER NAME ERROR => $e');
      return '';
    }
  }

  String get _normalSystemPrompt => _baseSystemPrompt;

  bool _isGreetingMessage(String text) =>
      ConversationHelper.isGreetingMessage(text);

  bool _isPositiveWellbeingReply(String text) =>
      ConversationHelper.isPositiveWellbeingReply(text);


  bool _hasRecentGreetingOrWellbeingContext() =>
      ConversationHelper.hasRecentGreetingOrWellbeingContext(_messages);

  bool _assistantReplyMentionsTaskData(
      String reply,
      List<ErpTaskInfo> tasks,
      ) =>
      ConversationHelper.assistantReplyMentionsTaskData(reply, tasks);

  bool _containsBanglaScript(String text) =>
      ConversationHelper.containsBanglaScript(text);

  bool _looksBanglish(String text) =>
      ConversationHelper.looksBanglish(text);

  String _buildTaskFallbackMessage(
      String userText,
      List<ErpTaskInfo> tasks,
      ) =>
      ConversationHelper.buildTaskFallbackMessage(userText, tasks);

  bool _looksLikeTaskQuery(String text) =>
      ConversationHelper.looksLikeTaskQuery(text);

  bool _isPendingTaskStatus(String status) {
    final value = status
        .trim()
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ');

    const completedStatuses = <String>{
      'completed', 'complete', 'done', 'closed',
      'finished', 'cancelled', 'canceled',
    };

    return !completedStatuses.contains(value);
  }

  DateTime? _taskDueDate(ErpTaskInfo task) {
    if (task.completionDate.isEmpty) return null;
    return DateTime.tryParse(task.completionDate);
  }

  String _shortTaskDate(String rawDate) =>
      ConversationHelper.shortTaskDate(rawDate);

  Future<List<ErpTaskInfo>> _fetchPendingTasks() async {
    if (_taskLoading) return _pendingTasks;

    final loggedUser =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    if (loggedUser == null) {
      debugPrint('TASK API => Logged user information not found');
      return const <ErpTaskInfo>[];
    }

    final userId = loggedUser.userId.toString().trim();
    if (userId.isEmpty) {
      debugPrint('TASK API => Logged user ID is empty');
      return const <ErpTaskInfo>[];
    }

    _taskLoading = true;
    _taskError = null;

    try {
      // ErpTaskService has a short TTL cache, so conversational follow-ups do
      // not block on the same Oracle/ORDS request again and again.
      final parsedTasks = await _taskService.fetchPendingTasks(userId);

      _pendingTasks = parsedTasks;
      _taskLoading = false;
      _taskError = null;

      debugPrint('TASK API => ${parsedTasks.length} pending task(s) found');
      return parsedTasks;
    } catch (e, stackTrace) {
      debugPrint('TASK API ERROR => $e');
      debugPrintStack(stackTrace: stackTrace);

      _taskLoading = false;
      _taskError = e.toString();
      return const <ErpTaskInfo>[];
    }
  }

  String _buildPendingTaskPrompt(
      List<ErpTaskInfo> tasks, {
        required bool triggeredAfterPositiveReply,
        required bool userAskedAboutTasks,
        required bool detailed,
      }) =>
      PromptBuilder.pendingTaskPrompt(
        tasks,
        taskError: _taskError,
        triggeredAfterPositiveReply: triggeredAfterPositiveReply,
        userAskedAboutTasks: userAskedAboutTasks,
        detailed: detailed,
      );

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
    _loggedUserName = _getLoggedUserName();
    _baseSystemPrompt = PromptBuilder.normalSystemPrompt(_loggedUserName);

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

  Future<File> _modelFileFor(LocalModelOption model) {
    return _modelStorage.modelFileFor(model);
  }

  Future<LocalModelOption> _readLastSelectedModel() {
    return _modelStorage.readLastSelectedModel(
      models: _availableModels,
      defaultModel: _defaultModel,
    );
  }

  Future<void> _saveLastSelectedModel(LocalModelOption model) async {
    try {
      await _modelStorage.saveLastSelectedModel(model);
    } catch (e) {
      debugPrint('Could not save selected model: $e');
    }
  }

  Future<bool> _isValidModelFile(File file) async {
    try {
      return await _modelStorage.isValidModelFile(file);
    } catch (e) {
      debugPrint('Model validation error: $e');
      return false;
    }
  }

  Future<void> _refreshDownloadedModels() async {
    final downloaded =
    await _modelStorage.findDownloadedModelIds(_availableModels);

    if (!mounted) return;

    setState(() {
      _downloadedModelIds
        ..clear()
        ..addAll(downloaded);
    });
  }

  Future<void> _onModelSelected(LocalModelOption model) async {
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
      LocalModelOption model, {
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
      LocalModelOption model,
      File targetFile,
      ) async {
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

    try {
      await _modelStorage.downloadModel(
        model: model,
        targetFile: targetFile,
        onProgress: (progress, receivedBytes, totalBytes) {
          if (!mounted) return;

          setState(() {
            _downloadProgress = progress;
            _modelStatus = totalBytes > 0
                ? 'Downloading ${model.displayName} • '
                '${(_downloadProgress * 100).toStringAsFixed(1)}%'
                : 'Downloading ${model.displayName} • '
                '${(receivedBytes / 1024 / 1024).toStringAsFixed(0)} MB';
          });
        },
      );

      if (!mounted) return;

      setState(() {
        _downloadedModelIds.add(model.id);
        _downloadingModel = false;
        _downloadProgress = 1;
        _modelStatus = 'Download complete • loading ${model.displayName}...';
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _downloadingModel = false;
          _downloadProgress = 0;
        });
      }
      rethrow;
    }
  }

  Future<void> _loadModelFromPath(
      LocalModelOption model,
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

      // flutter_gpt_engine handles:
      // - GGUF validation
      // - stopping the previous generation
      // - old native controller disposal
      // - GPU detection
      // - GPU -> CPU fallback
      // - native model lifecycle
      await _gpt.loadModel(
        path,
        displayName: model.displayName,
      );

      if (!mounted) return;

      setState(() {
        _loadingModel = false;
        _downloadingModel = false;
        _modelLoaded = _gpt.isLoaded;
        _downloadProgress = 0;
        _downloadedModelIds.add(model.id);
        _modelStatus = _gpt.isLoaded
            ? 'Ready • ${model.displayName} connected'
            : _gpt.status;
      });

      await _saveLastSelectedModel(model);

      _showSnackBar('${model.displayName} connected.');
    } catch (e, stackTrace) {
      debugPrint('Express ERP model load error: $e');
      debugPrintStack(stackTrace: stackTrace);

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
    return ModelMenuButton(
      models: _availableModels,
      selectedModel: _selectedModel,
      downloadedModelIds: _downloadedModelIds,
      modelLoaded: _modelLoaded,
      busy: _loadingModel || _downloadingModel || _generating,
      onSelected: _onModelSelected,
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
      final userMenuUri = _menuService.buildUserMenuUri(_baseUrl);

      debugPrint('AI BASE URL => $_baseUrl');
      debugPrint('AI USER MENU URI => $userMenuUri');

      final parsedMenus = await _menuService.fetchUserMenus(
        baseUrl: _baseUrl,
        userId: userId,
      );

      if (!mounted) return;

      setState(() {
        _userMenuRoutes
          ..clear()
          ..addAll(parsedMenus);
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

  bool _looksLikeNavigationRequest(String value) =>
      ErpMenuMatcher.looksLikeNavigationRequest(value);

  String _normalizeMenuText(String value) =>
      ErpMenuMatcher.normalizeMenuText(value);

  Set<String> _menuTokens(String value) =>
      ErpMenuMatcher.menuTokens(value);

  double _menuMatchScore(
      String userText,
      ErpMenuRoute menu,
      ) =>
      ErpMenuMatcher.menuMatchScore(userText, menu);

  List<ErpMenuRoute> _rankMenuCandidates(
      String userText, {
        int limit = 8,
      }) =>
      ErpMenuMatcher.rankMenuCandidates(
        userText,
        _userMenuRoutes,
        limit: limit,
      );

  ErpMenuRoute? _findConfidentDirectMenu(String userText) =>
      ErpMenuMatcher.findConfidentDirectMenu(userText, _userMenuRoutes);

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

  ErpMenuRoute? _menuByRoute(String route) =>
      ErpMenuMatcher.menuByRoute(route, _userMenuRoutes);

  Future<void> _navigateToAiMenu(
      ErpMenuRoute menu,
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

  ErpMenuRoute? _extractAndRemoveNavigationMarker() {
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

  List<LocalAiMessage> _cleanRecentHistory(List<LocalAiMessage> history) {
    final clean = <LocalAiMessage>[];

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

      final sortedMenus = List<ErpMenuRoute>.from(_userMenuRoutes)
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

  void _selectOpenSuggestion(ErpMenuRoute menu) {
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

  List<ErpMenuRoute> _findMenuSuggestionsForText(
      String value, {
        int limit = 8,
      }) =>
      ErpMenuMatcher.findSuggestionsForText(
        value,
        _userMenuRoutes,
        limit: limit,
      );

  String? _extractExplicitNavigationTarget(String userText) =>
      ErpMenuMatcher.extractExplicitNavigationTarget(userText);

  ErpMenuRoute? _findExactExplicitMenu(String userText) =>
      ErpMenuMatcher.findExactExplicitMenu(userText, _userMenuRoutes);

  List<ErpMenuRoute> _findExplicitTargetSuggestions(
      String userText, {
        int limit = 5,
      }) =>
      ErpMenuMatcher.findExplicitTargetSuggestions(
        userText,
        _userMenuRoutes,
        limit: limit,
      );

  Future<void> _sendMessage() async {
    final text = askTextController.text.trim();

    if (text.isEmpty) return;


    final bool isGreeting = _isGreetingMessage(text);
    final bool positiveText = _isPositiveWellbeingReply(text);
    final bool recentGreetingFlow = _hasRecentGreetingOrWellbeingContext();

    final bool wasWaitingForWellbeing =
        _waitingForWellbeingReply ||
            _wellbeingReplyTurnsRemaining > 0 ||
            recentGreetingFlow;

    final bool positiveWellbeingReply =
        positiveText && wasWaitingForWellbeing;

    final bool userAskedAboutTasks = _looksLikeTaskQuery(text);

    if (isGreeting) {
      // Do NOT require the very next user message to be the wellbeing reply.
      // Keep a small multi-turn window so "fine" still works after one or two
      // side messages.
      _waitingForWellbeingReply = true;
      _wellbeingReplyTurnsRemaining = 4;
    } else if (positiveWellbeingReply) {
      _waitingForWellbeingReply = false;
      _wellbeingReplyTurnsRemaining = 0;
    } else if (_wellbeingReplyTurnsRemaining > 0) {
      _wellbeingReplyTurnsRemaining--;

      if (_wellbeingReplyTurnsRemaining <= 0) {
        _waitingForWellbeingReply = false;
      }
    }

    final bool shouldLoadTaskData =
        positiveWellbeingReply || userAskedAboutTasks;

    debugPrint(
      'AI CHAT FLOW => greeting=$isGreeting, '
          'positiveText=$positiveText, '
          'recentGreetingFlow=$recentGreetingFlow, '
          'wasWaiting=$wasWaitingForWellbeing, '
          'positive=$positiveWellbeingReply, '
          'turnsRemaining=$_wellbeingReplyTurnsRemaining, '
          'taskQuery=$userAskedAboutTasks, '
          'loadTasks=$shouldLoadTaskData',
    );

    if (text.toLowerCase() == 'open') {
      if (_userMenuLoaded && _userMenuRoutes.isNotEmpty) {
        final sortedMenus = List<ErpMenuRoute>.from(_userMenuRoutes)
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
            LocalAiMessage(
              role: 'user',
              text: text,
            ),
          );

          _messages.add(
            LocalAiMessage(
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

    // Start a fresh stream accumulator for this assistant response.
    _streamAccumulator.reset();
    _streamingAnswer.value = '';

    setState(() {
      _messages.add(LocalAiMessage(role: 'user', text: text));
      _messages.add(LocalAiMessage(role: 'assistant', text: ''));
      _generating = true;
      _modelStatus = 'AI is generating...';
    });

    _scrollToBottom();

    try {
      List<ErpTaskInfo> loadedTasks = const <ErpTaskInfo>[];
      String taskContext = '';

      if (shouldLoadTaskData) {
        loadedTasks = await _fetchPendingTasks();

        taskContext = _buildPendingTaskPrompt(
          loadedTasks,
          triggeredAfterPositiveReply: positiveWellbeingReply,
          userAskedAboutTasks: userAskedAboutTasks,
          detailed: ConversationHelper.wantsDetailedTaskData(text),
        );
      }

      final runtimeSystemPrompt = taskContext.trim().isEmpty
          ? _normalSystemPrompt
          : '''
$_normalSystemPrompt

$taskContext
''';

      final String mandatoryTaskTurnInstruction =
      shouldLoadTaskData && taskContext.trim().isNotEmpty
          ? '''
APP-SUPPLIED TASK FOLLOW-UP FOR THIS TURN:
- You MUST use the ERP task information supplied in the instructions above.
- If pending tasks exist, this reply MUST mention the pending task count and at least one real task name.
- If the task API returned no pending tasks, explicitly say that no pending ERP task is currently listed.
- Do NOT respond only with a generic phrase such as "How can I assist you today?".
- Keep it natural and in the same language/style as the user's message.
'''
          : '';

      final String currentUserContent =
      mandatoryTaskTurnInstruction.isEmpty
          ? text
          : '''
USER MESSAGE:
$text

$mandatoryTaskTurnInstruction
''';

      debugPrint(
        'AI USER => ${_loggedUserName.isEmpty ? 'Unknown' : _loggedUserName}',
      );

      if (shouldLoadTaskData) {
        debugPrint(
          'AI TASK CONTEXT => ${_pendingTasks.length} pending task(s), error=$_taskError',
        );
      }

      // Fast router: ordinary chat goes straight to the local model.
      // Web retrieval is enabled only for explicit/current-information turns.
      // ERP/task/navigation turns always remain app-grounded/local.
      final WebSearchMode webSearchMode = AiRequestRouter.webSearchMode(
        userText: text,
        taskTurn: shouldLoadTaskData || userAskedAboutTasks,
        navigationTurn: explicitTarget != null,
      );

      debugPrint(
        'AI GENERATE => model=${_selectedModel.displayName}, '
            'engine=flutter_gpt_engine, webSearchMode=$webSearchMode',
      );

      // flutter_gpt_engine keeps local conversation history internally.
      // smartGenerate() performs web retrieval only when required in auto mode;
      // the final answer is still generated by the selected local GGUF model.
      // A per-turn systemPrompt is used because ERP task context is dynamic.
      await for (final token in _gpt.smartGenerate(
        currentUserContent,
        systemPrompt: runtimeSystemPrompt,
        searchMode: webSearchMode,
      )) {
        if (!mounted) return;

        // Token logging is intentionally avoided here; console I/O can become
        // a measurable bottleneck during fast local generation.
        _streamAccumulator.add(token);

        // Rebuild/sanitize/scroll at most ~25 FPS instead of once per token.
        if (!_streamAccumulator.shouldFlushUi) continue;

        final visibleAnswer = _streamAccumulator.flushVisible();
        if (_messages.isNotEmpty &&
            _messages.last.role == 'assistant') {
          _messages.last.text = visibleAnswer;
        }
        _streamingAnswer.value = visibleAnswer;
        _scrollToBottom(animate: false);
      }

      if (!mounted) return;

      // Debug the source(s) used by flutter_gpt_engine when this turn searched
      // the public web. This is intentionally debug-only and is not shown in UI.
      final webResult = _gpt.lastWebSearchResult;
      if (webResult != null && webResult.sources.isNotEmpty) {
        debugPrint('========== AI WEB SEARCH ==========');
        debugPrint('PROVIDER => ${webResult.provider}');
        debugPrint('QUERY => ${webResult.query}');
        debugPrint('SOURCES => ${webResult.sources.length}');

        for (var i = 0; i < webResult.sources.length; i++) {
          final source = webResult.sources[i];
          debugPrint('SOURCE ${i + 1} TITLE => ${source.title}');
          debugPrint('SOURCE ${i + 1} URL   => ${source.url}');
        }

        debugPrint('===================================');
      }

      // One final cleanup pass after the stream completes.
      var finalAnswer = _streamAccumulator.finalizeVisible();

      // Small 0.5B / 0.6B models can occasionally ignore a long system
      // instruction. If this turn was supposed to surface ERP tasks and the
      // generated answer did not mention them, append a short deterministic
      // task summary from the real API data.
      if (shouldLoadTaskData &&
          _taskError == null &&
          !_assistantReplyMentionsTaskData(finalAnswer, loadedTasks)) {
        final fallback =
        _buildTaskFallbackMessage(text, loadedTasks).trim();

        if (fallback.isNotEmpty) {
          finalAnswer = finalAnswer.trim().isEmpty
              ? fallback
              : '${finalAnswer.trim()}\n\n$fallback';

          debugPrint(
            'AI TASK FALLBACK => appended deterministic task summary',
          );
        }
      }

      if (_messages.isNotEmpty &&
          _messages.last.role == 'assistant') {
        _messages.last.text = finalAnswer;
      }
      _streamingAnswer.value = finalAnswer;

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
            '(model=${_selectedModel.displayName})'
            : 'AI DONE => response completed',
      );

      _streamAccumulator.reset();
      _scrollToBottom();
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
      _streamAccumulator.reset();
      _showSnackBar('AI error: $e');
    }
  }

  Future<void> _stopGeneration() async {
    if (!_generating) return;

    await _gpt.stop();

    final partialAnswer = _streamAccumulator.finalizeVisible();
    if (partialAnswer.isNotEmpty &&
        _messages.isNotEmpty &&
        _messages.last.role == 'assistant') {
      _messages.last.text = partialAnswer;
      _streamingAnswer.value = partialAnswer;
    }

    if (!mounted) return;

    setState(() {
      _generating = false;
      _modelStatus = _modelLoaded
          ? 'Ready • ${_selectedModel.displayName} connected'
          : 'Stopped';
    });
  }

  Future<void> _clearChat() async {
    if (_generating) {
      await _stopGeneration();
    }

    try {
      await _gpt.clearChat();
    } catch (e) {
      debugPrint('AI clear chat error: $e');
    }

    if (!mounted) return;

    setState(() {
      _messages.clear();
      _streamAccumulator.reset();
      _streamingAnswer.value = '';
      _waitingForWellbeingReply = false;
      _wellbeingReplyTurnsRemaining = 0;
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
    if (!mounted) return;

    setState(() {
      _lastWords = '$_lastWords${result.recognizedWords} ';
      askTextController.text = _lastWords;
      askTextController.selection = TextSelection.collapsed(
        offset: askTextController.text.length,
      );
    });
  }

  void _scrollToBottom({bool animate = true}) {
    if (_scrollFrameScheduled) return;
    _scrollFrameScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollFrameScheduled = false;
      if (!chatScroll.hasClients) return;

      final target = chatScroll.position.maxScrollExtent;
      if (animate) {
        chatScroll.animateTo(
          target,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      } else {
        chatScroll.jumpTo(target);
      }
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
    return AiStatusPanel(
      modelName: _modelName,
      modelStatus: _modelStatus,
      modelLoaded: _modelLoaded,
      loadingModel: _loadingModel,
      downloadingModel: _downloadingModel,
      downloadProgress: _downloadProgress,
      generating: _generating,
      hasMessages: _messages.isNotEmpty,
      onRetry: _retryModelSetup,
      onStop: _stopGeneration,
      onClear: _clearChat,
    );
  }

  Widget _buildEmptyChat() {
    return EmptyChat(
      modelLoaded: _modelLoaded,
      downloadingModel: _downloadingModel,
      selectedModel: _selectedModel,
    );
  }

  Widget _buildMicButton() {
    return MicButton(
      enabled: _speechEnabled,
      listening: _speechToText.isListening,
      onLongPressStart: () {
        _isButtonHeld = true;
        _startListening();
      },
      onLongPressEnd: () {
        _isButtonHeld = false;
        _lastWords = '';
        _stopListening();
      },
    );
  }

  Widget _buildOpenSuggestionsPanel() {
    return OpenSuggestionsPanel(
      visible: _showOpenSuggestions,
      suggestions: _openSuggestions,
      onSelected: _selectOpenSuggestion,
    );
  }

  Widget _buildInputArea() {
    return ChatInputArea(
      controller: askTextController,
      focusNode: askFocusNode,
      modelLoaded: _modelLoaded,
      downloadingModel: _downloadingModel,
      generating: _generating,
      onSend: _sendMessage,
      micButton: _buildMicButton(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _speechToText.stop();

    askTextController.removeListener(_onAskTextChanged);
    askTextController.dispose();

    askFocusNode.removeListener(_onInputFocusChanged);
    askFocusNode.dispose();

    chatScroll.dispose();
    _streamingAnswer.dispose();

    // LocalLlmClient.dispose() releases the native engine resources.
    _gpt.dispose();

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

                    final isStreamingMessage =
                        _generating && index == _messages.length - 1;

                    return ReceivedMessage(
                      message: message.text,
                      time: _formatTime(message.time),
                      isGenerating: isStreamingMessage,
                      streamingMessage:
                      isStreamingMessage ? _streamingAnswer : null,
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

