import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shikshak_setu/agents/student_modeling/student_modeling_agent.dart';

class ConfirmationItemState {
  final String id;
  final String studentId;
  final String studentName;
  final String competencyId;
  final String competencyName;
  final double severity;
  final double aiConfidence;
  bool confirmed;
  final DateTime detectedAt;
  DateTime? resolvedAt;

  ConfirmationItemState({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.competencyId,
    required this.competencyName,
    required this.severity,
    required this.aiConfidence,
    this.confirmed = false,
    required this.detectedAt,
    this.resolvedAt,
  });
}

class ConfirmationQueueState {
  final List<ConfirmationItemState> items;

  const ConfirmationQueueState({this.items = const []});

  List<ConfirmationItemState> get pending =>
      items.where((i) => !i.confirmed).toList();

  List<ConfirmationItemState> get resolved =>
      items.where((i) => i.confirmed).toList();

  int get pendingCount => pending.length;

  ConfirmationQueueState copyWith({List<ConfirmationItemState>? items}) {
    return ConfirmationQueueState(items: items ?? this.items);
  }
}

class ConfirmationNotifier extends StateNotifier<ConfirmationQueueState> {
  final Ref _ref;

  ConfirmationNotifier(this._ref) : super(const ConfirmationQueueState());

  void addItems(List<ConfirmationItemState> newItems) {
    state = state.copyWith(items: [...state.items, ...newItems]);
  }

  void loadFromAgent(String studentId) {
    final agent = _ref.read(studentModelingAgentProvider);
    final gaps = agent.profileStore.getUnconfirmedGaps(studentId);
    final student = agent.profileStore.getStudent(studentId);
    if (gaps.isEmpty) return;

    final items = gaps
        .map(
          (g) => ConfirmationItemState(
            id: '${studentId}_${g.competencyId}',
            studentId: studentId,
            studentName: student?.name ?? studentId,
            competencyId: g.competencyId,
            competencyName: g.competencyId,
            severity: g.severity,
            aiConfidence: g.teacherConfidence,
            detectedAt: g.detectedAt,
          ),
        )
        .toList();
    state = state.copyWith(items: [...state.items, ...items]);
  }

  void confirmItem(String id) {
    final items = state.items.map((i) {
      if (i.id == id) {
        i.confirmed = true;
        i.resolvedAt = DateTime.now();
      }
      return i;
    }).toList();
    state = state.copyWith(items: items);
  }

  void rejectItem(String id) {
    final items = state.items.where((i) => i.id != id).toList();
    state = state.copyWith(items: items);
  }

  void confirmAllPending() {
    final now = DateTime.now();
    final items = state.items.map((i) {
      if (!i.confirmed) {
        i.confirmed = true;
        i.resolvedAt = now;
      }
      return i;
    }).toList();
    state = state.copyWith(items: items);
  }

  void reset() {
    state = const ConfirmationQueueState();
  }
}

final confirmationProvider =
    StateNotifierProvider<ConfirmationNotifier, ConfirmationQueueState>(
      (ref) => ConfirmationNotifier(ref),
    );
