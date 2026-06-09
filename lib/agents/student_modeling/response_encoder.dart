import 'dart:math';
import 'package:shikshak_setu/data/models/adaptive_session.dart';

class EncodedResponse {
  final String studentId;
  final String competencyId;
  final List<double> embedding;
  final Map<String, double> features;

  const EncodedResponse({
    required this.studentId,
    required this.competencyId,
    required this.embedding,
    required this.features,
  });
}

class ResponseEncoder {
  final int embeddingDim;

  const ResponseEncoder({this.embeddingDim = 64});

  List<double> encode(StudentResponse response, {int? seed}) {
    final localSeed = seed ?? response.questionId.hashCode;
    final rng = Random(localSeed);
    final vec = List.filled(embeddingDim, 0.0);

    final responseVec = _hashVector(
      response.questionId.hashCode ^ (response.correct ? 1 : 0),
    );
    for (var i = 0; i < embeddingDim; i++) {
      vec[i] += responseVec[i];
    }

    if (response.selectedOption != null) {
      final optVec = _hashVector(response.selectedOption!.hashCode);
      for (var i = 0; i < embeddingDim; i++) {
        vec[i] += optVec[i] * 0.3;
      }
    }

    if (response.timeMs > 0) {
      final timeFeature = (response.timeMs / 30000.0).clamp(0.0, 1.0);
      vec[0] += timeFeature * 0.2;
    }

    final norm = sqrt(vec.fold(0.0, (s, v) => s + v * v));
    if (norm > 0) {
      for (var i = 0; i < embeddingDim; i++) {
        vec[i] /= norm;
      }
    }

    return vec;
  }

  EncodedResponse encodeWithFeatures(StudentResponse response) {
    final embedding = encode(response);
    final features = <String, double>{
      'correct': response.correct ? 1.0 : 0.0,
      'confidence': response.confidence,
      'normalizedTime': response.timeMs > 0
          ? (response.timeMs / 30000.0).clamp(0.0, 1.0)
          : 0.0,
      'attempts': response.attemptNumber.toDouble(),
    };

    return EncodedResponse(
      studentId: response.studentId,
      competencyId: response.questionId,
      embedding: embedding,
      features: features,
    );
  }

  List<List<double>> encodeBatch(List<StudentResponse> responses) {
    return responses.map((r) => encode(r)).toList();
  }

  Map<String, List<double>> groupByCompetency(List<StudentResponse> responses) {
    final grouped = <String, List<double>>{};
    for (final r in responses) {
      final emb = encode(r);
      grouped.putIfAbsent(r.questionId, () => []).addAll(emb);
    }
    return grouped;
  }

  List<double> _hashVector(int seed) {
    final rng = Random(seed);
    final vec = List.generate(embeddingDim, (_) => rng.nextDouble() * 2 - 1);
    final norm = sqrt(vec.fold(0.0, (s, v) => s + v * v));
    return norm > 0 ? vec.map((v) => v / norm).toList() : vec;
  }
}
