import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/ai/model_manager.dart';
import 'package:shikshak_setu/core/ai/intent_classifier.dart';
import 'package:shikshak_setu/core/ai/keyword_spotter.dart';
import 'package:shikshak_setu/core/ai/bubble_ocr.dart';
import 'package:shikshak_setu/core/ai/embedder.dart';
import 'package:shikshak_setu/core/ai/teacher_llm.dart';
import 'package:shikshak_setu/data/models/teacher_action.dart';
import 'package:shikshak_setu/core/knowledge/vector_store.dart';

class AiRuntime {
  final ModelManager modelManager;
  final IntentClassifier intentClassifier;
  final KeywordSpotter keywordSpotter;
  final BubbleOcr bubbleOcr;
  final Embedder embedder;
  final TeacherLlm teacherLlm;

  AiRuntime({
    required this.modelManager,
    required this.intentClassifier,
    required this.keywordSpotter,
    required this.bubbleOcr,
    required this.embedder,
    required this.teacherLlm,
  });

  Future<IntentClassification> classifyIntent(String transcript) async {
    await modelManager.load(ModelType.intentClassifier);
    return intentClassifier.classify(transcript);
  }

  KeywordMatchResult spotKeywords({
    required String spokenText,
    required List<String> expectedKeywords,
  }) {
    return keywordSpotter.match(
      spokenText: spokenText,
      expectedKeywords: expectedKeywords,
    );
  }

  OcrResult processBubbleSheet(List<int> imageBytes) {
    return bubbleOcr.processImage(imageBytes);
  }

  List<double> embed(String text) {
    return embedder.embed(text);
  }

  VectorDocument embedDocument(
    String id,
    String text, {
    Map<String, dynamic>? metadata,
  }) {
    return embedder.embedDocument(id, text, metadata: metadata);
  }

  Future<LlmGenerationResult> generateGapSummary({
    required String studentName,
    required double masteryProb,
    required int gapsFound,
    required List<String> gapCompetencyNames,
  }) async {
    await modelManager.load(ModelType.teacherLlm);
    return teacherLlm.generateGapSummary(
      studentName: studentName,
      masteryProb: masteryProb,
      gapsFound: gapsFound,
      gapCompetencyNames: gapCompetencyNames,
    );
  }

  Future<LlmGenerationResult> generateRemediation({
    required String competencyName,
    required String subject,
    required String grade,
  }) async {
    await modelManager.load(ModelType.teacherLlm);
    return teacherLlm.generateRemediationSuggestion(
      competencyName: competencyName,
      subject: subject,
      grade: grade,
    );
  }

  Future<LlmGenerationResult> generateScript({
    required String competencyName,
    required String grade,
    required List<String> gapAreas,
  }) async {
    await modelManager.load(ModelType.teacherLlm);
    return teacherLlm.generateTeachingScript(
      competencyName: competencyName,
      grade: grade,
      gapAreas: gapAreas,
    );
  }

  Future<LlmGenerationResult> generateDiagnosticReport({
    required String className,
    required int studentCount,
    required List<String> topGaps,
  }) async {
    await modelManager.load(ModelType.teacherLlm);
    return teacherLlm.generateDiagnosticReport(
      className: className,
      studentCount: studentCount,
      topGaps: topGaps,
    );
  }

  int get loadedModels => modelManager.loadedCount;

  int get totalModelSize => modelManager.totalLoadedSize;

  int get availableMemory => modelManager.availableMemory;

  Future<void> dispose() async {
    await modelManager.unloadAll();
  }
}

final aiRuntimeProvider = Provider<AiRuntime>((ref) {
  final modelManager = ModelManager();
  modelManager.registerAll();
  return AiRuntime(
    modelManager: modelManager,
    intentClassifier: IntentClassifier(),
    keywordSpotter: KeywordSpotter(),
    bubbleOcr: BubbleOcr(),
    embedder: Embedder(),
    teacherLlm: TeacherLlm(),
  );
});
