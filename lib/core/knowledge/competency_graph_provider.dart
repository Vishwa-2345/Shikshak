import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/competency.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';

final competencyMapProvider = FutureProvider<List<Competency>>((ref) async {
  final json = await rootBundle.loadString('assets/competency_map.json');
  final List<dynamic> data = jsonDecode(json);
  return data.map((c) => Competency.fromJson(c)).toList();
});

final competencyGraphProvider = FutureProvider<CompetencyGraph>((ref) async {
  final competencies = await ref.watch(competencyMapProvider.future);
  return CompetencyGraph.fromList(competencies);
});
