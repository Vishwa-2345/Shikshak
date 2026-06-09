import 'package:shikshak_setu/data/models/student_profile.dart';
import 'package:shikshak_setu/data/models/adaptive_session.dart';

class GroupProfile {
  final String groupId;
  final String label;
  final List<String> studentIds;
  final Map<String, double> averageMastery;
  final List<String> topGaps;
  final String recommendedAction;

  const GroupProfile({
    required this.groupId,
    required this.label,
    required this.studentIds,
    this.averageMastery = const {},
    this.topGaps = const [],
    this.recommendedAction = '',
  });
}

class ProfileStore {
  final Map<String, StudentProfile> _students = {};
  final Map<String, List<MasteryState>> _masteryStates = {};
  final Map<String, List<LearningGap>> _learningGaps = {};
  final Map<String, GroupProfile> _groups = {};

  int get studentCount => _students.length;

  int get groupCount => _groups.length;

  void addStudent(StudentProfile student) {
    _students[student.id] = student;
    _masteryStates.putIfAbsent(student.id, () => []);
    _learningGaps.putIfAbsent(student.id, () => []);
  }

  void addStudents(List<StudentProfile> students) {
    for (final s in students) {
      addStudent(s);
    }
  }

  void updateMastery(String studentId, MasteryState state) {
    _masteryStates.putIfAbsent(studentId, () => []);
    final existing = _masteryStates[studentId]!;
    final index = existing.indexWhere(
      (s) => s.competencyId == state.competencyId,
    );
    if (index >= 0) {
      existing[index] = state;
    } else {
      existing.add(state);
    }
  }

  void addGap(String studentId, LearningGap gap) {
    _learningGaps.putIfAbsent(studentId, () => []).add(gap);
  }

  void confirmGap(String studentId, String competencyId, bool confirmed) {
    final gaps = _learningGaps[studentId];
    if (gaps == null) return;
    for (final gap in gaps) {
      if (gap.competencyId == competencyId) {
        final updated = gap.copyWith(
          confirmedByTeacher: confirmed,
          confirmedAt: DateTime.now(),
          teacherConfidence: confirmed ? 0.9 : 0.1,
        );
        final index = gaps.indexOf(gap);
        gaps[index] = updated;
      }
    }
  }

  StudentProfile? getStudent(String id) => _students[id];

  List<StudentProfile> getStudentsByGrade(String grade) =>
      _students.values.where((s) => s.grade == grade).toList();

  List<StudentProfile> getStudentsByTeacher(String teacherId) =>
      _students.values.where((s) => s.teacherId == teacherId).toList();

  List<MasteryState> getMasteryStates(String studentId) =>
      _masteryStates[studentId] ?? [];

  MasteryState? getMasteryForCompetency(String studentId, String competencyId) {
    final states = _masteryStates[studentId];
    if (states == null) return null;
    return states.where((s) => s.competencyId == competencyId).firstOrNull;
  }

  List<LearningGap> getUnconfirmedGaps(String studentId) {
    final gaps = _learningGaps[studentId] ?? [];
    return gaps.where((g) => !g.confirmedByTeacher).toList();
  }

  List<LearningGap> getConfirmedGaps(String studentId) {
    final gaps = _learningGaps[studentId] ?? [];
    return gaps.where((g) => g.confirmedByTeacher).toList();
  }

  void addGroup(GroupProfile group) {
    _groups[group.groupId] = group;
  }

  GroupProfile? getGroup(String id) => _groups[id];

  List<GroupProfile> getAllGroups() => _groups.values.toList();

  Map<String, List<MasteryState>> get allMasteryStates =>
      Map.unmodifiable(_masteryStates);

  Map<String, List<LearningGap>> get allLearningGaps =>
      Map.unmodifiable(_learningGaps);

  void clear() {
    _students.clear();
    _masteryStates.clear();
    _learningGaps.clear();
    _groups.clear();
  }
}
