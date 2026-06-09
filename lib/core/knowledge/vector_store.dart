import 'dart:math';

class VectorDocument {
  final String id;
  final List<double> embedding;
  final Map<String, dynamic> metadata;

  const VectorDocument({
    required this.id,
    required this.embedding,
    this.metadata = const {},
  });
}

class VectorSearchResult {
  final String id;
  final double score;
  final Map<String, dynamic> metadata;

  const VectorSearchResult({
    required this.id,
    required this.score,
    this.metadata = const {},
  });
}

class VectorStore {
  final int _dimension;
  final List<VectorDocument> _documents = [];
  final Map<String, int> _index = {};

  VectorStore({int dimension = 384}) : _dimension = dimension;

  int get count => _documents.length;

  int get dimension => _dimension;

  void add(VectorDocument doc) {
    if (doc.embedding.length != _dimension) {
      throw ArgumentError(
        'Embedding dimension ${doc.embedding.length} != $_dimension',
      );
    }
    _index[doc.id] = _documents.length;
    _documents.add(doc);
  }

  void addAll(List<VectorDocument> docs) {
    for (final doc in docs) {
      add(doc);
    }
  }

  void remove(String id) {
    final pos = _index[id];
    if (pos != null) {
      _documents.removeAt(pos);
      _index.remove(id);
      for (var i = pos; i < _documents.length; i++) {
        _index[_documents[i].id] = i;
      }
    }
  }

  VectorDocument? get(String id) {
    final pos = _index[id];
    if (pos == null) return null;
    return _documents[pos];
  }

  List<VectorSearchResult> search({
    required List<double> query,
    int topK = 10,
    double minScore = 0.0,
  }) {
    if (query.length != _dimension) {
      throw ArgumentError('Query dimension ${query.length} != $_dimension');
    }
    final scores = <_ScoredResult>[];
    for (final doc in _documents) {
      final score = _cosineSimilarity(query, doc.embedding);
      if (score >= minScore) {
        scores.add(_ScoredResult(doc.id, score, doc.metadata));
      }
    }
    scores.sort((a, b) => b.score.compareTo(a.score));
    return scores
        .take(topK)
        .map(
          (s) => VectorSearchResult(
            id: s.id,
            score: s.score,
            metadata: s.metadata,
          ),
        )
        .toList();
  }

  List<VectorSearchResult> searchByMetadata({
    required Map<String, dynamic> filter,
    int topK = 10,
  }) {
    final results = <VectorSearchResult>[];
    for (final doc in _documents) {
      bool matches = true;
      for (final entry in filter.entries) {
        if (doc.metadata[entry.key] != entry.value) {
          matches = false;
          break;
        }
      }
      if (matches) {
        results.add(
          VectorSearchResult(id: doc.id, score: 1.0, metadata: doc.metadata),
        );
      }
    }
    return results.take(topK).toList();
  }

  void clear() {
    _documents.clear();
    _index.clear();
  }

  double _cosineSimilarity(List<double> a, List<double> b) {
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
}

class _ScoredResult {
  final String id;
  final double score;
  final Map<String, dynamic> metadata;

  const _ScoredResult(this.id, this.score, this.metadata);
}
