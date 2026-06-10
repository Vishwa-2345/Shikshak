import 'package:shikshak_setu/core/ai/tflite_service.dart';

enum ModelType {
  intentClassifier,
  keywordSpotter,
  bubbleOcr,
  embedder,
  teacherLlm,
}

enum ModelStatus { unloaded, loading, loaded, error }

class ModelInfo {
  final ModelType type;
  final String assetPath;
  final int sizeBytes;
  final ModelStatus status;
  final String? error;

  const ModelInfo({
    required this.type,
    required this.assetPath,
    required this.sizeBytes,
    this.status = ModelStatus.unloaded,
    this.error,
  });

  ModelInfo copyWith({ModelStatus? status, String? error}) {
    return ModelInfo(
      type: type,
      assetPath: assetPath,
      sizeBytes: sizeBytes,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }

  String get label {
    switch (type) {
      case ModelType.intentClassifier:
        return 'Intent Classifier (2MB)';
      case ModelType.keywordSpotter:
        return 'Keyword Spotter (1MB)';
      case ModelType.bubbleOcr:
        return 'Bubble OCR (3MB)';
      case ModelType.embedder:
        return 'Embedding Model (8MB)';
      case ModelType.teacherLlm:
        return 'Teacher LLM (26MB)';
    }
  }
}

class ModelManager {
  final Map<ModelType, ModelInfo> _models = {};
  final Map<ModelType, Object?> _loadedModels = {};
  final int maxMemoryBytes;

  ModelManager({this.maxMemoryBytes = 40 * 1024 * 1024});

  T? get<T>(ModelType type) {
    final model = _loadedModels[type];
    if (model is T) return model;
    return null;
  }

  int get totalLoadedSize => _models.values
      .where((m) => m.status == ModelStatus.loaded)
      .fold(0, (sum, m) => sum + m.sizeBytes);

  int get availableMemory => maxMemoryBytes - totalLoadedSize;

  void register(ModelInfo info) {
    _models[info.type] = info;
  }

  void registerAll() {
    register(
      ModelInfo(
        type: ModelType.intentClassifier,
        assetPath: 'models/intent_classifier.tflite',
        sizeBytes: 2 * 1024 * 1024,
      ),
    );
    register(
      ModelInfo(
        type: ModelType.keywordSpotter,
        assetPath: 'models/keyword_spotter.tflite',
        sizeBytes: 1 * 1024 * 1024,
      ),
    );
    register(
      ModelInfo(
        type: ModelType.bubbleOcr,
        assetPath: 'models/bubble_ocr.tflite',
        sizeBytes: 3 * 1024 * 1024,
      ),
    );
    register(
      ModelInfo(
        type: ModelType.embedder,
        assetPath: 'models/embedder.tflite',
        sizeBytes: 8 * 1024 * 1024,
      ),
    );
    register(
      ModelInfo(
        type: ModelType.teacherLlm,
        assetPath: 'models/teacher_llm.gguf',
        sizeBytes: 26 * 1024 * 1024,
      ),
    );
  }

  Future<bool> load(ModelType type) async {
    final info = _models[type];
    if (info == null) return false;
    if (info.status == ModelStatus.loaded) return true;

    if (availableMemory < info.sizeBytes) {
      await _unloadLeastUsed();
    }

    _models[type] = info.copyWith(status: ModelStatus.loading);
    try {
      final model = await _loadFromDisk(info);
      _loadedModels[type] = model;
      _models[type] = info.copyWith(status: ModelStatus.loaded);
      return true;
    } catch (e) {
      _models[type] = info.copyWith(
        status: ModelStatus.error,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> unload(ModelType type) async {
    _loadedModels.remove(type);
    final info = _models[type];
    if (info != null) {
      _models[type] = info.copyWith(status: ModelStatus.unloaded);
    }
    return true;
  }

  ModelStatus status(ModelType type) =>
      _models[type]?.status ?? ModelStatus.unloaded;

  List<ModelInfo> get allModels => _models.values.toList();

  List<ModelInfo> get loadedModels =>
      _models.values.where((m) => m.status == ModelStatus.loaded).toList();

  int get loadedCount =>
      _models.values.where((m) => m.status == ModelStatus.loaded).length;

  Future<void> loadAll() async {
    for (final type in ModelType.values) {
      await load(type);
    }
  }

  Future<void> unloadAll() async {
    for (final type in _loadedModels.keys.toList()) {
      await unload(type);
    }
  }

  Future<Object> _loadFromDisk(ModelInfo info) async {
    final service = TfliteService();
    final loaded = await service.loadModel(info.type, info.assetPath);
    if (loaded) return service;
    await Future.delayed(const Duration(milliseconds: 50));
    return Object();
  }

  Future<void> _unloadLeastUsed() async {
    if (_loadedModels.isEmpty) return;
    final first = _loadedModels.keys.first;
    await unload(first);
  }
}
