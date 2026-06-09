import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/agents/teacher_copilot/gap_summarizer.dart';
import 'package:shikshak_setu/agents/teacher_copilot/remediation_matcher.dart';
import 'package:shikshak_setu/agents/teacher_copilot/script_generator.dart';

class VoiceResponse {
  final String text;
  final String textLocal;
  final int estimatedDurationSeconds;
  final bool requiresConfirmation;

  const VoiceResponse({
    required this.text,
    required this.textLocal,
    this.estimatedDurationSeconds = 10,
    this.requiresConfirmation = false,
  });
}

class VoiceResponder {
  const VoiceResponder();

  VoiceResponse respondToGapSummary(
    StudentGapSummary summary, {
    String language = 'mr',
  }) {
    final isMr = language == 'mr';
    final masteryPct = (summary.overallMastery * 100).toStringAsFixed(0);

    if (isMr) {
      final parts = <String>[
        '${summary.studentName} या विद्यार्थ्याचे विश्लेषण.',
        'एकूण निपुणता $masteryPct टक्के.',
        '${summary.totalGaps} अंतर आढळले.',
        'यातील ${summary.confirmedGaps} अंतराची पुष्टी झाली आहे.',
      ];

      if (summary.gaps.isNotEmpty) {
        final top = summary.gaps.take(3).toList();
        parts.add('मुख्य अंतर:');
        for (var i = 0; i < top.length; i++) {
          parts.add(
            '${i + 1}. ${top[i].competencyNameLocal} (गंभीरता: ${(top[i].severity * 100).toStringAsFixed(0)}%)',
          );
        }
        parts.add('कृपया या अंतरांची पुष्टी करा.');
      }

      return VoiceResponse(
        text: parts.join(' '),
        textLocal: parts.join(' '),
        estimatedDurationSeconds: parts.length * 3,
        requiresConfirmation: summary.gaps.isNotEmpty,
      );
    }

    final text =
        '${summary.studentName}: $masteryPct% overall mastery. '
        '${summary.totalGaps} gaps detected, ${summary.confirmedGaps} confirmed. '
        'Top gaps: ${summary.gaps.take(3).map((g) => g.competencyName).join(', ')}. '
        'Teacher confirmation needed.';

    return VoiceResponse(
      text: text,
      textLocal: text,
      estimatedDurationSeconds: 15,
      requiresConfirmation: summary.gaps.isNotEmpty,
    );
  }

  VoiceResponse respondToClassSummary(
    ClassGapSummary summary, {
    String language = 'mr',
  }) {
    final isMr = language == 'mr';
    final avgPct = (summary.classAverageMastery * 100).toStringAsFixed(0);

    if (isMr) {
      final parts = <String>[
        'इयत्तेचे सारांश विश्लेषण.',
        'एकूण ${summary.totalStudents} विद्यार्थी.',
        '${summary.studentsWithGaps} विद्यार्थ्यांना अंतर आहेत.',
        'वर्गाची सरासरी निपुणता $avgPct टक्के.',
      ];

      if (summary.topGaps.isNotEmpty) {
        parts.add('सर्वात सामान्य अंतर:');
        for (var i = 0; i < summary.topGaps.length; i++) {
          parts.add('${i + 1}. ${summary.topGaps[i]}');
        }
      }

      return VoiceResponse(
        text: parts.join(' '),
        textLocal: parts.join(' '),
        estimatedDurationSeconds: parts.length * 3,
        requiresConfirmation: true,
      );
    }

    final text =
        'Class summary: $avgPct% average mastery. '
        '${summary.studentsWithGaps} out of ${summary.totalStudents} students have gaps. '
        'Most common gaps: ${summary.topGaps.join(', ')}.';

    return VoiceResponse(
      text: text,
      textLocal: text,
      estimatedDurationSeconds: 12,
      requiresConfirmation: true,
    );
  }

  VoiceResponse respondToRemediationPlan(
    RemediationPlan plan, {
    String language = 'mr',
  }) {
    final isMr = language == 'mr';

    if (isMr) {
      final parts = <String>[
        '${plan.studentName} साठी उपचारात्मक योजना.',
        '"${plan.competencyNameLocal}" या कौशल्यासाठी.',
      ];

      if (plan.activities.isNotEmpty) {
        parts.add('शिफारस केलेले उपक्रम:');
        for (var i = 0; i < plan.activities.length; i++) {
          final a = plan.activities[i];
          parts.add('${i + 1}. ${a.titleLocal} (${a.durationMinutes} मिनिटे)');
        }
      }

      return VoiceResponse(
        text: parts.join(' '),
        textLocal: parts.join(' '),
        estimatedDurationSeconds: parts.length * 3,
        requiresConfirmation: false,
      );
    }

    final text =
        'Remediation plan for ${plan.studentName}: '
        '${plan.activities.length} activities recommended for "${plan.competencyName}". '
        'First: ${plan.activities.first.title}.';

    return VoiceResponse(
      text: text,
      textLocal: text,
      estimatedDurationSeconds: 10,
      requiresConfirmation: false,
    );
  }

  VoiceResponse respondToScript(
    TeachingScript script, {
    String language = 'mr',
  }) {
    final isMr = language == 'mr';

    if (isMr) {
      final parts = <String>[
        '"${script.competencyNameLocal}" साठी अध्यापन स्क्रिप्ट.',
        'एकूण ${script.steps.length} पायऱ्या.',
      ];

      for (final step in script.steps) {
        parts.add('${step.titleLocal}: ${step.durationMinutes} मिनिटे');
      }

      return VoiceResponse(
        text: parts.join(' '),
        textLocal: parts.join(' '),
        estimatedDurationSeconds: parts.length * 2,
        requiresConfirmation: false,
      );
    }

    final text =
        'Teaching script for "${script.competencyName}": '
        '${script.steps.length} steps, ${script.steps.fold(0, (sum, s) => sum + s.durationMinutes)} minutes total. '
        'First step: ${script.steps.first.title}.';

    return VoiceResponse(
      text: text,
      textLocal: text,
      estimatedDurationSeconds: 8,
      requiresConfirmation: false,
    );
  }

  VoiceResponse respondToError(String message, {String language = 'mr'}) {
    if (language == 'mr') {
      return VoiceResponse(
        text: 'क्षमस्व. $message कृपया पुन्हा प्रयत्न करा.',
        textLocal: 'क्षमस्व. $message कृपया पुन्हा प्रयत्न करा.',
        estimatedDurationSeconds: 5,
        requiresConfirmation: false,
      );
    }
    return VoiceResponse(
      text: 'Sorry. $message Please try again.',
      textLocal: 'Sorry. $message Please try again.',
      estimatedDurationSeconds: 4,
      requiresConfirmation: false,
    );
  }
}
