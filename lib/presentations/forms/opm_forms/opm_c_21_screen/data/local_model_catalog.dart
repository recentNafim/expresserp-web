import '../models/local_model_option.dart';

abstract final class LocalModelCatalog {
  static const String defaultModelId = 'qwen2.5-0.5b';

  static const List<LocalModelOption> availableModels = [
    LocalModelOption(
      id: 'qwen2.5-0.5b',
      displayName: 'Qwen 2.5 0.5B • Default',
      fileName: 'qwen2.5-0.5b-instruct-q4_k_m.gguf',
      downloadUrl:
          'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/'
          'qwen2.5-0.5b-instruct-q4_k_m.gguf?download=true',
      sizeLabel: '~491 MB',
      description: 'First-time default • multilingual • lightweight',
    ),
    LocalModelOption(
      id: 'qwen3-0.6b-bn',
      displayName: 'Qwen3 0.6B • Bangla',
      fileName: 'Qwen_Qwen3-0.6B-Q4_K_M.gguf',
      downloadUrl:
          'https://huggingface.co/bartowski/Qwen_Qwen3-0.6B-GGUF/resolve/main/'
          'Qwen_Qwen3-0.6B-Q4_K_M.gguf?download=true',
      sizeLabel: '~484 MB',
      description: 'Bengali + multilingual • recommended',
    ),
    LocalModelOption(
      id: 'gemma3-270m-bn',
      displayName: 'Gemma 3 270M • Bangla',
      fileName: 'gemma-3-270m-it-q4_k_m.gguf',
      downloadUrl:
          'https://huggingface.co/gguf-org/gemma-3-270m-it-gguf/resolve/main/'
          'gemma-3-270m-it-q4_k_m.gguf?download=true',
      sizeLabel: '~253 MB',
      description: 'Bangla + multilingual • fastest',
    ),
    LocalModelOption(
      id: 'gemma3-1b-bn',
      displayName: 'Gemma 3 1B • Bangla',
      fileName: 'gemma-3-1b-it-Q4_K_M.gguf',
      downloadUrl:
          'https://huggingface.co/ggml-org/gemma-3-1b-it-GGUF/resolve/main/'
          'gemma-3-1b-it-Q4_K_M.gguf?download=true',
      sizeLabel: '~806 MB',
      description: 'Bangla + multilingual • balanced',
    ),
    LocalModelOption(
      id: 'qwen3-1.7b-bn',
      displayName: 'Qwen3 1.7B • Bangla',
      fileName: 'Qwen_Qwen3-1.7B-Q4_K_M.gguf',
      downloadUrl:
          'https://huggingface.co/bartowski/Qwen_Qwen3-1.7B-GGUF/resolve/main/'
          'Qwen_Qwen3-1.7B-Q4_K_M.gguf?download=true',
      sizeLabel: '~1.28 GB',
      description: 'Bengali + multilingual • best quality here',
    ),
    LocalModelOption(
      id: 'qwen2.5-1.5b',
      displayName: 'Qwen 2.5 1.5B',
      fileName: 'qwen2.5-1.5b-instruct-q4_k_m.gguf',
      downloadUrl:
          'https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/'
          'qwen2.5-1.5b-instruct-q4_k_m.gguf?download=true',
      sizeLabel: '~1.12 GB',
      description: 'Multilingual • stronger fallback',
    ),
  ];

  static LocalModelOption get defaultModel => availableModels.firstWhere(
        (model) => model.id == defaultModelId,
      );
}
