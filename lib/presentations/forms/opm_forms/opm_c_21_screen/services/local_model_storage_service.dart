import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/local_model_option.dart';

typedef ModelDownloadProgress = void Function(
  double progress,
  int receivedBytes,
  int totalBytes,
);

class LocalModelStorageService {
  const LocalModelStorageService();

  Future<Directory> getModelDirectory() async {
    final appDir = await getApplicationSupportDirectory();
    final modelDir = Directory(
      '${appDir.path}${Platform.pathSeparator}ai_models',
    );

    if (!await modelDir.exists()) {
      await modelDir.create(recursive: true);
    }

    return modelDir;
  }

  Future<File> modelFileFor(LocalModelOption model) async {
    final modelDir = await getModelDirectory();
    return File(
      '${modelDir.path}${Platform.pathSeparator}${model.fileName}',
    );
  }

  Future<File> selectedModelMarkerFile() async {
    final modelDir = await getModelDirectory();
    return File(
      '${modelDir.path}${Platform.pathSeparator}selected_model.txt',
    );
  }

  Future<LocalModelOption> readLastSelectedModel({
    required List<LocalModelOption> models,
    required LocalModelOption defaultModel,
  }) async {
    try {
      final marker = await selectedModelMarkerFile();
      if (!await marker.exists()) return defaultModel;

      final savedId = (await marker.readAsString()).trim();
      for (final model in models) {
        if (model.id == savedId) return model;
      }
    } catch (_) {}

    return defaultModel;
  }

  Future<void> saveLastSelectedModel(LocalModelOption model) async {
    final marker = await selectedModelMarkerFile();
    await marker.writeAsString(model.id, flush: true);
  }

  Future<bool> isValidModelFile(File file) async {
    RandomAccessFile? raf;

    try {
      if (!await file.exists()) return false;

      final size = await file.length();
      if (size < 1024 * 1024) return false;

      raf = await file.open(mode: FileMode.read);
      final header = await raf.read(4);

      return header.length == 4 &&
          header[0] == 0x47 &&
          header[1] == 0x47 &&
          header[2] == 0x55 &&
          header[3] == 0x46;
    } finally {
      await raf?.close();
    }
  }

  Future<Set<String>> findDownloadedModelIds(
    List<LocalModelOption> models,
  ) async {
    final downloaded = <String>{};

    for (final model in models) {
      final file = await modelFileFor(model);
      if (await isValidModelFile(file)) {
        downloaded.add(model.id);
      }
    }

    return downloaded;
  }

  Future<void> downloadModel({
    required LocalModelOption model,
    required File targetFile,
    required ModelDownloadProgress onProgress,
  }) async {
    final tempFile = File('${targetFile.path}.part');

    if (await tempFile.exists()) {
      await tempFile.delete();
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30);

    IOSink? sink;

    try {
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
        if (now.difference(lastUiUpdate) >= const Duration(milliseconds: 150)) {
          final progress = totalBytes > 0 ? receivedBytes / totalBytes : 0.0;
          onProgress(progress.clamp(0.0, 1.0), receivedBytes, totalBytes);
          lastUiUpdate = now;
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (!await isValidModelFile(tempFile)) {
        throw Exception(
          'Downloaded file is incomplete or not a valid GGUF model.',
        );
      }

      if (await targetFile.exists()) {
        await targetFile.delete();
      }

      await tempFile.rename(targetFile.path);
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
}
