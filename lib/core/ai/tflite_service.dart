import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'model_manager.dart' show ModelType;

class TfliteService {
  final Map<ModelType, Interpreter> _interpreters = {};

  bool isLoaded(ModelType type) => _interpreters.containsKey(type);

  Future<bool> loadModel(ModelType type, String assetPath) async {
    try {
      final interpreter = await _loadInterpreter(assetPath);
      _interpreters[type] = interpreter;
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> unloadModel(ModelType type) async {
    final interpreter = _interpreters.remove(type);
    interpreter?.close();
  }

  Interpreter? getInterpreter(ModelType type) => _interpreters[type];

  List<int> get inputShape {
    final first = _interpreters.values.firstOrNull;
    if (first == null) return [1, 384];
    try {
      return first.getInputTensor(0).shape;
    } catch (_) {
      return [1, 384];
    }
  }

  List<double> runEmbedding(ModelType type, List<double> input) {
    final interpreter = _interpreters[type];
    if (interpreter == null) return input;

    final outputShape = interpreter.getOutputTensor(0).shape;
    final outputLength = outputShape.length >= 2
        ? outputShape[outputShape.length - 1]
        : input.length;
    var output = List.filled(outputLength, 0.0);

    final inputTensor = [input];

    try {
      interpreter.run(inputTensor, output);
    } catch (_) {
      output = input;
    }

    return output;
  }

  double runBinaryClassifier(ModelType type, List<double> input) {
    final interpreter = _interpreters[type];
    if (interpreter == null) return 0.0;

    var output = List.filled(1, 0.0);
    try {
      interpreter.run([input], output);
    } catch (_) {
      return 0.0;
    }

    return output[0];
  }

  Future<Interpreter> _loadInterpreter(String assetPath) async {
    try {
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/$assetPath';
      final file = File(filePath);

      if (!await file.exists()) {
        await file.create(recursive: true);
        final data = await rootBundle.load('assets/$assetPath');
        await file.writeAsBytes(data.buffer.asUint8List());
      }

      return Interpreter.fromFile(file);
    } catch (_) {
      return Interpreter.fromAsset(assetPath);
    }
  }

  Future<void> dispose() async {
    for (final interpreter in _interpreters.values) {
      interpreter.close();
    }
    _interpreters.clear();
  }
}
