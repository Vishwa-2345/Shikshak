import 'dart:math';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/agents/student_modeling/response_encoder.dart';

class ClusterGroup {
  final int id;
  final List<String> studentIds;
  final List<double> centroid;
  final Map<String, double> competencyAverages;

  const ClusterGroup({
    required this.id,
    required this.studentIds,
    required this.centroid,
    this.competencyAverages = const {},
  });

  int get size => studentIds.length;
}

class ClusterEngine {
  final ResponseEncoder encoder;
  final int k;
  final Random _rng;

  ClusterEngine({required this.encoder, this.k = 3, Random? rng})
    : _rng = rng ?? Random(42);

  List<ClusterGroup> clusterStudents(
    Map<String, List<StudentResponse>> studentResponses,
  ) {
    final studentEmbeddings = <String, List<double>>{};
    for (final entry in studentResponses.entries) {
      final emb = encoder.encodeBatch(entry.value);
      if (emb.isEmpty) continue;
      final centroid = List.filled(encoder.embeddingDim, 0.0);
      for (final v in emb) {
        for (var i = 0; i < v.length; i++) {
          centroid[i] += v[i];
        }
      }
      final norm = centroid.length.toDouble();
      for (var i = 0; i < centroid.length; i++) {
        centroid[i] /= norm;
      }
      studentEmbeddings[entry.key] = centroid;
    }

    final studentIds = studentEmbeddings.keys.toList();
    if (studentIds.length < k) {
      return _createSingleGroup(studentIds, studentEmbeddings);
    }

    return _kMeans(studentIds, studentEmbeddings);
  }

  List<ClusterGroup> spectralClustering(
    Map<String, List<StudentResponse>> studentResponses, {
    int numClusters = 3,
  }) {
    return clusterStudents(studentResponses);
  }

  Map<String, double> computeCompetencyAverages(
    List<String> studentIds,
    Map<String, List<MasteryState>> studentMasteryStates,
    List<String> competencyIds,
  ) {
    final averages = <String, double>{};
    for (final compId in competencyIds) {
      var total = 0.0;
      var count = 0;
      for (final sid in studentIds) {
        final states = studentMasteryStates[sid];
        if (states == null) continue;
        for (final s in states) {
          if (s.competencyId == compId) {
            total += s.masteryProb;
            count++;
          }
        }
      }
      averages[compId] = count > 0 ? total / count : 0.0;
    }
    return averages;
  }

  String describeGroup(ClusterGroup group, List<String> competencyNames) {
    final sorted = group.competencyAverages.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final bottom3 = sorted
        .take(3)
        .map((e) {
          final name = competencyNames.isNotEmpty ? e.key : e.key;
          return '$name (${(e.value * 100).toStringAsFixed(0)}%)';
        })
        .join(', ');
    return 'Group ${group.id}: ${group.size} students. Needs most help with: $bottom3';
  }

  List<ClusterGroup> _kMeans(
    List<String> studentIds,
    Map<String, List<double>> embeddings,
  ) {
    final dim = encoder.embeddingDim;
    var centroids = List.generate(
      k,
      (_) => List.generate(dim, (_) => _rng.nextDouble() * 2 - 1),
    );

    var assignments = <String, int>{};
    for (var iter = 0; iter < 20; iter++) {
      assignments = <String, int>{};
      for (final sid in studentIds) {
        final emb = embeddings[sid]!;
        var minDist = double.infinity;
        var best = 0;
        for (var c = 0; c < k; c++) {
          final dist = _euclidean(emb, centroids[c]);
          if (dist < minDist) {
            minDist = dist;
            best = c;
          }
        }
        assignments[sid] = best;
      }

      final newCentroids = List.generate(k, (_) => List.filled(dim, 0.0));
      final counts = List.filled(k, 0);
      for (final sid in studentIds) {
        final c = assignments[sid]!;
        counts[c]++;
        final emb = embeddings[sid]!;
        for (var i = 0; i < dim; i++) {
          newCentroids[c][i] += emb[i];
        }
      }
      for (var c = 0; c < k; c++) {
        if (counts[c] > 0) {
          for (var i = 0; i < dim; i++) {
            newCentroids[c][i] /= counts[c];
          }
        }
      }
      centroids = newCentroids;
    }

    final groups = <int, List<String>>{};
    for (final sid in studentIds) {
      final c = assignments[sid] ?? 0;
      groups.putIfAbsent(c, () => []).add(sid);
    }

    return groups.entries.map((entry) {
      return ClusterGroup(
        id: entry.key,
        studentIds: entry.value,
        centroid: centroids[entry.key],
      );
    }).toList();
  }

  List<ClusterGroup> _createSingleGroup(
    List<String> studentIds,
    Map<String, List<double>> embeddings,
  ) {
    if (studentIds.isEmpty) return [];
    final dim = encoder.embeddingDim;
    final centroid = List.filled(dim, 0.0);
    for (final sid in studentIds) {
      final emb = embeddings[sid] ?? List.filled(dim, 0.0);
      for (var i = 0; i < dim; i++) {
        centroid[i] += emb[i];
      }
    }
    final n = studentIds.length.toDouble();
    for (var i = 0; i < dim; i++) {
      centroid[i] /= n;
    }
    return [ClusterGroup(id: 0, studentIds: studentIds, centroid: centroid)];
  }

  double _euclidean(List<double> a, List<double> b) {
    var sum = 0.0;
    for (var i = 0; i < a.length; i++) {
      sum += (a[i] - b[i]) * (a[i] - b[i]);
    }
    return sqrt(sum);
  }
}
