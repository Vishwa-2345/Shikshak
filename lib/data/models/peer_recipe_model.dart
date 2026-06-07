class PeerRecipe {
  final String id;
  final String problem;
  final String solution;
  final String teacher;
  final String school;
  final int thumbsUp;
  final bool isNew;
  final bool isLikedByMe;
  final String subject;

  const PeerRecipe({
    required this.id,
    required this.problem,
    required this.solution,
    required this.teacher,
    required this.school,
    required this.thumbsUp,
    required this.isNew,
    this.isLikedByMe = false,
    this.subject = 'General',
  });

  PeerRecipe copyWith({bool? isLikedByMe, int? thumbsUp}) {
    return PeerRecipe(
      id: id,
      problem: problem,
      solution: solution,
      teacher: teacher,
      school: school,
      thumbsUp: thumbsUp ?? this.thumbsUp,
      isNew: isNew,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      subject: subject,
    );
  }
}
