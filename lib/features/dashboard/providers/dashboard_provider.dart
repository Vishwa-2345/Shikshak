import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/data/models/teacher_model.dart';
import 'package:shikshak_setu/data/models/module_model.dart';
import 'package:shikshak_setu/data/models/badge_model.dart';
import 'package:shikshak_setu/data/mock/mock_data.dart';

final modulesProvider = StateNotifierProvider<ModulesNotifier, List<Module>>((
  ref,
) {
  return ModulesNotifier(ref);
});

class ModulesNotifier extends StateNotifier<List<Module>> {
  final Ref _ref;
  ModulesNotifier(this._ref) : super(List.from(MockData.modules));

  void completeModule(String moduleId) {
    state = state.map((m) {
      if (m.id == moduleId) return m.copyWith(isCompleted: true);
      return m;
    }).toList();
    _incrementCpd(_ref);
  }

  void setModules(List<Module> modules) {
    state = modules;
  }
}

void _incrementCpd(Ref ref) {
  final teacher = ref.read(teacherProvider);
  final newCompleted = (teacher.cpdCompleted + 1).clamp(0, teacher.cpdTarget);
  ref.read(teacherProvider.notifier).state = teacher.copyWith(
    cpdCompleted: newCompleted,
  );
  _checkBadgeMilestones(ref, newCompleted);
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

final teacherProvider = StateProvider<Teacher>((ref) => MockData.teacher);

final badgesProvider = StateProvider<List<Badge>>(
  (ref) => List.from(MockData.badges),
);
