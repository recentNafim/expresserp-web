//
// import 'dart:developer';
//
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:pran_rfl_erp/app_data/models/chat_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_21_screen/bloc/chat_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_21_screen/bloc/chat_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_22_screen/bloc/typing_bloc.dart';
// import 'package:speech_to_text/speech_recognition_result.dart';
// import 'package:speech_to_text/speech_to_text.dart';
//
// class OpmC21Screen extends StatelessWidget {
//   const OpmC21Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-21-SCREEN";
//   static const String routePath = "/OPM-C-21-SCREEN";
//   final String fromName;
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ChatBloc(getService())),
//         BlocProvider(create: (context) => ChatListBloc(getService())),
//       ],
//       child: OpmC21ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OpmC21ScreenBody extends StatefulWidget {
//   const OpmC21ScreenBody({super.key, required this.fromName});
//   final String fromName;
//   @override
//   State<OpmC21ScreenBody> createState() => _OpmC21ScreenBodyState();
// }
//
// class _OpmC21ScreenBodyState extends State<OpmC21ScreenBody> {
//   late UserInfoModel loggedUser;
//   late TextEditingController askTextController;
//   late FocusNode askFocusNode;
//   late ScrollController chatScroll;
//   Map<int, TypingBloc> typeBlocMap = {};
//   final SpeechToText _speechToText = SpeechToText();
//   bool _speechEnabled = false;
//   bool _isButtonHeld = false;
//   String _lastWords = "";
//
//   @override
//   void initState() {
//     super.initState();
//     chatScroll = ScrollController();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     askTextController = TextEditingController();
//     askFocusNode = FocusNode();
//     context.read<ChatListBloc>().add(
//       GetConversation(userId: loggedUser.userId),
//     );
//     listenForPermissions();
//     if (!_speechEnabled) {
//       _initSpeech();
//     }
//   }
//
//   @override
//   void dispose() {
//     askTextController.dispose();
//     askFocusNode.dispose();
//     chatScroll.dispose();
//
//     super.dispose();
//   }
//
//   void listenForPermissions() async {
//     final status = await Permission.microphone.status;
//     switch (status) {
//       case PermissionStatus.denied:
//         _requestForPermission();
//         break;
//       case PermissionStatus.granted:
//         break;
//       case PermissionStatus.limited:
//         break;
//       case PermissionStatus.permanentlyDenied:
//         break;
//       case PermissionStatus.restricted:
//         break;
//       case PermissionStatus.provisional:
//         break;
//     }
//   }
//
//   Future<void> _requestForPermission() async {
//     await Permission.microphone.request();
//   }
//
//   Future<void> _initSpeech() async {
//     _speechEnabled = await _speechToText.initialize(
//       onStatus: _statusListener, //  listen to status
//       onError: (error) {
//         debugPrint("Speech error: $error");
//       },
//     );
//     setState(() {});
//   }
//
//   void _statusListener(String status) {
//     if (_isButtonHeld) {
//       _startListening(); // restart if still holding
//     }
//   }
//
//   void _startListening() async {
//     await _speechToText.listen(
//       onResult: _onSpeechResult,
//       listenFor: const Duration(seconds: 60), // max per session
//       pauseFor: const Duration(seconds: 1),
//       localeId: "en_US",
//     );
//     setState(() {});
//   }
//
//   void _stopListening() async {
//     await _speechToText.stop();
//     setState(() {});
//   }
//
//   /// This is the callback that the SpeechToText plugin calls when
//   /// the platform returns recognized words.
//   void _onSpeechResult(SpeechRecognitionResult result) {
//     setState(() {
//       _lastWords = "$_lastWords${result.recognizedWords} ";
//       askTextController.text = _lastWords;
//     });
//   }
//
//   List<GptInfo> conversation = [];
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: 'opm21'+widget.fromName), //Qr Reprint
//       body: MultiBlocListener(
//         listeners: [
//           BlocListener<ChatBloc, ChatState>(
//             listener: (context, state) {
//               if (state is ChatSuccess) {
//                 // context.read<ChatListBloc>().add(
//                 //   GetConversation(userId: loggedUser.userId),
//                 // );
//               }
//             },
//           ),
//           BlocListener<ChatBloc, ChatState>(
//             listener: (context, state) {
//               if (state is ChatSuccess) {
//                 WidgetsBinding.instance.addPostFrameCallback((_) {
//                   chatScroll.animateTo(
//                     chatScroll.position.maxScrollExtent,
//                     duration: const Duration(milliseconds: 300),
//                     curve: Curves.easeInOut,
//                   );
//                 });
//               }
//             },
//           ),
//         ],
//         child: Container(
//           child: Column(
//             children: [
//               Expanded(
//                 flex: 5,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 5),
//                   decoration: const BoxDecoration(
//                     color: Color.fromRGBO(179, 214, 246, 0.16),
//                   ),
//                   child: BlocBuilder<ChatBloc, ChatState>(
//                     builder: (context, state) {
//                       if (state is ChatSuccess) {
//                         conversation = state.conversation;
//                       }
//                       return ListView.separated(
//                         controller: chatScroll,
//                         itemCount: conversation.length,
//                         separatorBuilder: (context, index) =>
//                         const SizedBox(height: 10),
//                         itemBuilder: (context, index) {
//                           var data = conversation[index];
//                           if (data.chatOwner == "SYSTEM") {
//                             return ReceivedMessage(
//                               message: data.askText ?? "",
//                               typIngBloc: typeBlocMap.putIfAbsent(
//                                 index,
//                                     () => TypingBloc(getService())
//                                   ..add(
//                                     StartTyping(
//                                       message: data.askText ?? "",
//                                       typeAble:
//                                       index == conversation.length - 1,
//                                     ),
//                                   ),
//                               ),
//                             );
//                           } else {
//                             return SentMessage(message: data.askText ?? "");
//                           }
//                         },
//                       );
//                     },
//                   ),
//                 ),
//               ),
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.only(
//                   left: 10,
//                   right: 10,
//                   top: 15,
//                   bottom: 15,
//                 ),
//                 color: const Color.fromRGBO(179, 214, 246, 0.16),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: CommonTextFieldWidget(
//                         controller: askTextController,
//                         focusNode: askFocusNode,
//                         textAlign: TextAlign.left,
//                         hintText: "Type Here",
//                         maxLines: 2,
//
//                         suffixIcon: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           mainAxisAlignment: MainAxisAlignment.end,
//                           children: [
//                             GestureDetector(
//                               onTap: () async {
//                                 List<PlatformFile>? pickedFiles;
//
//                                 try {
//                                   pickedFiles =
//                                       (await FilePicker.platform.pickFiles(
//                                         type: FileType.custom,
//                                         allowMultiple: false,
//                                         allowedExtensions: [
//                                           'jpg',
//                                           'pdf',
//                                           'doc',
//                                           'png',
//                                           'xlsx',
//                                         ],
//                                       ))?.files;
//                                 } on PlatformException catch (e) {
//                                   log('Unsupported operation: $e');
//                                 } catch (e) {
//                                   log(e.toString());
//                                 }
//
//                                 if (pickedFiles != null) {
//                                   PlatformFile file = pickedFiles.first;
//
//                                   print(file.name);
//                                   print(file.bytes);
//                                   print(file.size);
//                                   print(file.extension);
//                                   print(file.path);
//                                 } else {
//                                   // User canceled the picker
//                                 }
//                               },
//                               child: Container(
//                                 height: 40,
//                                 width: 40,
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(8),
//                                   color: appTheme.white,
//                                   border: Border.all(
//                                     color: appTheme.primary,
//                                     width: 1.5,
//                                   ),
//                                 ),
//                                 child: Icon(
//                                   Icons.attach_file_rounded,
//                                   color: appTheme.primary,
//                                   size: 24,
//                                 ),
//                               ),
//                             ),
//                             Flexible(
//                               child: GestureDetector(
//                                 onTap: () {
//                                   if (askTextController.text.isEmpty) {
//                                     return;
//                                   }
//                                   var bloc;
//                                   if (typeBlocMap.isNotEmpty) {
//                                     bloc = typeBlocMap.values.last;
//                                   }
//
//                                   if (bloc != null && bloc.state.completed) {
//                                     context.read<ChatBloc>().add(
//                                       SendMessage(
//                                         userId: loggedUser.userId,
//                                         askText: askTextController.text,
//                                       ),
//                                     );
//                                     askTextController.clear();
//                                   } else if (typeBlocMap.isEmpty) {
//                                     context.read<ChatBloc>().add(
//                                       SendMessage(
//                                         userId: loggedUser.userId,
//                                         askText: askTextController.text,
//                                       ),
//                                     );
//                                     askTextController.clear();
//                                   } else {
//                                     ScaffoldMessenger.of(context).showSnackBar(
//                                       const SnackBar(
//                                         duration: Duration(seconds: 2),
//                                         backgroundColor: Colors.red,
//                                         content: Text(
//                                           "Please wait for the previous message to complete.",
//                                         ),
//                                       ),
//                                     );
//                                   }
//                                 },
//                                 child: Container(
//                                   margin: const EdgeInsets.only(
//                                     right: 5,
//                                     left: 5,
//                                   ),
//                                   height: 40,
//                                   width: 40,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(8),
//                                     color: appTheme.primary,
//                                   ),
//                                   child: Center(
//                                     child: Icon(
//                                       Icons.send,
//                                       color: appTheme.white,
//                                       size: 24,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         fillColor: appTheme.white,
//                         filled: true,
//                       ),
//                     ),
//                     _buildMicButton(),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMicButton() {
//     return GestureDetector(
//       onLongPressStart: (details) {
//         if (_speechEnabled && !_speechToText.isListening) {
//           _isButtonHeld = true; //  start holding
//           _startListening();
//         }
//       },
//       onLongPressEnd: (details) {
//         _isButtonHeld = false; //  stop holding
//         _lastWords = "";
//         _stopListening();
//       },
//       child: Container(
//         margin: const EdgeInsets.only(left: 5),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(8),
//           color: _speechToText.isNotListening
//               ? appTheme.white
//               : appTheme.primary,
//           border: Border.all(color: appTheme.primary, width: 1.5),
//         ),
//         child: Icon(
//           size: 30,
//           _speechToText.isNotListening ? Icons.mic_off : Icons.mic,
//         ),
//       ),
//     );
//   }
// }
//
// class SentMessage extends StatelessWidget {
//   const SentMessage({super.key, required this.message});
//   final String message;
//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: Alignment.centerRight,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           Container(
//             constraints: const BoxConstraints(maxWidth: 247),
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
//             child: Text(
//               message,
//               textAlign: TextAlign.left,
//               style: textTheme.bodyMedium!.copyWith(
//                 fontSize: 18,
//                 color: appTheme.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           const SizedBox(height: 5),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               Text(
//                 "sent",
//                 textAlign: TextAlign.left,
//                 style: textTheme.bodySmall!.copyWith(
//                   color: appTheme.primary,
//                   fontSize: 10,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 "1:39 PM",
//                 textAlign: TextAlign.left,
//                 style: textTheme.bodySmall!.copyWith(
//                   color: Colors.grey,
//                   fontSize: 10,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class ReceivedMessage extends StatelessWidget {
//   final String message;
//   final TypingBloc typIngBloc;
//   final bool isTyping;
//   const ReceivedMessage({
//     super.key,
//     required this.message,
//     required this.typIngBloc,
//     this.isTyping = false,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider.value(
//       value: typIngBloc,
//       child: ReceivedMessageContent(message: message),
//     );
//   }
// }
//
// class ReceivedMessageContent extends StatefulWidget {
//   const ReceivedMessageContent({super.key, required this.message});
//   final String message;
//
//   @override
//   State<ReceivedMessageContent> createState() => _ReceivedMessageContentState();
// }
//
// class _ReceivedMessageContentState extends State<ReceivedMessageContent> {
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         Flexible(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 margin: const EdgeInsets.only(right: 10, left: 10),
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(15),
//                     topRight: Radius.circular(15),
//                     bottomRight: Radius.circular(15),
//                   ),
//                   border: Border.all(
//                     color: Colors.grey.withOpacity(0.4),
//                     width: 0.5,
//                   ),
//                   color: appTheme.white,
//                 ),
//                 child: BlocBuilder<TypingBloc, TypingState>(
//                   builder: (context, state) {
//                     return HtmlWidget(
//                       state.typedText,
//                       textStyle: textTheme.bodyMedium!.copyWith(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     );
//
//
//
//
//
//
//                   },
//                 ),
//               ),
//               const SizedBox(height: 5),
//               Text(
//                 "1:39 PM",
//                 textAlign: TextAlign.left,
//                 style: textTheme.bodySmall!.copyWith(
//                   color: Colors.grey,
//                   fontSize: 10,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
//
//
//
//
//
//





import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:llama_flutter_android/llama_flutter_android.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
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

class _OpmC21ScreenBodyState extends State<OpmC21ScreenBody> {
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

  static const String _defaultModelFileName =
      'qwen2.5-0.5b-instruct-q4_k_m.gguf';

  static const String _defaultModelUrl =
      'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/'
      'qwen2.5-0.5b-instruct-q4_k_m.gguf?download=true';

  // Official Qwen2.5-0.5B-Instruct Q4_K_M GGUF size.
  // We validate the exact size + GGUF magic before trying to load it.
  static const int _expectedModelBytes = 491400032;


  late final TextEditingController askTextController;
  late final FocusNode askFocusNode;
  late final ScrollController chatScroll;
  final List<_LocalAiMessage> _messages = [];

  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  bool _isButtonHeld = false;
  String _lastWords = '';

  static const String _normalSystemPrompt =
      'You are Express ERP AI Assistant for PRAN-RFL ERP. '
      'You run entirely on the user\'s phone. '
      'Answer ordinary harmless questions directly from your pretrained knowledge. '
      'You do not have internet access, live browsing, or automatic access to live ERP/Oracle data. '
      'Never claim that you searched the internet or queried live ERP data unless such data is explicitly supplied in the prompt. '
      'If the user asks for current ERP transaction data that is not supplied, say that live ERP data is not available in this offline mode. '
      'Reply in the same language as the user when practical. '
      'Keep answers clear and useful.';


  @override
  void initState() {
    super.initState();
    askTextController = TextEditingController();
    askFocusNode = FocusNode();
    chatScroll = ScrollController();

    _initializeSpeech();

    // First page open:
    // 1) check app-private storage
    // 2) download Qwen only when missing
    // 3) load it automatically
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepareAndLoadDefaultModel();
    });
  }

  Future<Directory> _getModelDirectory() async {
    final appDir = await getApplicationSupportDirectory();
    final modelDir = Directory('${appDir.path}${Platform.pathSeparator}ai_models');

    if (!await modelDir.exists()) {
      await modelDir.create(recursive: true);
    }

    return modelDir;
  }

  Future<bool> _isValidModelFile(File file) async {
    try {
      if (!await file.exists()) return false;

      final size = await file.length();
      if (size != _expectedModelBytes) {
        debugPrint(
          'Invalid Qwen file size: $size, expected $_expectedModelBytes',
        );
        return false;
      }

      // Every GGUF file starts with ASCII "GGUF".
      final raf = await file.open(mode: FileMode.read);
      final header = await raf.read(4);
      await raf.close();

      return header.length == 4 &&
          header[0] == 0x47 &&
          header[1] == 0x47 &&
          header[2] == 0x55 &&
          header[3] == 0x46;
    } catch (e) {
      debugPrint('Model validation error: $e');
      return false;
    }
  }

  Future<void> _prepareAndLoadDefaultModel() async {
    if (_loadingModel || _downloadingModel || _modelLoaded) return;

    try {
      if (mounted) {
        setState(() {
          _modelStatus = 'Checking local Qwen model...';
        });
      }

      final modelDir = await _getModelDirectory();
      final modelFile = File(
        '${modelDir.path}${Platform.pathSeparator}$_defaultModelFileName',
      );

      _modelPath = modelFile.path;

      if (await _isValidModelFile(modelFile)) {
        if (mounted) {
          setState(() {
            _modelName = _defaultModelFileName;
            _modelStatus = 'Qwen model found • loading automatically...';
          });
        }

        // A short delay also avoids native teardown/reload races after
        // hot-restart or very fast page reopen.
        await Future<void>.delayed(const Duration(milliseconds: 450));

        await _loadModelFromPath(modelFile.path);
        return;
      }

      // Delete corrupt / partial / non-GGUF file and download a clean copy.
      if (await modelFile.exists()) {
        await modelFile.delete();
      }

      await _downloadDefaultModel(modelFile);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await _loadModelFromPath(modelFile.path);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadingModel = false;
        _downloadingModel = false;
        _modelLoaded = false;
        _modelStatus = 'AI model setup failed';
      });

      _showSnackBar('AI model setup error: $e');
    }
  }

  Future<void> _downloadDefaultModel(File targetFile) async {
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
          _downloadProgress = 0;
          _modelName = _defaultModelFileName;
          _modelStatus = 'First-time setup • downloading Qwen 2.5 0.5B...';
        });
      }

      final request = await client.getUrl(Uri.parse(_defaultModelUrl));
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

        // Avoid rebuilding the screen for every network packet.
        if (mounted &&
            now.difference(lastUiUpdate) >=
                const Duration(milliseconds: 150)) {
          final progress = totalBytes > 0
              ? receivedBytes / totalBytes
              : 0.0;

          setState(() {
            _downloadProgress = progress.clamp(0.0, 1.0);
            _modelStatus = totalBytes > 0
                ? 'Downloading Qwen • ${(_downloadProgress * 100).toStringAsFixed(1)}%'
                : 'Downloading Qwen • ${(receivedBytes / 1024 / 1024).toStringAsFixed(0)} MB';
          });

          lastUiUpdate = now;
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      final downloadedBytes = await tempFile.length();

      if (downloadedBytes != _expectedModelBytes) {
        throw Exception(
          'Downloaded model size is wrong: $downloadedBytes bytes '
              '(expected $_expectedModelBytes).',
        );
      }

      // Check GGUF magic before promoting .part to the final model file.
      final tempRaf = await tempFile.open(mode: FileMode.read);
      final tempHeader = await tempRaf.read(4);
      await tempRaf.close();

      final hasGgufMagic = tempHeader.length == 4 &&
          tempHeader[0] == 0x47 &&
          tempHeader[1] == 0x47 &&
          tempHeader[2] == 0x55 &&
          tempHeader[3] == 0x46;

      if (!hasGgufMagic) {
        throw Exception('Downloaded file is not a valid GGUF model.');
      }

      if (await targetFile.exists()) {
        await targetFile.delete();
      }

      await tempFile.rename(targetFile.path);

      if (mounted) {
        setState(() {
          _downloadingModel = false;
          _downloadProgress = 1;
          _modelStatus = 'Download complete • loading Qwen...';
        });
      }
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

  Future<void> _loadModelFromPath(String path) async {
    if (_loadingModel) return;

    final modelFile = File(path);

    try {
      final valid = await _isValidModelFile(modelFile);

      if (!valid) {
        throw Exception(
          'Saved Qwen model is missing, incomplete, or not a valid GGUF file.',
        );
      }

      debugPrint('Express ERP local model path: $path');
      debugPrint('Express ERP model bytes: ${await modelFile.length()}');

      if (mounted) {
        setState(() {
          _loadingModel = true;
          _modelLoaded = false;
          _modelName = _defaultModelFileName;
          _modelStatus = 'Preparing local Qwen model...';
        });
      }

      await _generationSubscription?.cancel();
      _generationSubscription = null;

      // Always start model loading from a fresh controller. This is much more
      // reliable after hot restart / page reopen / a previous failed load.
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
            ? 'Loading Qwen with GPU acceleration...'
            : 'Loading Qwen on CPU...';
      });

      try {
        await _llama.loadModel(
          modelPath: path,
          threads: 4,
          contextSize: 4096,
          gpuLayers: recommendedLayers,
        );
      } catch (gpuError, gpuStack) {
        // Vulkan/GPU recommendation is only a recommendation. If the device
        // rejects GPU offload, retry once on CPU instead of failing the page.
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
        _modelStatus = 'Ready';
      });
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
    await _prepareAndLoadDefaultModel();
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

  Future<void> _sendMessage() async {
    final text = askTextController.text.trim();

    if (text.isEmpty) return;
    if (!_modelLoaded) {
      _showSnackBar('Load a GGUF model first.');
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

    setState(() {
      _messages.add(_LocalAiMessage(role: 'user', text: text));
      _messages.add(_LocalAiMessage(role: 'assistant', text: ''));
      _generating = true;
      _modelStatus = 'AI is generating...';
    });

    _scrollToBottom();

    try {
      final recentHistory = _cleanRecentHistory(previousMessages);

      final chatMessages = <ChatMessage>[
        ChatMessage(
          role: 'system',
          content: _normalSystemPrompt,
        ),
        ...recentHistory.map(
              (message) => ChatMessage(
            role: message.role,
            content: message.text,
          ),
        ),
        ChatMessage(
          role: 'user',
          content: text,
        ),
      ];

      await _llama.clearContext();

      _generationSubscription = _llama
          .generateChat(
        messages: chatMessages,
        temperature: 0.60,
        topP: 0.90,
        topK: 40,
        repeatPenalty: 1.15,
        maxTokens: 384,
      )
          .listen(
            (token) {
          if (!mounted) return;
          setState(() {
            if (_messages.isNotEmpty &&
                _messages.last.role == 'assistant') {
              _messages.last.text += token;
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
          setState(() {
            _generating = false;
            _modelStatus = 'Ready';
          });
          _generationSubscription = null;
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
      _modelStatus = _modelLoaded ? 'Ready' : 'Load a GGUF model to start';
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
                      ? 'Express ERP AI'
                      : 'Express ERP AI • $_modelName',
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
              'Express ERP AI',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 7),
            Text(
              _modelLoaded
                  ? 'Ask anything. Qwen is loaded locally and responses are generated offline.'
                  : _downloadingModel
                  ? 'Qwen is being downloaded only for the first setup. Keep the app open until it finishes.'
                  : 'Qwen will be downloaded automatically if it is not already stored on this device.',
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
    _generationSubscription?.cancel();
    _speechToText.stop();
    askTextController.dispose();
    askFocusNode.dispose();
    chatScroll.dispose();
    _llama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'opm21${widget.fromName}'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Show model setup/status only until Qwen is ready.
            // After the first download + successful auto-load, this panel disappears.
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
