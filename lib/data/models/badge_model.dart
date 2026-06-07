class Badge {
  final String id;
  final String emoji;
  final String title;
  final int cpdRequirement;
  final bool isEarned;
  final String? earnedDate;

  const Badge({
    required this.id,
    required this.emoji,
    required this.title,
    required this.cpdRequirement,
    required this.isEarned,
    this.earnedDate,
  });

  Badge copyWith({bool? isEarned, String? earnedDate}) {
    return Badge(
      id: id,
      emoji: emoji,
      title: title,
      cpdRequirement: cpdRequirement,
      isEarned: isEarned ?? this.isEarned,
      earnedDate: earnedDate ?? this.earnedDate,
    );
  }
}
