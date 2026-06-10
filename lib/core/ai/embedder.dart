import 'dart:math';
import 'package:shikshak_setu/core/knowledge/vector_store.dart';
import 'package:shikshak_setu/core/ai/model_manager.dart' show ModelType;
import 'package:shikshak_setu/core/ai/tflite_service.dart';

class Embedder {
  final int dimension;
  TfliteService? _tflite;

  Embedder({this.dimension = 384});

  void attachTflite(TfliteService service) {
    _tflite = service;
  }

  List<double> embed(String text) {
    final tflite = _tflite;
    if (tflite != null && tflite.isLoaded(ModelType.embedder)) {
      return _embedTflite(text, tflite);
    }
    return _embedHash(text);
  }

  List<double> _embedHash(String text) {
    final normalized = text.toLowerCase().trim();
    final words = normalized
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final vector = List.filled(dimension, 0.0);

    if (words.isEmpty) return vector;

    for (var i = 0; i < words.length; i++) {
      final seed = words[i].hashCode;
      final wordVec = _hashVector(seed);
      for (var j = 0; j < dimension; j++) {
        vector[j] += wordVec[j];
      }
    }

    final norm = sqrt(vector.fold(0.0, (sum, v) => sum + v * v));
    if (norm > 0) {
      for (var i = 0; i < dimension; i++) {
        vector[i] /= norm;
      }
    }

    return vector;
  }

  List<double> _embedTflite(String text, TfliteService tflite) {
    final hashResult = _embedHash(text);
    return tflite.runEmbedding(ModelType.embedder, hashResult);
  }

  VectorDocument embedDocument(
    String id,
    String text, {
    Map<String, dynamic>? metadata,
  }) {
    return VectorDocument(
      id: id,
      embedding: embed(text),
      metadata: metadata ?? {},
    );
  }

  List<double> embedCompetency({
    required String title,
    required String description,
    required List<String> keywords,
  }) {
    final combined = '$title $description ${keywords.join(' ')}';
    return embed(combined);
  }

  double similarity(List<double> a, List<double> b) {
    double dotProduct = 0;
    double normA = 0;
    double normB = 0;
    for (var i = 0; i < a.length; i++) {
      dotProduct += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    final denom = sqrt(normA) * sqrt(normB);
    if (denom == 0) return 0;
    return dotProduct / denom;
  }

  List<double> _hashVector(int seed) {
    final localRand = Random(seed);
    final vec = List.generate(dimension, (_) => _gaussianSample(localRand));
    final norm = sqrt(vec.fold(0.0, (sum, v) => sum + v * v));
    return norm > 0 ? vec.map((v) => v / norm).toList() : vec;
  }

  double _gaussianSample(Random rng) {
    final u1 = rng.nextDouble();
    final u2 = rng.nextDouble();
    return sqrt(-2 * log(u1 + 1e-10)) * cos(2 * pi * u2);
  }
}
