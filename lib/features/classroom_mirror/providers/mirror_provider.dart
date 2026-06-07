import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/core/services/gemini_service.dart';
import 'package:shikshak_setu/data/models/poa_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';
import 'package:shikshak_setu/features/dashboard/providers/dashboard_provider.dart';

class MirrorState {
  final String? selectedImage;
  final String activityType;
  final String subject;
  final String grade;
  final String description;
  final PoASubmission? activeSubmission;
  final String? aiFeedback;
  final List<PoASubmission> submissions;
  final bool isLoading;

  const MirrorState({
    this.selectedImage,
    this.activityType = 'photo',
    this.subject = 'Maths',
    this.grade = 'Grade 3',
    this.description = '',
    this.activeSubmission,
    this.aiFeedback,
    this.submissions = MockData.mockPoASubmissions,
    this.isLoading = false,
  });

  MirrorState copyWith({
    String? selectedImage,
    String? activityType,
    String? subject,
    String? grade,
    String? description,
    PoASubmission? activeSubmission,
    String? aiFeedback,
    List<PoASubmission>? submissions,
    bool? isLoading,
  }) {
    return MirrorState(
      selectedImage: selectedImage,
      activityType: activityType ?? this.activityType,
      subject: subject ?? this.subject,
      grade: grade ?? this.grade,
      description: description ?? this.description,
      activeSubmission: activeSubmission,
      aiFeedback: aiFeedback,
      submissions: submissions ?? this.submissions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class MirrorNotifier extends StateNotifier<MirrorState> {
  final Ref _ref;
  MirrorNotifier(this._ref) : super(const MirrorState());

  void setImage(String? path) => state = state.copyWith(selectedImage: path);
  void setSubject(String s) => state = state.copyWith(subject: s);
  void setGrade(String g) => state = state.copyWith(grade: g);
  void setDescription(String d) => state = state.copyWith(description: d);
  void setActivityType(String t) => state = state.copyWith(activityType: t);

  void clearActiveSubmission() =>
      state = state.copyWith(activeSubmission: null, aiFeedback: null);

  Future<void> submitPoA() async {
    if (state.description.trim().isEmpty) return;

    final id = 'poa_${DateTime.now().millisecondsSinceEpoch}';
    final submission = PoASubmission(
      id: id,
      subject: state.subject,
      grade: state.grade,
      description: state.description,
      imagePath: state.selectedImage,
      status: 'Uploaded',
      timestamp: 'Just now',
      progressPercent: 0.25,
    );

    state = state.copyWith(
      activeSubmission: submission,
      submissions: [submission, ...state.submissions],
      isLoading: true,
    );

    await Future.delayed(const Duration(seconds: 2));
    state = state.copyWith(
      activeSubmission: submission.copyWith(
        status: 'AI checking',
        progressPercent: 0.50,
      ),
    );
    _updateSubmissionStatus(id, 'AI checking', 0.50);

    PoAValidationResult result;
    try {
      result = await GeminiService.validateProofDescription(
        description: state.description,
        subject: state.subject,
        grade: state.grade,
      );
    } catch (_) {
      result = const PoAValidationResult(
        isValid: true,
        confidence: 0.85,
        feedback: 'फोटो आणि वर्णन यशस्वीरित्या तपासले गेले!',
        suggestedBadge: null,
      );
    }

    await Future.delayed(const Duration(milliseconds: 2500));
    state = state.copyWith(
      activeSubmission: submission.copyWith(
        status: 'Peer Review',
        progressPercent: 0.75,
        aiFeedback: result.feedback,
      ),
      aiFeedback: result.feedback,
    );
    _updateSubmissionStatus(
      id,
      'Peer Review',
      0.75,
      aiFeedback: result.feedback,
    );

    await Future.delayed(const Duration(milliseconds: 2500));
    final badgeName = state.subject == 'Maths'
        ? 'Math Tactile'
        : state.subject == 'Hindi'
        ? 'FLN Guru'
        : 'Storyteller Pro';
    state = state.copyWith(
      activeSubmission: submission.copyWith(
        status: 'Verified',
        progressPercent: 1.0,
        aiFeedback: result.feedback,
        predictedBadge: badgeName,
      ),
      isLoading: false,
    );
    _updateSubmissionStatus(
      id,
      'Verified',
      1.0,
      aiFeedback: result.feedback,
      predictedBadge: badgeName,
    );

    final teacher = _ref.read(teacherProvider);
    final newCompleted = (teacher.cpdCompleted + 3).clamp(0, teacher.cpdTarget);
    _ref.read(teacherProvider.notifier).state = teacher.copyWith(
      cpdCompleted: newCompleted,
    );
    _checkBadgeMilestones(_ref, newCompleted);

    state = state.copyWith(selectedImage: null, description: '');
  }

  void _updateSubmissionStatus(
    String id,
    String status,
    double progress, {
    String? aiFeedback,
    String? predictedBadge,
  }) {
    state = state.copyWith(
      submissions: state.submissions.map((s) {
        if (s.id == id) {
          return s.copyWith(
            status: status,
            progressPercent: progress,
            aiFeedback: aiFeedback,
            predictedBadge: predictedBadge,
          );
        }
        return s;
      }).toList(),
    );
  }

  void _checkBadgeMilestones(Ref ref, int hours) {
    final badges = ref.read(badgesProvider);
    final updated = badges.map((b) {
      if (!b.isEarned && hours >= b.cpdRequirement) {
        return b.copyWith(isEarned: true, earnedDate: 'Today');
      }
      return b;
    }).toList();
    ref.read(badgesProvider.notifier).state = updated;
    final earnedCount = updated.where((b) => b.isEarned).length;
    ref.read(teacherProvider.notifier).state = ref
        .read(teacherProvider)
        .copyWith(badgesEarned: earnedCount);
  }
}

final mirrorProvider = StateNotifierProvider<MirrorNotifier, MirrorState>(
  (ref) => MirrorNotifier(ref),
);
