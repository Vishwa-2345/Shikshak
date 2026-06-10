import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';
import 'package:shikshak_setu/core/knowledge/competency_graph.dart';

class GapSummaryItem {
  final String competencyId;
  final String competencyName;
  final String competencyNameLocal;
  final double severity;
  final double masteryProb;
  final bool confirmedByTeacher;
  final String? suggestedAction;

  const GapSummaryItem({
    required this.competencyId,
    required this.competencyName,
    required this.competencyNameLocal,
    required this.severity,
    required this.masteryProb,
    this.confirmedByTeacher = false,
    this.suggestedAction,
  });
}

class StudentGapSummary {
  final String studentId;
  final String studentName;
  final double overallMastery;
  final int totalGaps;
  final int confirmedGaps;
  final List<GapSummaryItem> gaps;

  const StudentGapSummary({
    required this.studentId,
    required this.studentName,
    required this.overallMastery,
    required this.totalGaps,
    required this.confirmedGaps,
    required this.gaps,
  });
}

class ClassGapSummary {
  final String className;
  final int totalStudents;
  final int studentsWithGaps;
  final double classAverageMastery;
  final Map<String, int> gapFrequency;
  final List<String> topGaps;
  final List<StudentGapSummary> studentSummaries;

  const ClassGapSummary({
    required this.className,
    required this.totalStudents,
    required this.studentsWithGaps,
    required this.classAverageMastery,
    required this.gapFrequency,
    required this.topGaps,
    required this.studentSummaries,
  });
}

class GapSummarizer {
  final CompetencyGraph graph;

  const GapSummarizer({required this.graph});

  StudentGapSummary summarizeStudentGaps({
    required String studentId,
    required String studentName,
    required List<LearningGap> gaps,
    required Map<String, MasteryState> masteryStates,
  }) {
    final items = <GapSummaryItem>[];
    double totalMastery = 0.0;
    int masteryCount = 0;

    for (final gap in gaps) {
      final comp = graph.get(gap.competencyId);
      final state = masteryStates[gap.competencyId];

      items.add(
        GapSummaryItem(
          competencyId: gap.competencyId,
          competencyName: comp?.title ?? gap.competencyId,
          competencyNameLocal: comp?.titleLocal ?? gap.competencyId,
          severity: gap.severity,
          masteryProb: state?.masteryProb ?? 0.0,
          confirmedByTeacher: gap.confirmedByTeacher,
          suggestedAction: _suggestAction(gap.severity),
        ),
      );

      if (state != null) {
        totalMastery += state.masteryProb;
        masteryCount++;
      }
    }

    items.sort((a, b) => b.severity.compareTo(a.severity));

    final confirmedCount = gaps.where((g) => g.confirmedByTeacher).length;

    return StudentGapSummary(
      studentId: studentId,
      studentName: studentName,
      overallMastery: masteryCount > 0 ? totalMastery / masteryCount : 0.0,
      totalGaps: gaps.length,
      confirmedGaps: confirmedCount,
      gaps: items,
    );
  }

  ClassGapSummary summarizeClassGaps({
    required String className,
    required Map<String, StudentProfile> students,
    required Map<String, List<LearningGap>> allGaps,
    required Map<String, List<MasteryState>> allMastery,
  }) {
    final studentSummaries = <StudentGapSummary>[];
    int studentsWithGaps = 0;
    final gapFreq = <String, int>{};

    for (final entry in students.entries) {
      final sid = entry.key;
      final student = entry.value;
      final gaps = allGaps[sid] ?? [];
      final masteryList = allMastery[sid] ?? [];
      final Map<String, MasteryState> masteryMap = {
        for (final s in masteryList) s.competencyId: s,
      };

      if (gaps.isNotEmpty) {
        studentsWithGaps++;
        for (final gap in gaps) {
          gapFreq[gap.competencyId] = (gapFreq[gap.competencyId] ?? 0) + 1;
        }
      }

      studentSummaries.add(
        summarizeStudentGaps(
          studentId: sid,
          studentName: student.name,
          gaps: gaps,
          masteryStates: masteryMap,
        ),
      );
    }

    final sortedGaps = gapFreq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topGaps = sortedGaps.take(5).map((e) {
      final comp = graph.get(e.key);
      return comp?.titleLocal ?? e.key;
    }).toList();

    double totalMastery = 0.0;
    int masteryCount = 0;
    for (final summary in studentSummaries) {
      totalMastery += summary.overallMastery;
      masteryCount++;
    }

    return ClassGapSummary(
      className: className,
      totalStudents: students.length,
      studentsWithGaps: studentsWithGaps,
      classAverageMastery: masteryCount > 0 ? totalMastery / masteryCount : 0.0,
      gapFrequency: gapFreq,
      topGaps: topGaps,
      studentSummaries: studentSummaries,
    );
  }

  String _suggestAction(double severity) {
    if (severity >= 0.8) return 'immediate_remediation';
    if (severity >= 0.5) return 'small_group_intervention';
    return 'monitor_and_practice';
  }
}
