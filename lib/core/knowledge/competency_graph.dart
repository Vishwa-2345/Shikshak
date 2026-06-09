import 'dart:collection';
import 'package:shikshak_setu/data/models/competency.dart';

class GraphEdge {
  final String from;
  final String to;

  const GraphEdge({required this.from, required this.to});
}

class CompetencyGraph {
  final Map<String, Competency> _nodes = {};
  final Map<String, List<String>> _adjacency = {};
  final Map<String, List<String>> _reverseAdjacency = {};

  CompetencyGraph();

  factory CompetencyGraph.fromList(List<Competency> competencies) {
    final graph = CompetencyGraph();
    for (final c in competencies) {
      graph._nodes[c.id] = c;
      graph._adjacency.putIfAbsent(c.id, () => []);
      graph._reverseAdjacency.putIfAbsent(c.id, () => []);
    }
    for (final c in competencies) {
      for (final prereqId in c.prerequisites) {
        if (graph._nodes.containsKey(prereqId)) {
          graph._adjacency[prereqId]!.add(c.id);
          graph._reverseAdjacency[c.id]!.add(prereqId);
        }
      }
    }
    return graph;
  }

  Competency? get(String id) => _nodes[id];

  List<Competency> get all => _nodes.values.toList();

  List<Competency> getBySubjectAndGrade(String subject, String grade) {
    return _nodes.values
        .where((c) => c.subject == subject && c.grade == grade)
        .toList();
  }

  List<Competency> getByGrade(String grade) {
    return _nodes.values.where((c) => c.grade == grade).toList();
  }

  List<Competency> prerequisites(Competency competency) {
    return competency.prerequisites
        .map((id) => _nodes[id])
        .where((c) => c != null)
        .cast<Competency>()
        .toList();
  }

  List<Competency> dependents(Competency competency) {
    return (_adjacency[competency.id] ?? [])
        .map((id) => _nodes[id])
        .where((c) => c != null)
        .cast<Competency>()
        .toList();
  }

  List<List<Competency>> levelOrder() {
    final inDegree = <String, int>{};
    for (final id in _nodes.keys) {
      inDegree[id] = _reverseAdjacency[id]?.length ?? 0;
    }
    final queue = Queue<String>();
    for (final entry in inDegree.entries) {
      if (entry.value == 0) queue.add(entry.key);
    }
    final levels = <List<Competency>>[];
    while (queue.isNotEmpty) {
      final levelSize = queue.length;
      final level = <Competency>[];
      for (var i = 0; i < levelSize; i++) {
        final id = queue.removeFirst();
        level.add(_nodes[id]!);
        for (final dependent in (_adjacency[id] ?? [])) {
          inDegree[dependent] = inDegree[dependent]! - 1;
          if (inDegree[dependent] == 0) queue.add(dependent);
        }
      }
      levels.add(level);
    }
    return levels;
  }

  List<String> computeAssessmentPath(String targetId) {
    final visited = <String>{};
    final path = <String>[];
    void dfs(String id) {
      if (visited.contains(id)) return;
      visited.add(id);
      for (final prereqId in (_reverseAdjacency[id] ?? [])) {
        dfs(prereqId);
      }
      path.add(id);
    }

    dfs(targetId);
    return path.where((id) => id != targetId).toList() + [targetId];
  }

  List<Competency> missingPrerequisites(
    String targetId,
    Set<String> masteredIds,
  ) {
    final needed = computeAssessmentPath(targetId);
    return needed
        .where((id) => !masteredIds.contains(id) && id != targetId)
        .map((id) => _nodes[id])
        .where((c) => c != null)
        .cast<Competency>()
        .toList();
  }

  List<List<Competency>> clusterByDifficulty(String subject, String grade) {
    final competencies = getBySubjectAndGrade(subject, grade);
    final sorted = List<Competency>.from(competencies)
      ..sort((a, b) => a.difficulty.compareTo(b.difficulty));
    final easy = sorted.where((c) => c.difficulty < 0.4).toList();
    final medium = sorted
        .where((c) => c.difficulty >= 0.4 && c.difficulty < 0.7)
        .toList();
    final hard = sorted.where((c) => c.difficulty >= 0.7).toList();
    return [easy, medium, hard];
  }

  bool hasCycle() {
    const white = 0, gray = 1, black = 2;
    final color = <String, int>{};
    for (final id in _nodes.keys) {
      color[id] = white;
    }
    bool dfs(String id) {
      color[id] = gray;
      for (final neighbor in (_adjacency[id] ?? [])) {
        if (color[neighbor] == gray) return true;
        if (color[neighbor] == white && dfs(neighbor)) return true;
      }
      color[id] = black;
      return false;
    }

    for (final id in _nodes.keys) {
      if (color[id] == white && dfs(id)) return true;
    }
    return false;
  }

  CompetencyGraph subgraph(List<String> ids) {
    final subset = ids
        .map((id) => _nodes[id])
        .where((c) => c != null)
        .cast<Competency>()
        .toList();
    return CompetencyGraph.fromList(subset);
  }

  int get nodeCount => _nodes.length;

  int get edgeCount {
    var count = 0;
    for (final edges in _adjacency.values) {
      count += edges.length;
    }
    return count;
  }
}
